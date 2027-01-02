import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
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
  const profile = 'external-round-profile', course = 'en-bn';
  final now = DateTime(2026, 1, 3, 10);
  late V3Database db;
  setUp(() async {
    db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    await db.importCatalog(catalog);
    await db.createProfile(profile);
  });
  tearDown(() => db.close());
  String sense(int i) => engine.words(course)[i].senseId;
  LearningEvent event(String session, int i, {bool correct = true}) =>
      LearningEvent(
        id: '$session-$i',
        profileId: profile,
        courseId: course,
        senseId: sense(i),
        sessionId: session,
        skill: Skill.recognition,
        outcome: correct ? Outcome.correct : Outcome.incorrect,
        firstAttempt: true,
        timestamp: now.millisecondsSinceEpoch + i,
        earnedXp: correct ? 10 : 0,
      );
  Future<({bool recorded, int combo, int bonus})> answer(
    String session,
    int i, {
    bool correct = true,
  }) => db.recordReviewedLightningStep(
    profile: profile,
    course: course,
    session: session,
    ordinal: i,
    senseId: sense(i),
    timestamp: now.millisecondsSinceEpoch + i,
    event: event(session, i, correct: correct),
  );
  test('Lightning rewards are atomic and idempotent: combos and perfect completed round', () async {
    const session = 'lightning-test';
    for (var i = 0; i < 6; i++) {
      final result = await answer(session, i);
      expect(result.recorded, isTrue);
      expect(result.combo, i + 1);
      expect(result.bonus, i == 2 || i == 5 ? 5 : 0);
    }
    expect((await answer(session, 5)).bonus, 5);
    final bonus = await db.finishReviewedLightning(
      profile: profile,
      course: course,
      session: session,
      planned: 6,
      timedOut: false,
      timestamp: now.millisecondsSinceEpoch + 10,
    );
    expect(bonus, 20);
    expect(
      await db.finishReviewedLightning(
        profile: profile,
        course: course,
        session: session,
        planned: 6,
        timedOut: false,
        timestamp: now.millisecondsSinceEpoch + 12,
      ),
      20,
    );
    final result = (await db.db.query('reviewed_round_results')).single;
    expect(result['mode'], 'lightning');
    expect(result['perfect'], 1);
    expect(await db.db.query('reviewed_bonus_events'), hasLength(3));
    expect(
      (await CourseRewards.load(
        db,
        profile,
        course,
        now: now.add(const Duration(seconds: 1)),
      )).totalXp,
      90,
    );
  });
  test(
    'Lightning skip breaks combo; partial timeout cannot receive perfect XP',
    () async {
      const session = 'lightning-partial';
      expect((await answer(session, 0)).combo, 1);
      final skip = await db.recordReviewedLightningStep(
        profile: profile,
        course: course,
        session: session,
        ordinal: 1,
        senseId: sense(1),
        timestamp: now.millisecondsSinceEpoch + 1,
      );
      expect(skip.recorded, isFalse);
      expect(skip.combo, 0);
      expect((await answer(session, 2)).combo, 1);
      expect((await answer(session, 3)).combo, 2);
      expect(
        await db.finishReviewedLightning(
          profile: profile,
          course: course,
          session: session,
          planned: 6,
          timedOut: true,
          timestamp: now.millisecondsSinceEpoch + 10,
        ),
        0,
      );
      final result = (await db.db.query('reviewed_round_results')).single;
      expect(result['perfect'], 0);
      expect(result['attempted'], 3);
      expect(await db.db.query('reviewed_bonus_events'), isEmpty);
      expect(
        (await CourseRewards.load(
          db,
          profile,
          course,
          now: now.add(const Duration(seconds: 1)),
        )).totalXp,
        30,
      );
    },
  );
  test('Completed memory game records one win, never manufactures XP', () async {
    // A completion without six verified matches cannot earn an achievement.
    await expectLater(
      db.recordReviewedMemoryCompletion(
        profile: profile,
        course: course,
        session: 'memory-test',
        moves: 9,
        timestamp: now.millisecondsSinceEpoch,
      ),
      throwsA(isA<DataViolation>()),
    );
    // Recall is already due later; each match is still real but cannot farm XP.
    for (var i = 0; i < 6; i++) {
      await db.recordEvent(event('prior', i));
      final match = LearningEvent(
        id: 'memory-test-$i',
        profileId: profile,
        courseId: course,
        senseId: sense(i),
        sessionId: 'memory-test',
        skill: Skill.recognition,
        outcome: Outcome.correct,
        firstAttempt: true,
        timestamp: now.millisecondsSinceEpoch + 100 + i,
        earnedXp: 10,
      );
      expect(await db.recordReviewedMemoryMatch(match), isFalse);
    }
    final completed = await db.recordReviewedMemoryCompletion(
      profile: profile,
      course: course,
      session: 'memory-test',
      moves: 9,
      timestamp: now.millisecondsSinceEpoch,
    );
    expect(completed, isTrue);
    expect(
      await db.recordReviewedMemoryCompletion(
        profile: profile,
        course: course,
        session: 'memory-test',
        moves: 9,
        timestamp: now.millisecondsSinceEpoch,
      ),
      isFalse,
    );
    final result = (await db.db.query('reviewed_round_results')).single;
    expect(result['mode'], 'memory');
    expect(result['planned'], 6);
    expect(result['correct'], 6);
    expect(result['perfect'], 0);
    expect(await db.db.query('events'), hasLength(6));
    expect(await db.db.query('reviewed_bonus_events'), isEmpty);
  });
}
