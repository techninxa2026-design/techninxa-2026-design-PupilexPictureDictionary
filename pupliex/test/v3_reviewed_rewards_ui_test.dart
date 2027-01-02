import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_progress_screen.dart';
import 'package:pupliex/v3/multilingual/course_rewards.dart';
import 'package:pupliex/v3/multilingual/reviewed_course_home.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;

void main() {
  sqfliteFfiInit();
  const profile = 'reward-profile', course = 'en-bn', other = 'en-es';
  final now = DateTime(2026, 1, 3, 10);
  late V3Database db;
  late MultilingualEngine engine;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final catalog = Catalog.parse(approvedDirectFixture());
    engine = MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
    );
    db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    await db.setReviewedDailyGoal(
      profile,
      20,
      timestamp: now.millisecondsSinceEpoch,
    );
    for (final (id, direction, sense) in [
      ('a', course, 'bank-finance'),
      ('b', course, 'bank-river'),
      ('c', other, 'bank-finance'),
    ]) {
      await db.recordEvent(
        LearningEvent(
          id: id,
          profileId: profile,
          courseId: direction,
          senseId: sense,
          sessionId: id,
          skill: Skill.production,
          outcome: Outcome.correct,
          firstAttempt: true,
          timestamp: now.millisecondsSinceEpoch,
          earnedXp: 10,
        ),
      );
    }
  });
  tearDown(() => db.close());
  Future<void> waitFor(WidgetTester t, Finder finder) async {
    for (var i = 0; i < 80; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 40));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail('Expected $finder');
  }

  testWidgets(
    'Reviewed home shows actual course XP and goal, then updates for another course',
    (t) async {
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                ReviewedCourseHome(
                  engine: engine,
                  languageName: (s) => s,
                  onWords: (_) async {},
                  onBrowse: (_) async {},
                  onGuided: (_) async {},
                  onProgress: (_) async {},
                  onLoadRewards: (c) =>
                      CourseRewards.load(db, profile, c.id, now: now),
                ),
              ],
            ),
          ),
        ),
      );
      final xp = find.byKey(const ValueKey('reviewed-home-xp'));
      final goal = find.byKey(const ValueKey('reviewed-home-goal'));
      await waitFor(t, xp);
      expect(t.widget<Text>(xp).data, contains('20 XP'));
      expect(t.widget<Text>(goal).data, contains('20/20 XP'));
      final otherCourse = find.byKey(
        const ValueKey('reviewed-home-course:en-es'),
      );
      await t.scrollUntilVisible(
        otherCourse,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(otherCourse);
      await t.pumpAndSettle();
      await t.tap(otherCourse);
      await t.pump();
      await waitFor(
        t,
        find.byKey(const ValueKey('reviewed-home-selected:en-es')),
      );
      await waitFor(t, find.text('Total: 10 XP'));
      expect(t.widget<Text>(xp).data, contains('10 XP'));
      expect(t.widget<Text>(goal).data, contains('10/20 XP'));
    },
  );

  testWidgets(
    'Reviewed progress displays actual earned rewards and a 14-day calendar',
    (t) async {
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
      final xp = find.byKey(const ValueKey('reviewed-progress-total-xp'));
      await waitFor(t, xp);
      expect(t.widget<Text>(xp).data, contains('20 XP'));
      expect(
        find.byKey(const ValueKey('reviewed-progress-goal')),
        findsOneWidget,
      );
      final today = find.byKey(
        const ValueKey('reviewed-progress-day:2026-01-03'),
      );
      await t.scrollUntilVisible(
        today,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      expect(today, findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
