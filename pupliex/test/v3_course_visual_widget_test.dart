import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';
import 'package:pupliex/v3/multilingual/course_visual_screen.dart';

import 'v3_course_visual_question_test.dart' show visualFixture;

void main() {
  late Directory dir;
  late MultilingualEngine engine;
  late CourseVisualPlanner planner;
  late Map<String, CoursePicture> pictures;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('visual-widget');
    final images = [
      'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ0f/+ByKi/wEA',
      'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ/Y/+ByKi/wEA',
      'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAdQwIj+ByKi/wEA',
      'UklGRhwAAABXRUJQVlA4TBAAAAAvC8ABAAfQ//5H/wMR0f8A',
      'UklGRhwAAABXRUJQVlA4TBAAAAAvC8ABAAcQBSxg/wMR0f8A',
    ];
    final catalog = visualFixture();
    var i = 0;
    pictures = {};
    for (final id in catalog.senses.keys) {
      final bytes = base64Decode(images[i++]);
      final file = File('${dir.path}/$id.webp');
      await file.writeAsBytes(bytes);
      pictures[id] = CoursePicture(
        file.path,
        sha256.convert(bytes).toString(),
        bytes.length,
      );
    }
    engine = MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
      verifiedPictures: {'en-bn': pictures},
    );
    planner = CourseVisualPlanner(engine, 'en-bn');
  });
  tearDown(() async {
    await dir.delete(recursive: true);
  });
  Widget app(
    CourseVisualQuestion q,
    Future<bool> Function(String, bool) record,
  ) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: CourseVisualQuestionScreen(
      question: q,
      pictures: pictures,
      onRecord: record,
    ),
  );
  Future<void> settle(WidgetTester t, Finder marker) async {
    for (var i = 0; i < 60 && marker.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 40));
    }
  }

  for (final mode in ReviewedVisualMode.values) {
    testWidgets(
      'Visual $mode unlocks only after exact cues decode, then records once',
      (t) async {
        final q = planner.question('bank-finance', mode, Random(1))!;
        var calls = 0;
        await t.runAsync(
          () => t.pumpWidget(
            app(q, (choice, ready) async {
              expect(ready, isTrue);
              expect(choice, q.word.senseId);
              calls++;
              return true;
            }),
          ),
        );
        await settle(t, find.byKey(const ValueKey('visual-cues-ready')));
        expect(find.byKey(const ValueKey('visual-cues-ready')), findsOneWidget);
        final right = find.byKey(ValueKey('visual-answer:${q.word.senseId}'));
        await t.ensureVisible(right);
        await t.tap(right);
        await t.pumpAndSettle();
        expect(calls, 1);
        await t.tap(right, warnIfMissed: false);
        await t.pumpAndSettle();
        expect(calls, 1);
        expect(find.text('Correct!'), findsOneWidget);
      },
    );
  }
  testWidgets(
    'Invalid option raster prevents grade and offers penalty-free skip',
    (t) async {
      final q = planner.question(
        'bank-finance',
        ReviewedVisualMode.wordToPicture,
        Random(1),
      )!;
      await t.runAsync(
        () => File(pictures[q.options.first.senseId]!.path).writeAsBytes([0]),
      );
      var calls = 0;
      await t.runAsync(
        () => t.pumpWidget(
          app(q, (_, __) async {
            calls++;
            return true;
          }),
        ),
      );
      await settle(t, find.byKey(const ValueKey('visual-cue-unavailable')));
      expect(find.byKey(const ValueKey('visual-cues-ready')), findsNothing);
      expect(
        find.byKey(const ValueKey('visual-cue-unavailable')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('visual-skip')), findsOneWidget);
      final right = find.byKey(ValueKey('visual-answer:${q.word.senseId}'));
      await t.ensureVisible(right);
      await t.tap(right);
      await t.pump();
      expect(calls, 0);
    },
  );
}
