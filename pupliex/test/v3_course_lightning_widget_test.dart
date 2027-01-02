import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';
import 'package:pupliex/v3/multilingual/course_lightning_screen.dart';

import 'v3_course_visual_question_test.dart' show visualFixture;

void main() {
  testWidgets(
    'Lightning advances automatically, expires at 60s active time and retains prior answer',
    (t) async {
      late Directory dir;
      late Map<String, CoursePicture> pictures;
      late List<CourseVisualQuestion> questions;
      await t.runAsync(() async {
        dir = await Directory.systemTemp.createTemp('lightning-widget');
        final catalog = visualFixture();
        final images = [
          'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ0f/+ByKi/wEA',
          'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ/Y/+ByKi/wEA',
          'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAdQwIj+ByKi/wEA',
          'UklGRhwAAABXRUJQVlA4TBAAAAAvC8ABAAfQ//5H/wMR0f8A',
          'UklGRhwAAABXRUJQVlA4TBAAAAAvC8ABAAcQBSxg/wMR0f8A',
        ];
        var i = 0;
        pictures = {};
        for (final id in catalog.senses.keys) {
          final data = base64Decode(images[i++]);
          final f = File('${dir.path}/$id.webp');
          await f.writeAsBytes(data);
          pictures[id] = CoursePicture(
            f.path,
            sha256.convert(data).toString(),
            data.length,
          );
        }
        final engine = MultilingualEngine.fromCatalog(
          catalog,
          verifiedActivePacks: {'fixture-pack@1.0.0'},
          verifiedPictures: {'en-bn': pictures},
        );
        questions = CourseVisualPlanner(engine, 'en-bn').lightningQuestions(
          progress: const [],
          now: 1,
          seed: 1,
          maxQuestions: 2,
        );
      });
      addTearDown(() => dir.delete(recursive: true));
      var now = Duration.zero, calls = 0, finishes = 0;
      await t.runAsync(
        () => t.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CourseLightningScreen(
              questions: questions,
              pictures: pictures,
              clockNow: () => now,
              onFinished: (timedOut) async {
                expect(timedOut, isTrue);
                finishes++;
                return 0;
              },
              onAward: (ordinal, q, chosen, ready) async {
                expect(ordinal, 0);
                expect(ready, isTrue);
                expect(chosen, q.word.senseId);
                calls++;
                return (recorded: true, combo: 1, bonus: 0);
              },
            ),
          ),
        ),
      );
      Future<void> waitFor(Finder marker) async {
        for (var i = 0; i < 80 && marker.evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 40));
        }
        expect(marker, findsOneWidget);
      }

      await waitFor(find.byKey(const ValueKey('visual-cues-ready')));
      now = const Duration(seconds: 2);
      final answer = find.byKey(
        ValueKey('visual-answer:${questions.first.word.senseId}'),
      );
      await t.ensureVisible(answer);
      await t.tap(answer);
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      await waitFor(find.byKey(const ValueKey('lightning-question:1')));
      await waitFor(find.byKey(const ValueKey('visual-cues-ready')));
      expect(calls, 1);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Keep going?'), findsOneWidget);
      now = const Duration(seconds: 62);
      await t.pump(const Duration(milliseconds: 200));
      expect(find.byKey(const ValueKey('lightning-result')), findsNothing);
      await t.tap(find.text('Keep learning'));
      await t.pumpAndSettle();
      now = const Duration(seconds: 121);
      await t.pump(const Duration(milliseconds: 200));
      await waitFor(find.byKey(const ValueKey('lightning-result')));
      expect(find.text('Time is up!'), findsOneWidget);
      expect(finishes, 1);
      expect(calls, 1);
      await t.pumpWidget(const SizedBox.shrink());
      expect(t.takeException(), isNull);
    },
  );
}
