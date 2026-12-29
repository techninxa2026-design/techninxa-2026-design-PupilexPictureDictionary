import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_scene.dart';
import 'package:pupliex/v3/multilingual/course_scene_picker.dart';
import 'package:pupliex/v3/multilingual/course_scene_screen.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'package:pupliex/v3/pilot/pilot_catalog.dart';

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
  testWidgets(
    'Course-wide scene picker shows actual due and saved scopes and opens one exercise',
    (t) async {
      sqfliteFfiInit();
      late Directory dir;
      late V3Database db;
      late MultilingualEngine engine;
      await t.runAsync(() async {
        dir = await Directory.systemTemp.createTemp('scene-picker');
        db = await V3Database.open(databaseFactoryFfi, '${dir.path}/db.sqlite');
        final raw = approvedDirectFixture();
        for (final group in ['courses', 'lessons']) {
          for (final row in records(raw, group)) {
            row['capabilities'] = ['scene'];
          }
        }
        final catalog = Catalog.parse(raw);
        final bytes = base64Decode(
          'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ0f/+ByKi/wEA',
        );
        final file = File('${dir.path}/fixture.webp');
        await file.writeAsBytes(bytes);
        final scene = PilotScene.fromJson({
          'sceneId': 'fixture-page',
          'assetId': 'fixture-asset',
          'imageRevision': 1,
          'pageIndex': 1,
          'hotspots': [
            for (final (id, i, x) in [
              ('bank-finance', 0, .1),
              ('bank-river', 1, .5),
            ])
              {
                'senseId': id,
                'label': id,
                'order': i,
                'overlapRule': 'reject',
                'accessibleLabelKey': 'fixture-$id',
                'polygon': [
                  [x, .2],
                  [x + .2, .2],
                  [x + .2, .4],
                  [x, .4],
                ],
              },
          ],
        });
        engine = MultilingualEngine.fromCatalog(
          catalog,
          verifiedActivePacks: {'fixture-pack@1.0.0'},
          verifiedScenes: {
            'en-bn': [
              CourseSceneAsset(
                scene,
                file.path,
                sha256.convert(bytes).toString(),
                bytes.length,
                12,
                8,
              ),
            ],
          },
        );
        await db.importCatalog(catalog);
        await db.createProfile('fixture-profile');
        await engine.recordScene(
          db,
          profileId: 'fixture-profile',
          courseId: 'en-bn',
          senseId: 'bank-finance',
          eventId: 'fixture-event',
          sessionId: 'fixture-session',
          point: const Offset(.2, .3),
          timestamp: 1000,
        );
        await db.saveSense(
          'fixture-profile',
          'en-bn',
          'bank-river',
          true,
          timestamp: 1001,
        );
      });
      addTearDown(() async {
        await db.close();
        await dir.delete(recursive: true);
      });
      await t.runAsync(
        () => t.pumpWidget(
          MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: CourseScenePickerScreen(
              engine: engine,
              database: db,
              profileId: 'fixture-profile',
              courseId: 'en-bn',
              speechService: CourseSpeech(_Voice()),
            ),
          ),
        ),
      );
      final finance = find.byKey(const ValueKey('scene-prompt:bank-finance'));
      final river = find.byKey(const ValueKey('scene-prompt:bank-river'));
      for (var i = 0; i < 50 && finance.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(finance, findsOneWidget);
      expect(river, findsOneWidget);
      expect(t.getTopLeft(finance).dy, lessThan(t.getTopLeft(river).dy));
      final due = find.byKey(const ValueKey('course-scene-due')),
          saved = find.byKey(const ValueKey('course-scene-saved'));
      await t.tap(due);
      await t.pumpAndSettle();
      expect(finance, findsOneWidget);
      expect(river, findsNothing);
      await t.tap(saved);
      await t.pumpAndSettle();
      expect(finance, findsNothing);
      expect(river, findsNothing);
      await t.tap(due);
      await t.pumpAndSettle();
      expect(river, findsOneWidget);
      await t.runAsync(() => t.tap(river));
      await t.pump();
      for (
        var i = 0;
        i < 20 && find.byType(CourseScenePracticeScreen).evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(t.takeException(), isNull);
      expect(find.byType(CourseScenePracticeScreen), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      expect(t.takeException(), isNull);
    },
  );
}
