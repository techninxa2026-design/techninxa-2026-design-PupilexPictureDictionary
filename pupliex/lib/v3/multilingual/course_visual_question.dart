import 'dart:math';

import '../data/database.dart';
import '../data/models.dart';
import 'course_engine.dart';
import 'language_rules.dart';

enum ReviewedVisualMode { pictureToWord, wordToPicture }

final class CourseVisualQuestion {
  final CourseVisualPlanner _planner;
  final ReviewedVisualMode mode;
  final CourseWord word;
  final List<CourseWord> options;
  CourseVisualQuestion._(
    this._planner,
    this.mode,
    this.word,
    List<CourseWord> options,
  ) : options = List.unmodifiable(options);
}

/// Four choices, distinct accepted target forms and independently reviewed
/// pictures only. No fallback to private draft tiles or generic icons.
final class CourseVisualPlanner {
  final MultilingualEngine engine;
  final String courseId;
  CourseVisualPlanner(this.engine, this.courseId);

  late final List<CourseWord> _words = engine.words(courseId);
  late final Map<String, CourseWord> _byId = {
    for (final w in _words) w.senseId: w,
  };
  late final Map<String, CoursePicture> _pictures =
      engine.pictures[courseId] ?? const {};
  late final Map<String, Set<String>> _forms = {
    for (final w in _words)
      w.senseId: {
        for (final form in [w.target.headword, ...w.target.variants])
          answerKey(form),
      },
  };
  late final Map<String, int> _formCounts = _count(
    _forms.values.expand((s) => s),
  );
  late final Map<String, int> _cueCounts = _count(
    _pictures.values.map((p) => p.sha256),
  );

  static Map<String, int> _count(Iterable<String> keys) {
    final counts = <String, int>{};
    for (final key in keys) {
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  bool _uniqueCue(CourseWord w) {
    final picture = _pictures[w.senseId];
    return picture != null && _cueCounts[picture.sha256] == 1;
  }

  bool _uniquePrompt(CourseWord w) =>
      _forms[w.senseId]!.every((f) => f.isNotEmpty && _formCounts[f] == 1);

  CourseVisualQuestion? question(
    String senseId,
    ReviewedVisualMode mode,
    Random rng,
  ) {
    final word = _byId[senseId];
    if (word == null ||
        !word.capabilities.contains('recognition') ||
        !_uniqueCue(word)) {
      return null;
    }
    // A target-language homograph can be a valid image-to-word answer when
    // alternatives are unambiguous; it is never an unqualified label prompt.
    if (mode == ReviewedVisualMode.wordToPicture && !_uniquePrompt(word)) {
      return null;
    }
    final occupied = {..._forms[senseId]!};
    if (occupied.contains('')) return null;
    final cues = <String>{};
    cues.add(_pictures[senseId]!.sha256);
    final options = <CourseWord>[word];
    final start = rng.nextInt(_words.length);
    for (var i = 0; i < _words.length && options.length < 4; i++) {
      final candidate = _words[(start + i) % _words.length];
      if (candidate.senseId == senseId) continue;
      final forms = _forms[candidate.senseId]!;
      if (forms.contains('') || forms.any(occupied.contains)) continue;
      if (mode == ReviewedVisualMode.wordToPicture) {
        if (!_uniqueCue(candidate) || !_uniquePrompt(candidate)) continue;
        final sha = _pictures[candidate.senseId]!.sha256;
        if (!cues.add(sha)) continue;
      }
      occupied.addAll(forms);
      options.add(candidate);
    }
    if (options.length != 4) return null;
    options.shuffle(rng);
    return CourseVisualQuestion._(this, mode, word, options);
  }

  /// Targets are scoped to the selected reviewed lesson and optional saved
  /// or due filter. Distractors come from the reviewed course vocabulary,
  /// so a small lesson does not require ambiguous or invented options.
  List<CourseVisualQuestion> reviewQuestions(
    ReviewedVisualMode mode, {
    required List<Json> progress,
    required int now,
    required int seed,
    String? lessonId,
    Set<String>? saved,
    bool dueOnly = false,
  }) {
    Set<String>? scope;
    if (lessonId != null) {
      final lesson = engine.lessons[courseId]!
          .where((l) => l.id == lessonId)
          .firstOrNull;
      requireData(lesson != null, 'Lesson not in available course');
      scope = lesson!.senseIds.toSet();
    }
    final history = {
      for (final row in progress)
        if (row['skill'] == Skill.recognition.name) row['sense_id']: row,
    };
    final due = <({CourseVisualQuestion q, int at, int rank})>[];
    final fresh = <CourseVisualQuestion>[], later = <CourseVisualQuestion>[];
    final rng = Random(seed);
    for (var i = 0; i < _words.length; i++) {
      final id = _words[i].senseId;
      if ((scope != null && !scope.contains(id)) ||
          (saved != null && !saved.contains(id))) {
        continue;
      }
      final row = history[id];
      final attempted =
          row != null && ((row['correct'] as int) + (row['wrong'] as int)) > 0;
      final isDue = attempted && (row['due_at'] as int) <= now;
      if (dueOnly && !isDue) continue;
      final q = question(id, mode, rng);
      if (q == null) continue;
      if (isDue) {
        due.add((q: q, at: row['due_at'] as int, rank: i));
      } else if (!attempted) {
        fresh.add(q);
      } else {
        later.add(q);
      }
    }
    due.sort((a, b) {
      final cmp = a.at.compareTo(b.at);
      return cmp == 0 ? a.rank.compareTo(b.rank) : cmp;
    });
    return List.unmodifiable([
      for (final item in due) item.q,
      if (!dueOnly) ...fresh,
      if (!dueOnly) ...later,
    ]);
  }

  Future<bool> recordAnswer(
    V3Repository db, {
    required CourseVisualQuestion question,
    required String profileId,
    required String selectedSenseId,
    required bool cuesReady,
    required String eventId,
    required String sessionId,
    required int timestamp,
  }) async {
    requireData(
      identical(question._planner, this) &&
          cuesReady &&
          question.options.any((option) => option.senseId == selectedSenseId),
      'Unready reviewed visual question or invalid answer option',
    );
    final correct = question.word.senseId == selectedSenseId;
    return db.recordEvent(
      LearningEvent(
        id: eventId,
        profileId: profileId,
        courseId: courseId,
        senseId: question.word.senseId,
        sessionId: sessionId,
        skill: Skill.recognition,
        outcome: correct ? Outcome.correct : Outcome.incorrect,
        firstAttempt: true,
        timestamp: timestamp,
        earnedXp: correct ? 10 : 0,
      ),
    );
  }
}
