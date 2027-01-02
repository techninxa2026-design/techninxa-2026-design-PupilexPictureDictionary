import 'dart:math';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/guided/guided_learning.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_rewards.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_e_test.dart' show guidedFixture;

void main() {
  sqfliteFfiInit();
  final catalog = Catalog.parse(guidedFixture());
  final engine = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );
  const profile = 'round-profile', course = 'en-bn';
  final now = DateTime(2026, 1, 3, 10);
  late V3Database db;
  late GuidedLearning daily;
  setUp(() async {
    db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    await db.setReviewedDailyGoal(
      profile,
      60,
      timestamp: now.millisecondsSinceEpoch,
    );
    daily = GuidedLearning(
      database: db,
      engine: engine,
      profileId: profile,
      courseId: course,
      dailyDate: now,
      clock: () => now.millisecondsSinceEpoch,
      random: Random(7),
    );
  });
  tearDown(() => db.close());
  String correct(GuidedTask task) => task.choice
      ? task.senseId
      : engine.word(course, task.senseId).target.headword;

  test('Reviewed first-attempt combos and perfect round bonuses are earned once and remain separate from mastery', () async {
    var state = (await daily.start())!;
    while (!state.complete) {
      if (state.stage == GuidedStage.prompt) {
        if (state.correct == 2) {
          final results = await Future.wait([
            daily.answer(state, correct(state.current), cueReady: true),
            daily.answer(state, correct(state.current), cueReady: true),
          ]);
          state = results.first;
          expect(state.xp, 35);
          expect(state.combo, 3);
        } else {
          state = await daily.answer(
            state,
            correct(state.current),
            cueReady: true,
          );
        }
      } else {
        state = await daily.advance(state);
      }
    }
    expect(state.questions, 8);
    expect(state.correct, 8);
    expect(state.combo, 8);
    expect(state.xp, 110); // 80 base + two 5-XP combos + 20 perfect.
    final events = await db.db.query('events');
    expect(events, hasLength(8));
    expect(events.map((r) => r['earned_xp']).toSet(), {10});
    final bonuses = await db.db.query('reviewed_bonus_events');
    expect(
      bonuses.map((r) => r['earned_xp']).toList()
        ..sort((a, b) => (a as int).compareTo(b as int)),
      [5, 5, 20],
    );
    final round = (await db.db.query('reviewed_round_results')).single;
    expect(round['perfect'], 1);
    expect(round['mode'], 'daily');
    expect((await daily.start(next: true))!.xp, 110);
    expect(await db.db.query('reviewed_bonus_events'), hasLength(3));
    final rewards = await CourseRewards.load(db, profile, course, now: now);
    expect(rewards.totalXp, 110);
    expect(rewards.todayXp, 110);
    expect(rewards.level, 2);
    expect(rewards.goalReachedToday, isTrue);
  });

  test('A first-attempt error and retry break the combo and cannot receive a perfect bonus', () async {
    var state = (await daily.start())!;
    for (var i = 0; i < 2; i++) {
      state = await daily.answer(state, correct(state.current), cueReady: true);
      state = await daily.advance(state);
    }
    final task = state.current;
    final wrong = task.choice
        ? task.options.firstWhere((id) => id != task.senseId)
        : 'not a correct answer';
    state = await daily.answer(state, wrong, cueReady: true);
    expect(state.combo, 0);
    state = await daily.advance(state);
    expect(state.stage, GuidedStage.retry);
    state = await daily.answer(state, correct(state.current), cueReady: true);
    expect(state.combo, 0);
    expect(state.xp, 20);
    state = await daily.advance(state);
    while (!state.complete) {
      if (state.stage == GuidedStage.prompt) {
        state = await daily.answer(
          state,
          correct(state.current),
          cueReady: true,
        );
      } else {
        state = await daily.advance(state);
      }
    }
    expect(state.correct, 7);
    expect(state.xp, 75); // 70 base, one combo after the mistake.
    final result = (await db.db.query('reviewed_round_results')).single;
    expect(result['perfect'], 0);
    expect(await db.db.query('reviewed_bonus_events'), hasLength(1));
  });

  test('Schema five migration retains earned base XP and historical goals without fabricated bonuses', () async {
    final dir = await Directory.systemTemp.createTemp('round-schema-five-');
    Future<V3Database> open() =>
        V3Database.open(databaseFactoryFfi, '${dir.path}/test.sqlite');
    var database = await open();
    try {
      await database.importCatalog(catalog);
      await database.createProfile(profile);
      await database.setReviewedDailyGoal(
        profile,
        10,
        timestamp: now.millisecondsSinceEpoch,
      );
      await database.recordEvent(
        LearningEvent(
          id: 'historical-base',
          profileId: profile,
          courseId: course,
          senseId: 'bank-finance',
          sessionId: 'old-session',
          skill: Skill.production,
          outcome: Outcome.correct,
          firstAttempt: true,
          timestamp: now.millisecondsSinceEpoch,
          earnedXp: 10,
        ),
      );
      await database.db.execute('DROP TABLE reviewed_badges');
      await database.db.execute('DROP TABLE reviewed_memory_matches');
      await database.db.execute('DROP TABLE reviewed_lightning_steps');
      await database.db.execute('DROP TABLE reviewed_bonus_events');
      await database.db.execute('DROP TABLE reviewed_round_results');
      await database.db.execute('PRAGMA user_version=5');
      await database.close();
      database = await open();
      expect(await database.db.getVersion(), V3Database.version);
      final rewards = await CourseRewards.load(
        database,
        profile,
        course,
        now: now,
      );
      expect(rewards.totalXp, 10);
      expect(rewards.goalReachedToday, isTrue);
      expect(await database.db.query('reviewed_round_results'), isEmpty);
      expect(await database.db.query('reviewed_bonus_events'), isEmpty);
    } finally {
      await database.close();
      await dir.delete(recursive: true);
    }
  });
}
