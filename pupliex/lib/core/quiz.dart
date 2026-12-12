import 'dart:math';

import 'models.dart';
import '../illustrations/vector_art.dart';
import '../worlds/mesh_object.dart';
import '../worlds/world_registry.dart';
import '../worlds/mesh_world.dart';

import 'dart:ui' show Offset;

import 'progress_store.dart';
import 'repository.dart';
import '../v3/transition/reviewed_bindings.dart';

enum QType {
  pictureQuiz,
  wordToPicture,
  listenPick,
  spell,
  typeIt,
  sceneHunt,
  trueFalse,
}

extension QTypeInfo on QType {
  String get title => switch (this) {
    QType.pictureQuiz => 'What is this?',
    QType.wordToPicture => 'Find the picture',
    QType.listenPick => 'Listen and choose',
    QType.spell => 'Build the word',
    QType.typeIt => 'Type the word',
    QType.sceneHunt => 'Find it in the scene',
    QType.trueFalse => 'True or false?',
  };
}

class Question {
  final QType type;
  final Word word;
  final List<Word> options;
  final Word? shown;
  Question(this.type, this.word, {List<Word> options = const [], this.shown})
    : options = List.unmodifiable(options);
  bool get statementTrue =>
      shown != null && normalizedText(shown!.text) == normalizedText(word.text);
}

/// Coordinates alone are not proof that the illustration is correct or answer-free.
/// Pass only editorially approved word IDs. No visual questions are enabled by default.
class SessionBuilder {
  final Repository repo;
  final ProgressStore store;
  final Random rnd;
  final Set<String> approvedPictures;
  final bool audioAvailable, nativeArt, meshArt;
  final Reviewed2DTransition? reviewed2D;
  SessionBuilder(
    this.repo,
    this.store, {
    Random? rnd,
    Set<String> approvedPictures = const {},
    this.audioAvailable = true,
    this.nativeArt = false,
    this.meshArt = false,
    this.reviewed2D,
  }) : rnd = rnd ?? Random(),
       approvedPictures = Set.unmodifiable(approvedPictures);
  bool visual(Word w) => reviewed2D != null
      ? reviewed2D!.wordImage(w.id, gradedCapability: 'recognition') != null
      : approvedPictures.contains(w.id) &&
      (meshArt
          ? hasMeshObject(w) && vectorQuizEligible(w)
          : nativeArt
          ? vectorQuizEligible(w)
          : w.hasPic);
  double _distance(Word a, Word b) {
    final page = repo.topicOfWord(a).pages[a.page];
    final dx = a.hx! - b.hx!, dy = (a.hy! - b.hy!) / page.aspect;
    return sqrt(dx * dx + dy * dy);
  }

  bool sceneEligible(Word w) => reviewed2D != null
      ? reviewed2D!.sceneEligible(w.id, w.topicId, w.page)
      : visual(w) &&
      (meshArt
          ? (meshForTopic(w.topicId)?.visibleIds.contains(w.id) ?? false)
          : nativeArt
          ? vectorSceneContains(w)
          : !repo
                .topicOfWord(w)
                .wordsOnPage(w.page)
                .any(
                  (other) =>
                      other.id != w.id &&
                      other.hasPic &&
                      normalizedText(other.text) != normalizedText(w.text) &&
                      _distance(w, other) < .14,
                ));
  bool sceneHit(Word w, double x, double y) {
    if (!sceneEligible(w) ||
        !x.isFinite ||
        !y.isFinite ||
        x < 0 ||
        x > 1 ||
        y < 0 ||
        y > 1) {
      return false;
    }
    if (reviewed2D != null) {
      return reviewed2D!.sceneHit(w.id,w.topicId,w.page,Offset(x,y));
    }
    if (meshArt) {
      return meshForTopic(w.topicId)?.pick(
            Offset(
              x * MeshWorld.canvasSize.width,
              y * MeshWorld.canvasSize.height,
            ),
          ) ==
          w.id;
    }
    if (nativeArt) return vectorSceneHit(w.topicId, x, y) == w.id;
    final aspect = repo.topicOfWord(w).pages[w.page].aspect;
    final dx = x - w.hx!, dy = (y - w.hy!) / aspect;
    return sqrt(dx * dx + dy * dy) < .07;
  }

  List<Word> _choices(Word w, {bool pictures = false}) {
    final seen = {normalizedText(w.text)}, out = <Word>[];
    // Different stable legacy IDs can represent the same reviewed sense.
    // Do not let synonyms or identical artwork compete as distractors.
    Set<String> cueIdentities(Word word) {
      final image = reviewed2D?.wordImage(word.id);
      if (image == null) {return <String>{};}
      return {
        'asset:${image.id}',
        'sense:${image.senseId}',
        'master:${image.masterHash}',
        for (final variant in image.variants.values) 'bytes:${variant.hash}',
      };
    }
    final seenCues = cueIdentities(w);
    final topic = repo.topicOfWord(w);
    void add(Iterable<Word> input) {
      final items =
          input
              .where(
                (c) =>
                    c.id != w.id &&
                    c.kind == w.kind &&
                    (!pictures || visual(c)),
              )
              .toList()
            ..shuffle(rnd);
      for (final c in items) {
        if (out.length == 3) return;
        if (pictures &&
            reviewed2D == null &&
            !nativeArt &&
            !meshArt &&
            c.topicId == w.topicId &&
            c.page == w.page &&
            _distance(w, c) < .14) {
          continue;
        }
        if (pictures &&
            reviewed2D == null &&
            !nativeArt &&
            !meshArt &&
            out.any(
              (d) =>
                  d.topicId == c.topicId &&
                  d.page == c.page &&
                  _distance(d, c) < .14,
            )) {
          continue;
        }
        final cues = cueIdentities(c);
        if (cues.any(seenCues.contains)) {continue;}
        if (seen.add(normalizedText(c.text))) {
          out.add(c);
          seenCues.addAll(cues);
        }
      }
    }

    add(topic.words);
    if (out.length < 3) {
      add(repo.topicsOf(repo.unitOfTopic(topic)).expand((t) => t.words));
    }
    if (out.length < 3) add(repo.allWords);
    return out;
  }

  Question? make(QType type, Word w) {
    switch (type) {
      case QType.pictureQuiz:
      case QType.wordToPicture:
      case QType.listenPick:
        if (type == QType.listenPick ? !audioAvailable : !visual(w)) {
          return null;
        }
        final d = _choices(w, pictures: type == QType.wordToPicture);
        if (d.length != 3) return null;
        return Question(type, w, options: [w, ...d]..shuffle(rnd));
      case QType.spell:
      case QType.typeIt:
        if (!w.spellable || (!audioAvailable && !visual(w))) return null;
        return Question(type, w);
      case QType.sceneHunt:
        return sceneEligible(w) ? Question(type, w) : null;
      case QType.trueFalse:
        if (!visual(w)) return null;
        if (rnd.nextBool()) return Question(type, w, shown: w);
        final d = _choices(w, pictures: reviewed2D != null || nativeArt || meshArt);
        return d.isEmpty
            ? Question(type, w, shown: w)
            : Question(type, w, shown: d.first);
    }
  }

  Question? makeAny(Word w, List<QType> prefs) {
    for (final type in {
      ...prefs,
      QType.listenPick,
      QType.spell,
      QType.typeIt,
      QType.pictureQuiz,
      QType.trueFalse,
    }) {
      final q = make(type, w);
      if (q != null) return q;
    }
    return null;
  }

  List<Question> fromWords(
    List<Word> words,
    List<QType> types, {
    int count = 10,
    bool allowFallback = false,
  }) {
    if (count <= 0 || types.isEmpty) return [];
    final pool = words.toList()..shuffle(rnd);
    final seen = <String>{}, texts = <String>{}, out = <Question>[];
    for (final w in pool) {
      if (out.length >= count) break;
      if (seen.contains(w.id) || texts.contains(normalizedText(w.text))) {
        continue;
      }
      final order = types.toList()..shuffle(rnd);
      Question? q;
      if (allowFallback) {
        q = makeAny(w, order);
      } else {
        for (final type in order) {
          q = make(type, w);
          if (q != null) break;
        }
      }
      if (q != null) {
        seen.add(w.id);
        texts.add(normalizedText(w.text));
        out.add(q);
      }
    }
    return out;
  }

  List<Question> quickQuiz(Topic t, {int count = 10}) => fromWords(
    t.words,
    [QType.pictureQuiz, QType.wordToPicture, QType.listenPick, QType.trueFalse],
    count: count,
    allowFallback: true,
  );
  List<Question> spellingLab(Topic t, {int count = 8}) =>
      fromWords(t.words, [QType.spell, QType.typeIt], count: count);
  List<Question> sceneHunt(Topic t, {int count = 8}) =>
      fromWords(t.words, [QType.sceneHunt], count: count);
  List<Question> lightning(List<Word> words, {int count = 20}) =>
      fromWords(words, [QType.trueFalse], count: count);
  List<QType> _typesForBox(int box) {
    if (box <= 1) {
      return [QType.pictureQuiz, QType.listenPick, QType.wordToPicture];
    }
    if (box <= 3) {
      return [
        QType.wordToPicture,
        QType.spell,
        QType.trueFalse,
        QType.listenPick,
      ];
    }
    return [QType.typeIt, QType.sceneHunt, QType.spell];
  }

  Question? adaptive(Word w) => makeAny(w, _typesForBox(store.boxOf(w.id)));
  List<Question> review({int count = 10}) {
    final out = <Question>[], texts = <String>{};
    if (count <= 0) return out;
    for (final w in store.dueWords(repo, limit: repo.wordCount)) {
      if (texts.contains(normalizedText(w.text))) continue;
      final q = adaptive(w);
      if (q != null) {
        out.add(q);
        texts.add(normalizedText(w.text));
      }
      if (out.length >= count) break;
    }
    return out;
  }

  List<Word> _newWords() {
    final topics = repo.learnableTopics;
    if (topics.isEmpty) return [];
    final last = topics.indexWhere((t) => t.id == store.lastTopicId),
        start = max(0, last);
    return [
      for (var i = 0; i < topics.length; i++)
        for (final w in topics[(start + i) % topics.length].words)
          if ((store.progressOf(w.id)?.seen ?? 0) == 0) w,
    ];
  }

  List<Question> dailyChallenge({int count = 10}) {
    final out = <Question>[], ids = <String>{}, texts = <String>{};
    final cap = count.clamp(0, 10).toInt();
    if (cap == 0) return out;
    final due = store.dueWords(repo, limit: repo.wordCount);
    final weak = store.weakWords(repo, limit: repo.wordCount);
    final fresh = _newWords();
    void add(Iterable<Word> words, int quota) {
      var added = 0;
      for (final w in words) {
        if (out.length >= cap || added >= quota) break;
        if (ids.contains(w.id) || texts.contains(normalizedText(w.text))) {
          continue;
        }
        final q = adaptive(w);
        if (q == null) continue;
        ids.add(w.id);
        texts.add(normalizedText(w.text));
        out.add(q);
        added++;
      }
    }

    add(due, 5);
    add(weak, 2);
    add(fresh, 3);
    add(due, cap);
    add(weak, cap);
    add(fresh, cap);
    add(
      repo.allWords.where((w) => (store.progressOf(w.id)?.seen ?? 0) > 0),
      cap,
    );
    return out..shuffle(rnd);
  }

  List<Word> myWords() {
    final met = repo.allWords
        .where((w) => (store.progressOf(w.id)?.seen ?? 0) > 0)
        .toList();
    if (met.length >= 8) return met;
    return [...met, ..._newWords().take(max(0, 24 - met.length))];
  }

  List<String> scramble(String letters) {
    final result = letters.split('');
    if (result.toSet().length <= 1) return result;
    result.shuffle(rnd);
    if (result.join() == letters) {
      final i = result.indexWhere((c) => c != result.first);
      final a = result.first;
      result[0] = result[i];
      result[i] = a;
    }
    return result;
  }
}

/// Owns a single session; UI calls answer once per displayed question and advance
/// after feedback. First-attempt XP/progress is persisted immediately; retries are
/// appended exactly once and do not change mastery or award XP.
class SessionRun {
  final ProgressStore store;
  final Repository repo;
  final List<Question> _queue;
  final int initialCount;
  final Set<String> _first = {};
  final Set<String> _retryQueued = {};
  int index = 0, correctFirst = 0, combo = 0, earnedXp = 0, retryCorrect = 0;
  int skippedInitial = 0, skippedRetries = 0;
  int get attempted => _first.length;
  int get initialResolved => min(initialCount, attempted + skippedInitial);
  int get wrongFirst => attempted - correctFirst;
  int get unattempted => initialCount - attempted - skippedInitial;
  bool _answered = false, _finished = false;
  SessionRun(this.store, this.repo, List<Question> questions)
    : _queue = _unique(questions),
      initialCount = _unique(questions).length;
  static List<Question> _unique(List<Question> questions) {
    final ids = <String>{}, texts = <String>{};
    return questions
        .where(
          (q) => ids.add(q.word.id) && texts.add(normalizedText(q.word.text)),
        )
        .toList();
  }

  bool get done => index >= _queue.length;
  bool get answered => _answered;
  bool get isRetry => index >= initialCount && !done;
  bool get finished => _finished;
  int get total => _queue.length;
  Question? get current => done ? null : _queue[index];
  bool answer(bool correct) {
    if (done || _answered || _finished) return false;
    final q = current!;
    _answered = true;
    if (_first.add(q.word.id)) {
      var gain = 0;
      if (correct) {
        correctFirst++;
        combo++;
        gain = 10 + (combo % 3 == 0 ? 5 : 0);
      } else {
        combo = 0;
        if (_retryQueued.add(q.word.id)) _queue.add(q);
      }
      earnedXp += gain;
      store.recordAnswer(q.word, correct, mode: q.type.name, earnedXp: gain);
    } else if (correct) {
      retryCorrect++;
    }
    return true;
  }

  bool advance() {
    if (!_answered || done || _finished) return false;
    index++;
    _answered = false;
    return true;
  }

  /// Unavailable resources are not mistakes, do not change mastery, and earn no XP.
  bool skip() {
    if (done || _answered || _finished) return false;
    if (isRetry) {
      skippedRetries++;
    } else {
      skippedInitial++;
      combo = 0;
    }
    index++;
    return true;
  }

  List<BadgeDef> finish({bool timed = false, bool timedSuccess = false}) {
    if (_finished || initialCount == 0 || (!done && !timed)) return [];
    if (_first.isEmpty) {
      _finished = true;
      return [];
    }
    _finished = true;
    final perfect = correctFirst == initialCount && skippedInitial == 0;
    final bonus = perfect && initialCount >= 5 ? 20 : 0;
    earnedXp += bonus;
    store.finishSession(
      perfect: perfect,
      bonusXp: bonus,
      lightningWin: timed && timedSuccess && perfect && initialCount >= 5,
    );
    return store.checkBadges(repo: repo);
  }
}
