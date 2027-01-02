import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/guided/guided_learning.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_progress.dart';
import 'package:pupliex/v3/multilingual/course_progress_screen.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;

void main() {
  sqfliteFfiInit();
  final catalog = Catalog.parse(approvedDirectFixture());
  final engine = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );
  const profile = 'multilingual-local', course = 'en-bn';
  late V3Database db;
  setUp(() async {
    db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    await db.recordEvent(
      LearningEvent(
        id: 'wrong',
        profileId: profile,
        courseId: course,
        senseId: 'bank-finance',
        sessionId: 'wrong',
        skill: Skill.production,
        outcome: Outcome.incorrect,
        firstAttempt: true,
        timestamp: 1000,
        earnedXp: 0,
      ),
    );
    await db.recordEvent(
      LearningEvent(
        id: 'right',
        profileId: profile,
        courseId: course,
        senseId: 'bank-river',
        sessionId: 'right',
        skill: Skill.production,
        outcome: Outcome.correct,
        firstAttempt: true,
        timestamp: 1000,
        earnedXp: 10,
      ),
    );
    await db.saveSense(profile, course, 'bank-river', true, timestamp: 1);
  });
  tearDown(() => db.close());

  test(
    'Weak and due sense counts use the actual eligible skill ledger',
    () async {
      final summary = CourseProgressSummary.calculate(
        engine,
        course,
        progress: await db.courseProgress(profile, course),
        exposures: const {},
        saved: {'bank-river'},
        now: 1000000,
      );
      expect(summary.actionableDue, 1);
      expect(summary.dueSenseIds, {'bank-finance'});
      expect(summary.weakSenseIds, {'bank-finance'});
      final guided = GuidedLearning(
        database: db,
        engine: engine,
        profileId: profile,
        courseId: course,
        clock: () => 1000000,
        focus: const GuidedFocus(
          GuidedFocusMode.mixed,
          senseId: 'bank-finance',
          dueOnly: true,
        ),
      );
      final round = (await guided.start())!;
      expect(round.tasks.single.senseId, 'bank-finance');
      expect(round.tasks.single.kind, GuidedKind.production);
    },
  );

  testWidgets(
    'Weak words and saved words remain distinct in reviewed catalog',
    (t) async {
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CourseVocabularyScreen(
            engine: engine,
            database: db,
            course: engine.courses[course]!,
            initialFilter: ReviewedWordFilter.weak,
          ),
        ),
      );
      final weak = find.text(
        engine.word(course, 'bank-finance').target.headword,
      );
      final saved = find.text(
        engine.word(course, 'bank-river').target.headword,
      );
      Future<void> waitFor(Finder finder) async {
        for (var i = 0; i < 80; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 40));
          if (finder.evaluate().isNotEmpty) return;
        }
        fail('Expected $finder');
      }

      await waitFor(weak);
      expect(saved, findsNothing);
      await t.tap(find.byKey(const ValueKey('reviewed-words-saved')));
      await t.pump();
      await waitFor(saved);
      expect(weak, findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Reviewed progress opens the requested actual weak or saved list',
    (t) async {
      ReviewedWordFilter? opened;
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CourseProgressScreen(
            database: db,
            engine: engine,
            profileId: profile,
            courseId: course,
            onOpenWords: (_, filter) async {
              opened = filter;
            },
          ),
        ),
      );
      final weak = find.byKey(const ValueKey('progress-open-weak'));
      for (var i = 0; i < 80 && weak.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      await t.scrollUntilVisible(
        weak,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(weak);
      await t.pumpAndSettle();
      await t.tap(weak);
      await t.pump();
      expect(opened, ReviewedWordFilter.weak);
      for (var i = 0; i < 80 && weak.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
