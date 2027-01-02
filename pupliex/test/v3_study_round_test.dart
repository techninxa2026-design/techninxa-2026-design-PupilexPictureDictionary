import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/v3/preview/picture_study.dart';
import 'package:pupliex/v3/multilingual/language_rules.dart';
import 'package:pupliex/v3/preview/study_production.dart';
import 'package:pupliex/v3/preview/study_review_schedule.dart';
import 'package:pupliex/v3/preview/study_round.dart';
import 'package:pupliex/v3/preview/study_coverage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/study_progress.dart';
import 'v3_private_review_schedule_test.dart' show prompt;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const es = StudyDirection.englishSpanish;
  const bn = StudyDirection.englishBengali;
  final words = List.generate(25, (i) => prompt('id$i', 'target-$i'));
  late DateTime now;
  late ProgressStore store;

  setUp(() async {
    now = DateTime(2026, 12, 29, 10);
    store = await freshStudyProgress();
    await store.selectStudyCourse(es.name);
  });
  tearDown(() => store.dispose());
  Future<StudyRound> open(
    StudyRoundKind kind, {
    int count = 25,
    String topic = 't',
  }) => StudyRound.open(
    kind: kind,
    history: store.studyHistory(),
    clock: () => now,
    direction: StudyDirection.values.byName(store.studyCourse),
    topic: topic,
    prompts: words.take(count).toList(),
  );

  test('Course coverage uses unique words and local calendar days', () async {
    final history = store.studyHistory();
    final pool = words.map((p) => p.word);
    expect(StudyCoverage(history, []).complete, isFalse);
    for (final day in ['2026-12-31', '2027-01-01', '2027-01-01']) {
      expect(await history.save(word: pool.first.id, day: day), isTrue);
    }
    expect(history.countOn('2027-01-01'), 1);
    expect(courseActivityStreak(history, DateTime(2027, 1, 2)), 2);
    expect(courseActivityStreak(history, DateTime(2027, 1, 3)), 0);
    expect(StudyCoverage(history, pool).fraction, 1 / 25);
    expect(StudyCoverage(history, pool.take(1)).complete, isTrue);
    expect(await store.selectStudyCourse(bn.name), isTrue);
    expect(StudyCoverage(store.studyHistory(), pool).practiced, 0);
    expect(store.xp, 0);
    expect(store.wordsMastered, 0);
    final restored = await ProgressStore.load();
    addTearDown(restored.dispose);
    expect(StudyCoverage(restored.studyHistory(es.name), pool).practiced, 1);
    expect(
      courseActivityStreak(restored.studyHistory(), DateTime(2027, 1, 2)),
      0,
    );
  });

  test('Long phrases preserve spaces, accents and whole Bengali graphemes', () {
    for (final text in ['বাংলা শব্দ', 'árbol con flores', 'a long example']) {
      final letters = graphemeTiles(List.filled(12, text).join(' '));
      final grouped = StudyProductionCatalog.tileGroups(letters);
      expect(grouped.length, inInclusiveRange(2, 40));
      expect(grouped.join(), letters.join());
      expect(grouped.expand(graphemeTiles), orderedEquals(letters));
    }
  });

  test('Reset affects only the selected course and its reminders', () async {
    for (final course in [es, bn]) {
      await store.selectStudyCourse(course.name);
      final cards = await open(StudyRoundKind.cards);
      expect(await cards.advance(remembered: true), isTrue);
      expect(store.studyHistory().count, 1);
    }
    expect(await StudyReviewSchedule.clearCourse(bn), isTrue);
    expect(await store.studyHistory().clear(), isTrue);
    expect(store.studyHistory().count, 0);
    expect(
      (await open(StudyRoundKind.cards))
          .schedules[StudyReviewSkill.recognition]!
          .validEntries,
      isEmpty,
    );
    await store.selectStudyCourse(es.name);
    expect(store.studyHistory().count, 1);
    expect(
      (await open(StudyRoundKind.cards))
          .schedules[StudyReviewSkill.recognition]!
          .validEntries,
      hasLength(1),
    );
  });

  test(
    'Course, interface, picture bookmarks and legacy progress remain separate',
    () async {
      await store.bookmarkReading('picture', 'abc');
      expect(await store.selectStudyCourse('picture'), isFalse);
      expect(store.studyCourse, es.name);
      expect(store.readingDirection, 'picture');
      final deck = await open(StudyRoundKind.lesson);
      expect(deck.tasks.length, 5);
      expect(deck.teaching, isTrue);
      for (var i = 0; i < 5; i++) {
        expect(await deck.advance(), isTrue);
      }
      expect(deck.teaching, isFalse);
      expect(store.studyHistory().count, 0);
      expect(await deck.advance(remembered: false), isTrue);
      expect(deck.retries, [0]);
      expect(store.studyHistory().count, 1);
      final word = deck.current.prompt.word.id;
      store.dispose();
      store = await ProgressStore.load();
      expect(store.studyCourse, es.name);
      expect(store.studyHistory().currentLesson, 't');
      await store.selectStudyCourse(bn.name);
      expect(store.studyHistory().currentLesson, isNull);
      expect((await open(StudyRoundKind.lesson)).teaching, isTrue);
      expect(store.studyHistory().count, 0);
      await store.selectStudyCourse(es.name);
      final resumed = await open(StudyRoundKind.lesson);
      expect(resumed.teaching, isFalse);
      expect(resumed.current.prompt.word.id, word);
      expect(resumed.index, 1);
      expect(resumed.retries, [0]);
      for (var i = 1; i < 5; i++) {
        expect(await resumed.advance(remembered: true), isTrue);
      }
      expect(resumed.retrying, isTrue);
      expect(await resumed.advance(), isTrue);
      expect(resumed.complete, isTrue);
      expect(store.studyHistory().currentLesson, isNull);
      expect(store.studyHistory().countOn(dayKey(now)), 5);
      expect((await open(StudyRoundKind.lesson)).current.prompt.word.id, 'id5');
      expect(store.wordsSeen, 0);
      expect(store.xp, 0);
      expect(store.sessions, 0);
      final prefs = await SharedPreferences.getInstance();
      expect(
        jsonEncode([for (final k in prefs.getKeys()) prefs.get(k)]),
        isNot(contains('target-')),
      );
    },
  );

  test(
    'Daily due, weak, new quotas, uniqueness, date and scope isolation',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final schedule = await StudyReviewSchedule.open(
        prefs,
        direction: es,
        skill: StudyReviewSkill.recognition,
        prompts: words,
        clock: () => now.millisecondsSinceEpoch,
      );
      for (final p in words.take(7)) {
        expect(await schedule.rate(p, remembered: true), isTrue);
      }
      now = now.add(const Duration(days: 2));
      for (final p in words.skip(7).take(3)) {
        expect(await schedule.rate(p, remembered: false), isTrue);
      }
      final daily = await open(StudyRoundKind.daily);
      final ids = daily.tasks.map((t) => t.prompt.word.id).toSet();
      expect(ids.length, 10);
      expect(
        ids.intersection(words.take(7).map((p) => p.word.id).toSet()).length,
        5,
      );
      expect(
        ids
            .intersection(words.skip(7).take(3).map((p) => p.word.id).toSet())
            .length,
        2,
      );
      expect(await daily.advance(remembered: true), isTrue);
      expect((await open(StudyRoundKind.daily)).index, 1);
      final mixed = await open(StudyRoundKind.mixed, count: 2);
      expect(mixed.total, 2);
      expect(await mixed.advance(remembered: true), isTrue);
      expect((await open(StudyRoundKind.mixed, count: 2)).index, 1);
      expect((await open(StudyRoundKind.mixed, count: 3)).index, 0);
      expect((await open(StudyRoundKind.cards, count: 2)).index, 0);
      for (var i = 1; i < 10; i++) {
        expect(await daily.advance(remembered: true), isTrue);
      }
      expect((await open(StudyRoundKind.daily)).complete, isTrue);
      await store.selectStudyCourse(bn.name);
      expect((await open(StudyRoundKind.daily)).complete, isFalse);
      await store.selectStudyCourse(es.name);
      now = now.add(const Duration(days: 1));
      expect((await open(StudyRoundKind.daily)).complete, isFalse);
      expect(store.studyHistory().countOn(dayKey(now)), 0);
    },
  );

  test(
    'A missing voice cannot schedule listening and a duplicate tap cannot skip',
    () async {
      final round = await open(StudyRoundKind.mixed, count: 3);
      final both = await Future.wait([
        round.advance(remembered: true),
        round.advance(remembered: true),
      ]);
      expect(both, [true, false]);
      await round.advance(remembered: true);
      final task = round.current;
      expect(task.skill, StudyReviewSkill.listening);
      expect(await round.advance(remembered: true, heard: false), isTrue);
      expect(
        round.schedules[StudyReviewSkill.listening]!.entry(task.prompt),
        isNull,
      );
      expect(
        round.schedules[StudyReviewSkill.recognition]!.entry(task.prompt),
        isNotNull,
      );
      expect(store.studyHistory().count, 3);
    },
  );

  test(
    'Changed term, removed word or invalid checkpoint restarts discovery',
    () async {
      final d = await open(StudyRoundKind.lesson);
      await d.advance();
      expect((await open(StudyRoundKind.lesson)).index, 1);
      final changed = await StudyRound.open(
        kind: StudyRoundKind.lesson,
        history: store.studyHistory(),
        direction: es,
        topic: 't',
        prompts: [prompt('id0', 'updated'), ...words.skip(1)],
      );
      expect(changed.index, 0);
      expect(changed.current.prompt.target, 'updated');
      expect((await open(StudyRoundKind.lesson, count: 1)).index, 0);
      await store.studyHistory().save(
        key: 'lesson.t',
        checkpoint: {'items': 42},
      );
      expect((await open(StudyRoundKind.lesson)).index, 0);
    },
  );
}
