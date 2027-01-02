import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/multilingual/course_progress_screen.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_badges.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_progress.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_e_test.dart' show guidedFixture;

Json categorizedFixture() {
  final raw = guidedFixture(), categories = raw['categories'] as List;
  final template = records(raw, 'categories').first;
  categories.addAll(<Json>[
    {
      ...template,
      'categoryId': 'topic-a',
      'parentId': 'test',
      'titleKey': 'Topic A',
      'order': 0,
    },
    {...template, 'categoryId': 'unit-b', 'titleKey': 'Unit B', 'order': 1},
    {
      ...template,
      'categoryId': 'topic-b',
      'parentId': 'unit-b',
      'titleKey': 'Topic B',
      'order': 0,
    },
  ]);
  final concepts = records(raw, 'concepts');
  for (var i = 0; i < concepts.length; i++) {
    concepts[i]['categoryId'] = i < 4 ? 'topic-a' : 'topic-b';
  }
  return raw;
}

void main() {
  sqfliteFfiInit();
  const profile = 'badges-test', course = 'en-bn';
  final now = DateTime(2026, 1, 20, 12);
  final catalog = Catalog.parse(categorizedFixture());
  final engine = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );

  test('Signed hierarchy partitions actual course senses into ordered units and leaf topics', () {
    final units = engine.units(course);
    expect(units.map((u) => u.id), ['test', 'unit-b']);
    expect(units.map((u) => u.senseIds.length), [4, 4]);
    expect(engine.topicBySense(course).values.toSet(), {'topic-a', 'topic-b'});
    final summary = CourseProgressSummary.calculate(
      engine,
      course,
      progress: [],
      exposures: {'bank-finance'},
      saved: {},
      now: now.millisecondsSinceEpoch,
    );
    final progress = summary.unitProgress(engine, course);
    expect(progress.map((u) => u.words), [4, 4]);
    expect(progress.map((u) => u.mastered), [0, 0]);
    expect(progress.map((u) => u.learned), [0, 0]);
  });

  test(
    'Pending category ancestry is never exposed as an approved unit or topic',
    () {
      final raw = categorizedFixture();
      (raw['rights'] as List).add(<String, Object?>{
        ...records(raw, 'rights').first,
        'rightsId': 'pending-taxonomy',
        'reviewStatus': 'pending',
      });
      records(raw, 'categories').firstWhere(
        (r) => r['categoryId'] == 'unit-b',
      )['rightsId'] = 'pending-taxonomy';
      final restricted = MultilingualEngine.fromCatalog(
        Catalog.parse(raw),
        verifiedActivePacks: {'fixture-pack@1.0.0'},
      );
      expect(restricted.units(course).map((u) => u.id), ['test']);
      expect(restricted.topicBySense(course).values.toSet(), {'topic-a'});
    },
  );

  test('Badge thresholds ignore retry, ungraded, draft or other-course sense; retain earned badge', () {
    Json answer(
      int i, {
      String skill = 'recognition',
      String session = 'visual-test',
      String outcome = 'correct',
      int first = 1,
      String? sense,
      int xp = 10,
    }) => {
      'sense_id': sense ?? 's-$i',
      'session_id': session,
      'skill': skill,
      'first_attempt': first,
      'earned_xp': xp,
      'payload': canonicalJson({'correctness': outcome}),
    };
    final events = [
      for (var i = 0; i < 50; i++) answer(i),
      answer(50, first: 0),
      answer(51, outcome: 'ungraded', xp: 0),
      answer(52, sense: 'outside'),
      answer(0, skill: 'listening'),
      answer(0, session: 'guided-text'),
    ];
    final senses = {for (var i = 0; i < 52; i++) 's-$i'};
    final progress = CourseBadgeProgress.calculate(
      events: events,
      rounds: [],
      currentSenses: senses,
      topicBySense: {for (var i = 0; i < 52; i++) 's-$i': 'topic-${i % 10}'},
      goalDays: {
        for (var i = 1; i <= 7; i++) '2026-01-${i.toString().padLeft(2, '0')}',
      },
      masteredWords: 0,
      alreadyUnlocked: {'vocabulary_legend'},
    );
    final byId = {for (final badge in progress) badge.definition.id: badge};
    expect(progress.length, 13);
    expect(byId['bookworm']!.current, 50);
    expect(byId['explorer']!.unlocked, isTrue);
    expect(byId['eagle_eye']!.current, 50);
    expect(byId['good_listener']!.current, 1);
    expect(byId['on_fire']!.unlocked, isTrue);
    expect(byId['unstoppable']!.unlocked, isFalse);
    expect(byId['vocabulary_legend']!.unlocked, isTrue);
    expect(byId['first_steps']!.unlocked, isFalse);
  });

  test('Real game evidence unlocks first steps only in its profile/course; scoped reset clears it', () async {
    final db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    addTearDown(db.close);
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    await db.createProfile('other-badges');
    const session = 'memory-badges';
    for (final word in engine.words(course).take(6)) {
      expect(
        await db.recordReviewedMemoryMatch(
          LearningEvent(
            id: '$session-${word.senseId}',
            profileId: profile,
            courseId: course,
            senseId: word.senseId,
            sessionId: session,
            skill: Skill.recognition,
            firstAttempt: true,
            outcome: Outcome.correct,
            timestamp: now.millisecondsSinceEpoch - 100,
            earnedXp: 10,
          ),
        ),
        isTrue,
      );
    }
    await db.recordReviewedMemoryCompletion(
      profile: profile,
      course: course,
      session: session,
      moves: 8,
      timestamp: now.millisecondsSinceEpoch,
    );
    final result = await CourseBadges.load(
      db,
      engine,
      profile,
      course,
      now: now,
    );
    final badges = {for (final b in result.badges) b.definition.id: b};
    expect(badges['first_steps']!.unlocked, isTrue);
    expect(badges['memory_master']!.current, 1);
    expect(badges['bookworm']!.current, 6);
    expect(
      (await db.db.query('reviewed_badges')).map((r) => r['badge_id']),
      contains('first_steps'),
    );
    final other = await CourseBadges.load(
      db,
      engine,
      profile,
      'en-es',
      now: now,
    );
    expect(other.badges.every((b) => !b.unlocked), isTrue);
    final otherProfile = await CourseBadges.load(
      db,
      engine,
      'other-badges',
      course,
      now: now,
    );
    expect(otherProfile.badges.every((b) => !b.unlocked), isTrue);
    final exported = await db.exportCourseProgress(profile, course);
    expect((exported['badges'] as List).length, 1);
    await db.resetCourseProgress(profile, course);
    expect(
      (await CourseBadges.load(
        db,
        engine,
        profile,
        course,
        now: now,
      )).badges.every((b) => !b.unlocked),
      isTrue,
    );
    expect(await db.db.query('reviewed_badges'), isEmpty);
  });

  test('Schema seven upgrades without inventing badges and preserves actual game evidence', () async {
    final directory = await Directory.systemTemp.createTemp('badges-v7');
    addTearDown(() => directory.delete(recursive: true));
    final path = '${directory.path}/progress.db';
    var db = await V3Database.open(databaseFactoryFfi, path);
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    const session = 'memory-migration';
    for (final word in engine.words(course).take(6)) {
      await db.recordReviewedMemoryMatch(
        LearningEvent(
          id: '$session-${word.senseId}',
          profileId: profile,
          courseId: course,
          senseId: word.senseId,
          sessionId: session,
          skill: Skill.recognition,
          outcome: Outcome.correct,
          firstAttempt: true,
          timestamp: now.millisecondsSinceEpoch - 100,
          earnedXp: 10,
        ),
      );
    }
    await db.recordReviewedMemoryCompletion(
      profile: profile,
      course: course,
      session: session,
      moves: 6,
      timestamp: now.millisecondsSinceEpoch,
    );
    await db.db.execute('DROP TABLE reviewed_badges');
    await db.db.execute('PRAGMA user_version=7');
    await db.close();
    db = await V3Database.open(databaseFactoryFfi, path);
    addTearDown(db.close);
    expect(await db.db.query('reviewed_badges'), isEmpty);
    expect(await db.db.query('reviewed_memory_matches'), hasLength(6));
    expect(await db.db.query('reviewed_round_results'), hasLength(1));
    final badge = await CourseBadges.load(
      db,
      engine,
      profile,
      course,
      now: now,
    );
    expect(badge.newlyUnlocked.map((b) => b.id), contains('first_steps'));
    expect(
      (await CourseBadges.load(
        db,
        engine,
        profile,
        course,
        now: now,
      )).newlyUnlocked,
      isEmpty,
    );
  });

  testWidgets(
    'Reviewed progress exposes signed unit bars and all thirteen actual badge states',
    (t) async {
      late V3Database db;
      await t.runAsync(() async {
        db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
        await db.importCatalog(catalog);
        await db.createProfile(profile);
      });
      addTearDown(db.close);
      await t.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CourseProgressScreen(
            database: db,
            engine: engine,
            profileId: profile,
            courseId: course,
            now: () => now,
          ),
        ),
      );
      for (
        var i = 0;
        i < 100 && find.byType(ListView).evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(find.byType(ListView), findsOneWidget);
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('reviewed-unit:test')),
        250,
      );
      expect(find.byKey(const ValueKey('reviewed-unit:test')), findsOneWidget);
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('reviewed-unit:unit-b')),
        180,
      );
      expect(
        find.byKey(const ValueKey('reviewed-unit:unit-b')),
        findsOneWidget,
      );
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('reviewed-badge:first_steps')),
        250,
      );
      expect(
        find.byKey(const ValueKey('reviewed-badge:first_steps')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('reviewed-badge:vocabulary_legend')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('reviewed-badges-locked:13')),
        findsOneWidget,
      );
      await t.pumpWidget(const SizedBox.shrink());
      expect(t.takeException(), isNull);
    },
  );
}
