import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_progress_screen.dart';
import 'package:pupliex/v3/multilingual/course_progress.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;

void main() {
  sqfliteFfiInit();
  const profile = 'multilingual-local';
  late V3Database db;
  late MultilingualEngine engine;

  setUp(() async {
    final catalog = Catalog.parse(approvedDirectFixture());
    engine = MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
    );
    db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    final course = 'en-es';
    // Four spaced first-attempt recalls yield box 4 in this direction only.
    for (var i = 0; i < 4; i++) {
      final id = 'spanish-$i';
      expect(
        await db.recordEvent(
          LearningEvent(
            id: id,
            profileId: profile,
            courseId: course,
            senseId: 'bank-finance',
            sessionId: id,
            skill: Skill.production,
            outcome: Outcome.correct,
            firstAttempt: true,
            timestamp: 1000 + i * 31 * 24 * 60 * 60 * 1000,
            earnedXp: 10,
            response: 'banco',
          ),
        ),
        isTrue,
      );
    }
    // A different language and an ungraded exposure cannot contribute.
    expect(
      await db.recordEvent(
        LearningEvent(
          id: 'other-course',
          profileId: profile,
          courseId: 'en-bn',
          senseId: 'bank-river',
          sessionId: 'other-course',
          skill: Skill.production,
          outcome: Outcome.correct,
          firstAttempt: true,
          timestamp: 1000,
          earnedXp: 10,
          response: 'তীর',
        ),
      ),
      isTrue,
    );
    expect(
      await db.recordEvent(
        LearningEvent(
          id: 'exposure',
          profileId: profile,
          courseId: course,
          senseId: 'bank-river',
          sessionId: 'exposure',
          skill: Skill.production,
          outcome: Outcome.ungraded,
          firstAttempt: true,
          timestamp: 1000,
          earnedXp: 0,
          response: '',
        ),
      ),
      isTrue,
    );
  });
  tearDown(() async => db.close());

  Future<void> mount(
    WidgetTester t,
    Widget child, {
    Size size = const Size(900, 1200),
    double scale = 1,
  }) async {
    await t.binding.setSurfaceSize(size);
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: child,
      ),
    );
  }

  Future<void> eventually(WidgetTester t, Finder finder) async {
    for (var i = 0; i < 100; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 40));
      if (finder.evaluate().isNotEmpty) return;
    }
    fail('Expected widget: $finder');
  }

  testWidgets(
    'Course stats report current reviewed boxes, not exposures or other directions',
    (t) async {
      await mount(
        t,
        CourseProgressScreen(
          database: db,
          engine: engine,
          profileId: profile,
          courseId: 'en-es',
        ),
      );
      await eventually(t, find.text('Words studied or attempted: 2/2'));
      expect(find.text('Learned: 1/2 · Mastered: 1/2'), findsOneWidget);
      expect(find.text('Learned: 0/2 · Mastered: 0/2'), findsNWidgets(2));
    },
  );

  testWidgets(
    'Each reviewed word row shows its own target-course skill status',
    (t) async {
      await mount(
        t,
        CourseVocabularyScreen(
          engine: engine,
          database: db,
          course: engine.courses['en-es']!,
        ),
      );
      await eventually(t, find.text('Typing / recall: Mastered'));
      final row = find.ancestor(
        of: find.text('banco'),
        matching: find.byType(ListTile),
      );
      expect(row, findsOneWidget);
      expect(
        find.descendant(
          of: row,
          matching: find.text('Typing / recall: Mastered'),
        ),
        findsOneWidget,
      );
      final river = find.ancestor(
        of: find.text('orilla'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(
          of: river,
          matching: find.text('Typing / recall: Not learned'),
        ),
        findsOneWidget,
      );
    },
  );

  test(
    'A wrong due recall lowers current mastery while historical recall remains',
    () async {
      const course = 'en-es';
      Future<CourseProgressSummary> read() async =>
          CourseProgressSummary.calculate(
            engine,
            course,
            progress: await db.courseProgress(profile, course),
            exposures: await db.guidedExposures(profile, course),
            saved: const {},
            now: DateTime.now().millisecondsSinceEpoch,
          );
      final before = await read();
      expect(
        before.statusFor('bank-finance')[Skill.production],
        ReviewedSkillStatus.mastered,
      );
      expect(before.learnedWords, 1);
      expect(
        before.masteredWords,
        0,
      ); // recognition and speech have not been mastered.
      expect(
        before.skills.singleWhere((s) => s.skill == Skill.production).met,
        2,
      );
      const time = 1000 + 4 * 31 * 24 * 60 * 60 * 1000;
      expect(
        await db.recordEvent(
          LearningEvent(
            id: 'lapse',
            profileId: profile,
            courseId: course,
            senseId: 'bank-finance',
            sessionId: 'lapse',
            skill: Skill.production,
            outcome: Outcome.incorrect,
            firstAttempt: true,
            timestamp: time,
            earnedXp: 0,
            response: 'incorrect',
          ),
        ),
        isTrue,
      );
      final after = await read();
      final production = after.skills.singleWhere(
        (s) => s.skill == Skill.production,
      );
      expect(
        after.statusFor('bank-finance')[Skill.production],
        ReviewedSkillStatus.learned,
      );
      expect(production.mastered, 0);
      expect(production.learned, 1);
      expect(production.recalled, 1);
    },
  );

  testWidgets(
    'Target skill labels are readable at 200 percent on a compact screen',
    (t) async {
      await mount(
        t,
        CourseVocabularyScreen(
          engine: engine,
          database: db,
          course: engine.courses['en-es']!,
        ),
        size: const Size(360, 640),
        scale: 2,
      );
      await eventually(t, find.text('Typing / recall: Mastered'));
      expect(t.takeException(), isNull);
    },
  );
}
