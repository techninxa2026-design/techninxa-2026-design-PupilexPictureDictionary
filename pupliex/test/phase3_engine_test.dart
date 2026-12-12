import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';

Repository makeRepo() {
  const names = [
    'apple',
    'banana',
    'cherry',
    'dragon',
    'eagle',
    'flower',
    'grapes',
    'horse',
    'island',
    'jacket',
    'kitten',
    'lemon',
    'mango',
    'needle',
    'orange',
    'pencil',
    'rabbit',
    'silver',
    'turtle',
    'violet',
  ];
  return Repository.fromJson({
    'units': [
      {
        'id': 'u',
        'title': 'Demo',
        'emoji': '📘',
        'color': '6755D8',
        'topics': ['t'],
      },
    ],
    'topics': [
      {
        'id': 't',
        'unit': 'u',
        'title': 'Demo',
        'emoji': '📘',
        'pages': [
          {'image': 'p001.webp', 'w': 1000, 'h': 1000, 'book': 1},
          {'image': 'p002.webp', 'w': 1000, 'h': 1000, 'book': 2},
        ],
        'words': [
          for (var i = 0; i < names.length; i++)
            {
              'id': 'w$i',
              'label': '$i',
              'text': names[i],
              'kind': 'word',
              'page': i < 4 ? i % 2 : 0,
              if (i < 4) ...{'hx': i < 2 ? .2 : .8, 'hy': .2},
            },
          {
            'id': 'dup',
            'label': '21',
            'text': ' APPLE ',
            'kind': 'word',
            'page': 0,
          },
          {
            'id': 'phrase',
            'label': '22',
            'text': 'take a walk',
            'kind': 'phrase',
            'page': 0,
          },
        ],
      },
    ],
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;
  late ProgressStore store;
  late Repository repo;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 12, 10, 9);
    store = await ProgressStore.load(clock: () => now);
    repo = makeRepo();
  });
  tearDown(() async {
    await store.flush();
    store.dispose();
  });
  test('Leitner promotes, caps and schedules lapses at ten minutes', () {
    final w = repo.word('w0')!;
    for (final days in [1, 3, 7, 14, 30, 30]) {
      store.recordAnswer(w, true);
      expect(
        store.progressOf(w.id)!.dueAt,
        now.add(Duration(days: days)).millisecondsSinceEpoch,
      );
    }
    expect(store.boxOf(w.id), 5);
    store.recordAnswer(w, false);
    expect(store.boxOf(w.id), 4);
    expect(
      store.progressOf(w.id)!.dueAt,
      now.add(const Duration(minutes: 10)).millisecondsSinceEpoch,
    );
    expect(store.dueWords(repo), isEmpty);
    now = now.add(const Duration(minutes: 10));
    expect(store.dueWords(repo).single.id, w.id);
  });
  test('XP thresholds and goal-only streaks survive relaunch', () async {
    store.addXp(49);
    expect(store.streak, 0);
    expect(store.level, 1);
    store.addXp(1);
    expect(store.streak, 1);
    now = now.add(const Duration(days: 1));
    store.addXp(50);
    expect(store.streak, 2);
    expect(store.level, 2);
    expect(store.xpForLevel, 100);
    expect(store.xpForNext, 400);
    store.addXp(300);
    expect(store.level, 3);
    expect(store.levelFraction, 0);
    await store.flush();
    final restored = await ProgressStore.load(clock: () => now);
    expect(restored.xp, 400);
    expect(restored.streak, 2);
    now = now.add(const Duration(days: 3));
    expect(restored.streak, 0);
    restored.addXp(50);
    expect(restored.streak, 1);
    await restored.flush();
    restored.dispose();
  });
  test('Daily challenge respects five due, two weak and three new', () {
    for (var i = 0; i < 5; i++) {
      store.recordAnswer(repo.word('w$i')!, false);
    }
    now = now.add(const Duration(minutes: 11));
    for (var i = 5; i < 7; i++) {
      store.recordAnswer(repo.word('w$i')!, false);
    }
    final builder = SessionBuilder(repo, store, rnd: Random(1));
    final qs = builder.dailyChallenge();
    expect(qs.length, 10);
    expect(qs.map((q) => q.word.id).toSet().length, 10);
    expect(
      qs
          .where((q) => store.dueWords(repo).any((w) => w.id == q.word.id))
          .length,
      5,
    );
    expect(qs.where((q) => ['w5', 'w6'].contains(q.word.id)).length, 2);
    expect(qs.where((q) => store.progressOf(q.word.id) == null).length, 3);
  });
  test('Visual approval, unique choices, strict modes and audio fallback', () {
    final w = repo.word('w0')!;
    final b = SessionBuilder(repo, store, rnd: Random(5));
    expect(b.make(QType.pictureQuiz, w), isNull);
    final options = b.make(QType.listenPick, w)!.options;
    expect(options.length, 4);
    expect(options.map((w) => normalizedText(w.text)).toSet().length, 4);
    expect(b.make(QType.spell, repo.word('phrase')!), isNull);
    expect(b.sceneHunt(repo.topics.first), isEmpty);
    final visual = SessionBuilder(
      repo,
      store,
      approvedPictures: {'w0', 'w1', 'w2', 'w3'},
      audioAvailable: false,
    );
    expect(visual.make(QType.wordToPicture, w), isNull); // Old coordinate approvals are insufficient.
    expect(visual.make(QType.listenPick, w), isNull);
    expect(visual.sceneHit(w, .2, .2), isFalse);
    expect(visual.sceneHit(w, .4, .4), isFalse);
    expect(visual.makeAny(repo.word('phrase')!, [QType.spell]), isNull);
    expect(b.scramble('apple').join(), isNot('apple'));
  });
  test('Misses retry once and never double count mastery or XP', () {
    final builder = SessionBuilder(repo, store);
    final run = SessionRun(store, repo, [
      for (var i = 0; i < 3; i++)
        builder.make(QType.listenPick, repo.word('w$i')!)!,
    ]);
    expect(run.answer(false), isTrue);
    expect(run.answer(true), isFalse);
    expect(run.total, 4);
    expect(run.advance(), isTrue);
    expect(run.advance(), isFalse);
    for (var i = 0; i < 2; i++) {
      expect(run.answer(true), isTrue);
      run.advance();
    }
    expect(run.isRetry, isTrue);
    run.answer(true);
    run.advance();
    expect(run.done, isTrue);
    expect(run.correctFirst, 2);
    expect(run.retryCorrect, 1);
    expect(store.xp, 20);
    expect(store.progressOf('w0')!.wrong, 1);
    expect(store.progressOf('w0')!.correct, 0);
    expect(store.boxOf('w0'), 0);
    expect(run.finish().map((b) => b.id), contains('first_steps'));
    expect(run.finish(), isEmpty);
    expect(store.sessions, 1);
  });
  test('Perfect session applies combo and completion bonus exactly once', () {
    final b = SessionBuilder(repo, store);
    final run = SessionRun(store, repo, [
      for (var i = 0; i < 5; i++) b.make(QType.listenPick, repo.word('w$i')!)!,
    ]);
    for (var i = 0; i < 5; i++) {
      run.answer(true);
      run.advance();
    }
    expect(run.earnedXp, 55);
    expect(store.xp, 55);
    run.finish();
    run.finish();
    expect(run.earnedXp, 75);
    expect(store.xp, 75);
    expect(store.perfectSessions, 1);
    expect(badgeDefs.length, 13);
  });
}
