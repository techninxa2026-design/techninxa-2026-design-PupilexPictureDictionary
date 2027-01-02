import 'dart:convert';

import '../../core/progress_store.dart' show BadgeDef, badgeDefs;
import '../data/models.dart';
import '../data/database.dart';
import 'course_engine.dart';
import 'course_progress.dart';

/// Reviewed-course achievements are computed only from persisted, graded
/// first attempts, actual completed games, goal days and current mastery.
final class CourseBadgeProgress {
  final BadgeDef definition;
  final int current, target;
  final bool unlocked;
  const CourseBadgeProgress(
    this.definition,
    this.current,
    this.target,
    this.unlocked,
  );

  static const targets = {
    'first_steps': 1,
    'bookworm': 50,
    'explorer': 10,
    'eagle_eye': 50,
    'good_listener': 50,
    'spelling_bee': 50,
    'confident_voice': 25,
    'memory_master': 10,
    'lightning_fast': 1,
    'on_fire': 7,
    'unstoppable': 30,
    'perfectionist': 10,
    'vocabulary_legend': 1000,
  };

  static List<CourseBadgeProgress> calculate({
    required List<Json> events,
    required List<Json> rounds,
    required Set<String> currentSenses,
    required Map<String, String> topicBySense,
    required Set<String> goalDays,
    required int masteredWords,
    Set<String> alreadyUnlocked = const {},
  }) {
    final attempted = <String>{}, topics = <String>{};
    var visual = 0, listening = 0, spelling = 0, speech = 0;
    for (final row in events) {
      if (row['first_attempt'] != 1) continue;
      final id = row['sense_id'] as String;
      if (!currentSenses.contains(id)) continue;
      final payload = jsonMap(jsonDecode(row['payload'] as String));
      final outcome = payload['correctness'];
      if (outcome != 'correct' && outcome != 'incorrect') continue;
      attempted.add(id);
      final topic = topicBySense[id];
      if (topic != null) topics.add(topic);
      if (outcome != 'correct' || row['earned_xp'] != 10) continue;
      final skill = row['skill'], session = row['session_id'] as String;
      if (skill == 'scene' ||
          (skill == 'recognition' &&
              (session.startsWith('visual-') ||
                  session.startsWith('lightning-') ||
                  payload['cueKind'] == 'picture'))) {
        visual++;
      }
      if (skill == 'listening') listening++;
      if (skill == 'production') spelling++;
      if (skill == 'speech') speech++;
    }
    final dates =
        goalDays
            .map(DateTime.tryParse)
            .whereType<DateTime>()
            .map((day) => DateTime.utc(day.year, day.month, day.day))
            .toSet()
            .toList()
          ..sort();
    var longest = 0, run = 0;
    DateTime? previous;
    for (final date in dates) {
      run = previous == null || date.difference(previous).inDays != 1
          ? 1
          : run + 1;
      if (run > longest) longest = run;
      previous = date;
    }
    final scores = <String, int>{
      'first_steps': rounds.length,
      'bookworm': attempted.length,
      'explorer': topics.length,
      'eagle_eye': visual,
      'good_listener': listening,
      'spelling_bee': spelling,
      'confident_voice': speech,
      'memory_master': rounds
          .where(
            (r) =>
                r['mode'] == 'memory' && r['correct'] == 6 && r['planned'] == 6,
          )
          .length,
      'lightning_fast': rounds
          .where(
            (r) =>
                r['mode'] == 'lightning' &&
                r['perfect'] == 1 &&
                (r['planned'] as int) >= 5,
          )
          .length,
      'on_fire': longest,
      'unstoppable': longest,
      'perfectionist': rounds
          .where((r) => r['perfect'] == 1 && (r['planned'] as int) >= 5)
          .length,
      'vocabulary_legend': masteredWords,
    };
    return List.unmodifiable([
      for (final definition in badgeDefs)
        CourseBadgeProgress(
          definition,
          scores[definition.id]!,
          targets[definition.id]!,
          alreadyUnlocked.contains(definition.id) ||
              scores[definition.id]! >= targets[definition.id]!,
        ),
    ]);
  }
}

/// One atomic calculation for the reviewed progress screen and result surfaces.
final class CourseBadges {
  final CourseProgressSummary progress;
  final List<CourseBadgeProgress> badges;
  final List<BadgeDef> newlyUnlocked;
  const CourseBadges._(this.progress, this.badges, this.newlyUnlocked);

  static Future<CourseBadges> load(
    V3Database db,
    MultilingualEngine engine,
    String profile,
    String course, {
    required DateTime now,
  }) => db.evaluateReviewedBadges(
    profile,
    course,
    now: now,
    evaluate: (evidence) {
      final progress = CourseProgressSummary.calculate(
        engine,
        course,
        progress: evidence.progress,
        exposures: evidence.exposed,
        saved: evidence.saved,
        now: now.millisecondsSinceEpoch,
      );
      final badges = CourseBadgeProgress.calculate(
        events: evidence.events,
        rounds: evidence.rounds,
        currentSenses: engine.words(course).map((w) => w.senseId).toSet(),
        topicBySense: engine.topicBySense(course),
        goalDays: evidence.goals,
        masteredWords: progress.masteredWords,
        alreadyUnlocked: evidence.unlocked,
      );
      final earned = {
        for (final badge in badges)
          if (badge.unlocked) badge.definition.id,
      };
      final newly = [
        for (final badge in badges)
          if (earned.contains(badge.definition.id) &&
              !evidence.unlocked.contains(badge.definition.id))
            badge.definition,
      ];
      return (
        result: CourseBadges._(progress, badges, List.unmodifiable(newly)),
        earned: earned,
      );
    },
  );

  /// Result surfaces need only newly earned badges. Avoid solving the entire
  /// mastery model until a thousand distinct high-box senses could qualify.
  static Future<List<BadgeDef>> refresh(
    V3Database db,
    MultilingualEngine engine,
    String profile,
    String course, {
    required DateTime now,
  }) => db.evaluateReviewedBadges(
    profile,
    course,
    now: now,
    evaluate: (evidence) {
      final candidates = {
        for (final row in evidence.progress)
          if ((row['box'] as int) >= 4 && (row['correct'] as int) > 0)
            row['sense_id'] as String,
      };
      final mastered =
          candidates.length < 1000 ||
              evidence.unlocked.contains('vocabulary_legend')
          ? 0
          : CourseProgressSummary.calculate(
              engine,
              course,
              progress: evidence.progress,
              exposures: evidence.exposed,
              saved: evidence.saved,
              now: now.millisecondsSinceEpoch,
            ).masteredWords;
      final badges = CourseBadgeProgress.calculate(
        events: evidence.events,
        rounds: evidence.rounds,
        currentSenses: engine.words(course).map((word) => word.senseId).toSet(),
        topicBySense: engine.topicBySense(course),
        goalDays: evidence.goals,
        masteredWords: mastered,
        alreadyUnlocked: evidence.unlocked,
      );
      final earned = {
        for (final badge in badges)
          if (badge.unlocked) badge.definition.id,
      };
      return (
        result: List<BadgeDef>.unmodifiable([
          for (final badge in badges)
            if (earned.contains(badge.definition.id) &&
                !evidence.unlocked.contains(badge.definition.id))
              badge.definition,
        ]),
        earned: earned,
      );
    },
  );

  /// Single drills have no result-round screen. Persist their achievements
  /// without ever treating a badge refresh failure as a failed graded answer.
  static Future<void> afterRecordedDrill(
    V3Repository db,
    MultilingualEngine engine,
    String profile,
    String course,
  ) async {
    if (db is! V3Database) return;
    try {
      await refresh(db, engine, profile, course, now: DateTime.now());
    } catch (_) {
      /* The progress page can recalculate from durable events. */
    }
  }
}
