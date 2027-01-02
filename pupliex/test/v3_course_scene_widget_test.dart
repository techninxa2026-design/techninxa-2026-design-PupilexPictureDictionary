import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_scene.dart';
import 'package:pupliex/v3/multilingual/course_scene_screen.dart';

import 'v3_course_scene_geometry_test.dart' show scene;

void main() {
  final image = base64Decode(
    'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ0f/+ByKi/wEA',
  );
  late Directory dir;
  late File file;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('scene-widget-test');
    file = File('${dir.path}/fixture.webp');
    await file.writeAsBytes(image);
  });
  tearDown(() async {
    await dir.delete(recursive: true);
  });
  CourseScenePrompt prompt({int width = 12}) => CourseScenePrompt(
    CourseSceneAsset(
      scene(),
      file.path,
      sha256.convert(image).toString(),
      image.length,
      width,
      8,
    ),
    Lexeme.fromJson({
      'lexemeId': 'fixture-bn',
      'senseId': 'first',
      'locale': 'bn',
      'headword': 'বই',
      'partOfSpeech': 'noun',
      'rightsId': 'fixture',
      'reviewStatus': 'approved',
      'acceptedVariants': <String>[],
      'examples': <String>[],
    }),
  );
  Widget app(CourseScenePrompt prompt, Future<bool> Function(Offset) record) =>
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CourseScenePracticeScreen(prompt: prompt, onRecord: record),
      );
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 50; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 40));
      if (find
              .byKey(const ValueKey('course-scene-hit-region'))
              .evaluate()
              .isNotEmpty ||
          find
              .byKey(const ValueKey('course-scene-unavailable'))
              .evaluate()
              .isNotEmpty) {
        break;
      }
    }
  }

  testWidgets(
    'Scene decodes exact bytes, uses target prompt and records exactly one answer',
    (t) async {
      var calls = 0;
      Offset? point;
      await t.runAsync(
        () => t.pumpWidget(
          app(prompt(), (p) async {
            calls++;
            point = p;
            return true;
          }),
        ),
      );
      await settle(t);
      expect(find.text('বই'), findsOneWidget);
      final hit = find.byKey(const ValueKey('course-scene-hit-region'));
      expect(hit, findsOneWidget);
      final rect = t.getRect(hit);
      await t.tapAt(
        Offset(rect.left + rect.width * .2, rect.top + rect.height * .3),
      );
      await t.pumpAndSettle();
      expect(calls, 1);
      expect(point!.dx, closeTo(.2, .01));
      expect(point!.dy, closeTo(.3, .01));
      await t.tapAt(
        Offset(rect.left + rect.width * .6, rect.top + rect.height * .3),
      );
      await t.pumpAndSettle();
      expect(calls, 1);
      expect(find.text('Correct!'), findsOneWidget);
    },
  );
  testWidgets(
    'Mismatched image dimensions fail closed and leave scoring unavailable',
    (t) async {
      var calls = 0;
      await t.runAsync(
        () => t.pumpWidget(
          app(prompt(width: 24), (_) async {
            calls++;
            return true;
          }),
        ),
      );
      await settle(t);
      expect(
        find.byKey(const ValueKey('course-scene-hit-region')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('course-scene-unavailable')),
        findsOneWidget,
      );
      expect(calls, 0);
      expect(find.byKey(const ValueKey('course-scene-skip')), findsOneWidget);
    },
  );
}
