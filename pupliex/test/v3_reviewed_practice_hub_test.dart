import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';
import 'package:pupliex/v3/multilingual/course_visual_picker.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/v3/multilingual/course_practice_hub.dart';

import 'v3_course_visual_question_test.dart' show visualFixture, visualEngine;
import 'v3_course_memory_test.dart' show memoryFixture;

void main() {
  test('Reviewed practice counts reflect actual available safe modes', () {
    final counts = reviewedPracticeCounts(
      visualEngine(visualFixture()),
      'en-bn',
    );
    expect(counts[ReviewedPracticeMode.guided], 5);
    expect(counts[ReviewedPracticeMode.flashcards], 5);
    expect(counts[ReviewedPracticeMode.pictureQuiz], 5);
    expect(counts[ReviewedPracticeMode.findPicture], 5);
    expect(counts[ReviewedPracticeMode.scene], 0);
    expect(counts[ReviewedPracticeMode.memory], 0);
    expect(counts[ReviewedPracticeMode.lightning], 5);
    final six = reviewedPracticeCounts(visualEngine(memoryFixture()), 'en-bn');
    expect(six[ReviewedPracticeMode.memory], 6);
  });
  testWidgets(
    'Reviewed hub opens available modes and shows unavailable ones at large text',
    (t) async {
      final engine = visualEngine(visualFixture());
      final opened = <ReviewedPracticeMode>[];
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          theme: pupilexTheme(Brightness.dark),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (ctx, child) => MediaQuery(
            data: MediaQuery.of(ctx)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: CoursePracticeHubScreen(
            engine: engine,
            courseId: 'en-bn',
            onOpenMode: (_, mode) async {
              opened.add(mode);
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      final picture = find.byKey(const ValueKey('reviewed-mode:pictureQuiz'));
      await t.scrollUntilVisible(
        picture,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(picture);
      await t.pumpAndSettle();
      await t.tap(picture);
      await t.pumpAndSettle();
      expect(opened, [ReviewedPracticeMode.pictureQuiz]);
      final memory = find.byKey(const ValueKey('reviewed-mode:memory'));
      await t.scrollUntilVisible(
        memory,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(t.widget<ListTile>(memory).onTap, isNull);
      final lightning = find.byKey(const ValueKey('reviewed-mode:lightning'));
      await t.scrollUntilVisible(
        lightning,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(t.widget<ListTile>(lightning).onTap, isNotNull);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Reviewed Words opens practice hub and a dedicated picture mode',
    (t) async {
      sqfliteFfiInit();
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      addTearDown(store.dispose);
      late V3Database db;
      final fixture = visualFixture();
      final engine = visualEngine(fixture);
      await t.runAsync(() async {
        db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
        await db.importCatalog(fixture);
        await db.createProfile('multilingual-local');
      });
      addTearDown(db.close);
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: store,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CourseVocabularyScreen(
              engine: engine,
              database: db,
              course: engine.courses['en-bn']!,
            ),
          ),
        ),
      );
      Future<void> eventually(Finder finder) async {
        for (var i = 0; i < 80; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 40));
          if (finder.evaluate().isNotEmpty) return;
        }
        fail('Expected $finder');
      }

      final entry = find.byKey(const ValueKey('open-reviewed-practice-hub'));
      await eventually(entry);
      await t.tap(entry);
      await t.pumpAndSettle();
      final picture = find.byKey(const ValueKey('reviewed-mode:pictureQuiz'));
      await t.scrollUntilVisible(
        picture,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(picture);
      await t.pumpAndSettle();
      await t.tap(picture);
      await t.pump();
      final start = find.byKey(const ValueKey('reviewed-visual-start'));
      await eventually(start);
      final picker = t.widget<CourseVisualPickerScreen>(
        find.byType(CourseVisualPickerScreen),
      );
      expect(picker.activity, ReviewedVisualActivity.questions);
      expect(picker.initialMode, ReviewedVisualMode.pictureToWord);
      expect(find.byKey(const ValueKey('reviewed-visual-mode')), findsNothing);
      expect(find.byKey(const ValueKey('reviewed-memory-start')), findsNothing);
      expect(
        find.byKey(const ValueKey('reviewed-lightning-start')),
        findsNothing,
      );
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 5));
      expect(t.takeException(), isNull);
    },
  );
}
