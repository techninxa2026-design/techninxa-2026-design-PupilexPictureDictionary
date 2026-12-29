import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;
import 'v3_phase_a_test.dart' show fixtureCatalog;

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late V3Database db;
  Future<V3Database> open() =>
      V3Database.open(databaseFactoryFfi, '${dir.path}/test.sqlite');
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('flashcard-db');
    db = await open();
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test(
    'Flashcard self-ratings are per-course reminders, never grades or XP',
    () async {
      await db.importCatalog(Catalog.parse(approvedDirectFixture()));
      await db.createProfile('fixture-profile');
      Future<bool> rate(String course, bool know, int now) => db.rateFlashcard(
        'fixture-profile',
        course,
        'bank-finance',
        know: know,
        timestamp: now,
      );
      expect(await rate('en-bn', true, 1000), isTrue);
      var rows = await db.flashcardReviews('fixture-profile', 'en-bn');
      expect(rows.single['box'], 1);
      expect(rows.single['due_at'], 1000 + 86400000);
      expect(
        await rate('en-bn', true, 1001),
        isFalse,
        reason: 'Early repeated know must not advance reminder box',
      );
      expect(await rate('en-bn', false, 1002), isTrue);
      rows = await db.flashcardReviews('fixture-profile', 'en-bn');
      expect(rows.single['box'], 0);
      expect(rows.single['due_at'], 1002 + 600000);
      expect(await db.flashcardReviews('fixture-profile', 'en-es'), isEmpty);
      expect(await db.courseProgress('fixture-profile', 'en-bn'), isEmpty);
      expect(await db.db.query('events'), isEmpty);
      expect(await db.guidedExposures('fixture-profile', 'en-bn'), {
        'bank-finance',
      });
      expect(
        (await db.exportCourseProgress(
          'fixture-profile',
          'en-bn',
        ))['flashcardReviews'],
        hasLength(1),
      );
      expect(await rate('en-es', true, 1003), isTrue);
      await db.resetCourseProgress('fixture-profile', 'en-bn');
      expect(await db.flashcardReviews('fixture-profile', 'en-bn'), isEmpty);
      expect(
        await db.flashcardReviews('fixture-profile', 'en-es'),
        hasLength(1),
      );
    },
  );

  test('Pending or missing approved course cannot rate study cards', () async {
    await db.importCatalog(Catalog.parse(fixtureCatalog()));
    await db.createProfile('fixture-profile');
    await expectLater(
      db.rateFlashcard(
        'fixture-profile',
        'en-bn',
        'bank-finance',
        know: true,
        timestamp: 1000,
      ),
      throwsA(isA<DataViolation>()),
    );
    expect(await db.flashcardReviews('fixture-profile', 'en-bn'), isEmpty);
  });

  test('Schema two upgrades to current without changing existing graded progress or bookmarks', () async {
    await db.importCatalog(Catalog.parse(approvedDirectFixture()));
    await db.createProfile('fixture-profile');
    await db.saveSense(
      'fixture-profile',
      'en-bn',
      'bank-finance',
      true,
      timestamp: 1,
    );
    await db.recordEvent(
      LearningEvent(
        id: 'fixture-event',
        profileId: 'fixture-profile',
        courseId: 'en-bn',
        senseId: 'bank-finance',
        sessionId: 'fixture-session',
        skill: Skill.production,
        outcome: Outcome.correct,
        firstAttempt: true,
        timestamp: 1000,
        earnedXp: 10,
      ),
    );
    await db.db.execute('DROP TABLE reviewed_badges');
    await db.db.execute('DROP TABLE reviewed_memory_matches');
    await db.db.execute('DROP TABLE reviewed_lightning_steps');
    await db.db.execute('DROP TABLE reviewed_bonus_events');
    await db.db.execute('DROP TABLE reviewed_round_results');
    await db.db.execute('DROP TABLE reviewed_goal_preferences');
    await db.db.execute('DROP TABLE course_goal_days');
    await db.db.execute('DROP INDEX reviewed_events_course_time');
    await db.db.execute('DROP TABLE focused_guided_sessions');
    await db.db.execute('DROP TABLE flashcard_reviews');
    await db.db.execute('PRAGMA user_version=2');
    await db.close();
    db = await open();
    expect(await db.db.getVersion(), V3Database.version);
    expect(
      (await db.progress(
        'fixture-profile',
        'en-bn',
        'bank-finance',
        Skill.production,
      ))!['correct'],
      1,
    );
    expect(await db.savedSenses('fixture-profile', 'en-bn'), ['bank-finance']);
    expect(await db.flashcardReviews('fixture-profile', 'en-bn'), isEmpty);
    expect(
      await db.rateFlashcard(
        'fixture-profile',
        'en-bn',
        'bank-finance',
        know: true,
        timestamp: 1001,
      ),
      isTrue,
    );
    expect(await db.db.query('events'), hasLength(1));
  });
}
