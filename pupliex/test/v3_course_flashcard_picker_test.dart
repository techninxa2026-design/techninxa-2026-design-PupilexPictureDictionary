import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_flashcards.dart';
import 'package:pupliex/v3/multilingual/course_flashcard_picker.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;

class _Voice implements LocaleVoice {
  @override
  Future<List<String>> locales() async => [];
  @override
  Future<bool> configure(String locale) async => false;
  @override
  Future<bool> speak(String text, {required bool slow}) async => false;
  @override
  Future<void> stop() async {}
}

void main() {
  late Directory dir;
  late V3Database db;
  late MultilingualEngine engine;
  setUp(() async {
    sqfliteFfiInit();
    dir = await Directory.systemTemp.createTemp('flashcard-picker');
    db = await V3Database.open(databaseFactoryFfi, '${dir.path}/test.sqlite');
    final catalog = Catalog.parse(approvedDirectFixture());
    engine = MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
    );
    await db.importCatalog(catalog);
    await db.createProfile('multilingual-local');
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });
  Widget app(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
  Future<void> waitFor(WidgetTester t, Finder widget) async {
    for (var i = 0; i < 60 && widget.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 40));
    }
    expect(widget, findsOneWidget);
  }

  testWidgets(
    'Flashcards picker respects due/saved scope and opens ungraded learning',
    (t) async {
      await t.runAsync(() async {
        await db.rateFlashcard(
          'multilingual-local',
          'en-bn',
          'bank-finance',
          know: true,
          timestamp: 1,
        );
        await db.saveSense(
          'multilingual-local',
          'en-bn',
          'bank-river',
          true,
          timestamp: 2,
        );
        await t.pumpWidget(
          app(
            CourseFlashcardPicker(
              engine: engine,
              database: db,
              profileId: 'multilingual-local',
              courseId: 'en-bn',
              speechService: CourseSpeech(_Voice()),
            ),
          ),
        );
      });
      final start = find.byKey(const ValueKey('reviewed-flashcard-start'));
      await waitFor(t, start);
      final due = find.byKey(const ValueKey('reviewed-flashcard-due'));
      final saved = find.byKey(const ValueKey('reviewed-flashcard-saved'));
      await t.tap(due);
      await t.pumpAndSettle();
      expect(start, findsOneWidget);
      await t.tap(saved);
      await t.pumpAndSettle();
      expect(start, findsNothing);
      await t.tap(due);
      await t.pumpAndSettle();
      expect(start, findsOneWidget);
      await t.runAsync(() => t.tap(start));
      await t.pump();
      final route = find.byType(CourseFlashcardsScreen);
      await waitFor(t, route);
      expect(
        t.widget<CourseFlashcardsScreen>(route).cards.single.senseId,
        'bank-river',
      );
      expect(find.text('তীর'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'Reviewed word card I know it schedules a reminder without graded events',
    (t) async {
      await t.runAsync(
        () => t.pumpWidget(
          app(
            CourseWordScreen(
              engine: engine,
              database: db,
              course: engine.courses['en-bn']!,
              word: engine.word('en-bn', 'bank-finance'),
              speechService: CourseSpeech(_Voice()),
            ),
          ),
        ),
      );
      final know = find.byKey(const ValueKey('reviewed-word-know'));
      await waitFor(t, know);
      await t.ensureVisible(know);
      await t.runAsync(() => t.tap(know));
      for (var i = 0; i < 80; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
        if ((await t.runAsync(
          () => db.flashcardReviews('multilingual-local', 'en-bn'),
        ))!.isNotEmpty) {
          break;
        }
      }
      final rows = (await t.runAsync(
        () => db.flashcardReviews('multilingual-local', 'en-bn'),
      ))!;
      expect(rows.single['box'], 1);
      expect(
        await t.runAsync(
          () => db.courseProgress('multilingual-local', 'en-bn'),
        ),
        isEmpty,
      );
      expect(await t.runAsync(() => db.db.query('events')), isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
