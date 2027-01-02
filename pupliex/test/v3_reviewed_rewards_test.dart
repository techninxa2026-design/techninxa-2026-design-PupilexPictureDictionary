import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_rewards.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late V3Database db;
  const profile = 'reward-profile', course = 'en-bn', other = 'en-es';
  final day1 = DateTime(2026, 1, 2, 10), day2 = DateTime(2026, 1, 3, 10);
  Future<V3Database> open() =>
      V3Database.open(databaseFactoryFfi, '${dir.path}/test.sqlite');
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('reviewed-rewards-');
    db = await open();
    await db.importCatalog(Catalog.parse(approvedDirectFixture()));
    await db.createProfile(profile);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });
  Future<bool> award(
    String id,
    String direction,
    String sense,
    Skill skill,
    DateTime at,
  ) => db.recordEvent(
    LearningEvent(
      id: id,
      profileId: profile,
      courseId: direction,
      senseId: sense,
      sessionId: id,
      skill: skill,
      outcome: Outcome.correct,
      firstAttempt: true,
      timestamp: at.millisecondsSinceEpoch,
      earnedXp: 10,
    ),
  );

  test('Reviewed course XP and achieved goal history stay scoped to course and local day', () async {
    await db.setReviewedDailyGoal(
      profile,
      20,
      timestamp: day1.millisecondsSinceEpoch,
    );
    await award('one', course, 'bank-finance', Skill.production, day1);
    await award('two', course, 'bank-river', Skill.speech, day1);
    await award('other-one', other, 'bank-finance', Skill.production, day1);
    final first = await CourseRewards.load(db, profile, course, now: day1);
    expect(first.totalXp, 20);
    expect(first.todayXp, 20);
    expect(first.goalReachedToday, isTrue);
    expect(first.goalDays, {'2026-01-02'});
    expect(first.activeStreak, 1);
    final otherFirst = await CourseRewards.load(db, profile, other, now: day1);
    expect(otherFirst.todayXp, 10);
    expect(otherFirst.goalReachedToday, isFalse);
    // A later target change does not invent or remove historical achieved goals.
    await db.setReviewedDailyGoal(
      profile,
      60,
      timestamp: day2.millisecondsSinceEpoch,
    );
    await award('three', course, 'bank-river', Skill.production, day2);
    final second = await CourseRewards.load(db, profile, course, now: day2);
    expect(second.totalXp, 30);
    expect(second.todayXp, 10);
    expect(second.goal, 60);
    expect(second.goalDays, {'2026-01-02'});
    expect(second.goalReachedToday, isFalse);
    expect(second.activeStreak, 2);
    expect(second.goalStreak, 1);
    expect(second.recentDays, hasLength(14));
    expect(second.recentDays.last.xp, 10);
    await db.resetCourseProgress(profile, course);
    final reset = await CourseRewards.load(db, profile, course, now: day2);
    expect(reset.totalXp, 0);
    expect(reset.goalDays, isEmpty);
    expect(reset.activeStreak, 2);
    expect(
      (await CourseRewards.load(db, profile, other, now: day2)).totalXp,
      10,
    );
  });

  test(
    'Lowering the goal records a real current-day crossing without backdating',
    () async {
      await db.setReviewedDailyGoal(
        profile,
        50,
        timestamp: day1.millisecondsSinceEpoch,
      );
      await award('one', course, 'bank-finance', Skill.production, day1);
      expect(
        (await CourseRewards.load(db, profile, course, now: day1)).goalDays,
        isEmpty,
      );
      await db.setReviewedDailyGoal(
        profile,
        10,
        timestamp: day1.millisecondsSinceEpoch + 1000,
      );
      final now = day1.add(const Duration(seconds: 1));
      expect(
        (await CourseRewards.load(db, profile, course, now: now)).goalDays,
        {'2026-01-02'},
      );
      await db.setReviewedDailyGoal(
        profile,
        150,
        timestamp: now.millisecondsSinceEpoch + 1,
      );
      final increased = await CourseRewards.load(
        db,
        profile,
        course,
        now: now.add(const Duration(milliseconds: 1)),
      );
      expect(increased.goalReachedToday, isTrue);
      expect(increased.todayXp, 10);
      expect(increased.goal, 150);
      expect(increased.level, 1);
      expect(increased.levelTitle, 'Seedling');
    },
  );

  test(
    'Flashcard self-rating records activity without creating XP or a goal',
    () async {
      await db.setReviewedDailyGoal(
        profile,
        10,
        timestamp: day1.millisecondsSinceEpoch,
      );
      await db.rateFlashcard(
        profile,
        course,
        'bank-finance',
        know: true,
        timestamp: day1.millisecondsSinceEpoch,
      );
      final summary = await CourseRewards.load(db, profile, course, now: day1);
      expect(summary.totalXp, 0);
      expect(summary.todayXp, 0);
      expect(summary.activeStreak, 1);
      expect(summary.goalDays, isEmpty);
      expect(await db.db.query('events'), isEmpty);
    },
  );

  test('Schema four migration preserves old reward events without inventing old goals', () async {
    await award('old', course, 'bank-finance', Skill.production, day1);
    await db.db.execute('DROP TABLE reviewed_badges');
    await db.db.execute('DROP TABLE reviewed_memory_matches');
    await db.db.execute('DROP TABLE reviewed_lightning_steps');
    await db.db.execute('DROP TABLE reviewed_bonus_events');
    await db.db.execute('DROP TABLE reviewed_round_results');
    await db.db.execute('DROP TABLE reviewed_goal_preferences');
    await db.db.execute('DROP TABLE course_goal_days');
    await db.db.execute('DROP INDEX reviewed_events_course_time');
    await db.db.execute('PRAGMA user_version=4');
    await db.close();
    db = await open();
    expect(await db.db.getVersion(), V3Database.version);
    final rewards = await CourseRewards.load(db, profile, course, now: day2);
    expect(rewards.totalXp, 10);
    expect(rewards.todayXp, 0);
    expect(rewards.goalDays, isEmpty);
    expect(rewards.activeStreak, 1);
  });
}
