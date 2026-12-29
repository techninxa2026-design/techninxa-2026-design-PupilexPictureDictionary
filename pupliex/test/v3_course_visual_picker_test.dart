import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'package:pupliex/v3/multilingual/course_visual_picker.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';
import 'package:pupliex/v3/multilingual/course_visual_screen.dart';
import 'package:pupliex/v3/multilingual/course_memory_screen.dart';
import 'package:pupliex/v3/multilingual/course_lightning_screen.dart';

import 'v3_course_memory_test.dart' show memoryFixture;

import 'v3_course_visual_question_test.dart' show visualFixture, visualEngine;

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
  testWidgets(
    'Visual practice picker does not reveal picture-quiz answer and opens scoped mode',
    (t) async {
      sqfliteFfiInit();
      late Directory dir;
      late V3Database db;
      late MultilingualEngine engine;
      await t.runAsync(() async {
        dir = await Directory.systemTemp.createTemp('visual-picker');
        db = await V3Database.open(
          databaseFactoryFfi,
          '${dir.path}/test.sqlite',
        );
        final catalog = visualFixture();
        engine = visualEngine(catalog);
        await db.importCatalog(catalog);
        await db.createProfile('fixture-profile');
        await db.saveSense(
          'fixture-profile',
          'en-bn',
          'bank-finance',
          true,
          timestamp: 1,
        );
      });
      addTearDown(() async {
        await db.close();
        await dir.delete(recursive: true);
      });
      await t.runAsync(
        () => t.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CourseVisualPickerScreen(
              engine: engine,
              database: db,
              profileId: 'fixture-profile',
              courseId: 'en-bn',
              initialMode: ReviewedVisualMode.pictureToWord,
              speechService: CourseSpeech(_Voice()),
            ),
          ),
        ),
      );
      final start = find.byKey(const ValueKey('reviewed-visual-start'));
      for (var i = 0; i < 50 && start.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(start, findsOneWidget);
      expect(
        find.text('ব্যাংক'),
        findsNothing,
        reason: 'No answer disclosure before quiz opens',
      );
      await t.tap(find.byKey(const ValueKey('reviewed-visual-due')));
      await t.pumpAndSettle();
      expect(start, findsNothing);
      await t.tap(find.byKey(const ValueKey('reviewed-visual-due')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('reviewed-visual-saved')));
      await t.pumpAndSettle();
      expect(start, findsOneWidget);
      expect(find.text('ব্যাংক'), findsNothing);
      await t.runAsync(() => t.tap(start));
      await t.pump();
      for (
        var i = 0;
        i < 20 && find.byType(CourseVisualQuestionScreen).evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      final route = find.byType(CourseVisualQuestionScreen);
      expect(route, findsOneWidget);
      final question = (t.widget<CourseVisualQuestionScreen>(route)).question;
      expect(question.word.senseId, 'bank-finance');
      expect(question.mode, ReviewedVisualMode.pictureToWord);
      Navigator.of(t.element(route)).pop();
      await t.pump();
      final lightning = find.byKey(const ValueKey('reviewed-lightning-start'));
      for (
        var i = 0;
        i < 80 &&
            (lightning.evaluate().isEmpty ||
                t.widget<OutlinedButton>(lightning).onPressed == null ||
                route.evaluate().isNotEmpty);
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(lightning, findsOneWidget);
      expect(t.widget<OutlinedButton>(lightning).onPressed, isNotNull);
      await t.ensureVisible(lightning);
      await t.runAsync(() => t.tap(lightning));
      await t.pump();
      for (
        var i = 0;
        i < 20 && find.byType(CourseLightningScreen).evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      final round = find.byType(CourseLightningScreen);
      expect(round, findsOneWidget);
      expect(
        t.widget<CourseLightningScreen>(round).questions.single.word.senseId,
        'bank-finance',
      );

      await t.pumpWidget(const SizedBox.shrink());
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Memory option only opens when six distinct reviewed scopes are eligible',
    (t) async {
      sqfliteFfiInit();
      late Directory dir;
      late V3Database db;
      late MultilingualEngine engine;
      await t.runAsync(() async {
        dir = await Directory.systemTemp.createTemp('memory-picker');
        db = await V3Database.open(
          databaseFactoryFfi,
          '${dir.path}/test.sqlite',
        );
        final catalog = memoryFixture();
        engine = visualEngine(catalog);
        await db.importCatalog(catalog);
        await db.createProfile('fixture-profile');
      });
      addTearDown(() async {
        await db.close();
        await dir.delete(recursive: true);
      });
      await t.runAsync(
        () => t.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CourseVisualPickerScreen(
              engine: engine,
              database: db,
              profileId: 'fixture-profile',
              courseId: 'en-bn',
              initialMode: ReviewedVisualMode.pictureToWord,
              speechService: CourseSpeech(_Voice()),
            ),
          ),
        ),
      );
      final memory = find.byKey(const ValueKey('reviewed-memory-start'));
      for (var i = 0; i < 50 && memory.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(t.widget<OutlinedButton>(memory).onPressed, isNotNull);
      await t.tap(find.byKey(const ValueKey('reviewed-visual-due')));
      await t.pumpAndSettle();
      expect(t.widget<OutlinedButton>(memory).onPressed, isNull);
      await t.tap(find.byKey(const ValueKey('reviewed-visual-due')));
      await t.pumpAndSettle();
      await t.runAsync(() => t.tap(memory));
      await t.pump();
      for (
        var i = 0;
        i < 20 && find.byType(CourseMemoryScreen).evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(find.byType(CourseMemoryScreen), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      expect(t.takeException(), isNull);
    },
  );
}
