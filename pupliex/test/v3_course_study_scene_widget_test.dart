import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_scene.dart';
import 'package:pupliex/v3/multilingual/course_study_scene_screen.dart';
import 'package:pupliex/v3/pilot/pilot_catalog.dart';

import 'v3_phase_d_test.dart' show approvedFixture;

void main() {
  late Directory dir;
  late MultilingualEngine engine;
  late File file;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('study-page-widget');
    final catalog = Catalog.parse(approvedFixture());
    final bytes = base64Decode(
      'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ0f/+ByKi/wEA',
    );
    file = File('${dir.path}/scene.webp');
    await file.writeAsBytes(bytes);
    final scenes = [
      for (final reference in [false, true])
        PilotScene.fromJson({
          'sceneId': reference ? 'fixture-ref' : 'fixture-scene',
          'assetId': 'fixture-asset',
          'imageRevision': 1,
          'pageIndex': reference ? 2 : 1,
          'referenceOnly': reference,
          'hotspots': reference
              ? <Json>[]
              : [
                  for (final (id, i, x) in [
                    ('bank-finance', 1, .1),
                    ('bank-river', 2, .5),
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
        }),
    ];
    engine = MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
      verifiedStudyScenes: {
        'en-bn': [
          for (final scene in scenes)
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
  });
  tearDown(() async {
    await dir.delete(recursive: true);
  });
  Widget app(Future<void> Function(BuildContext, CourseWord) open) =>
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CourseStudySceneScreen(
          engine: engine,
          courseId: 'en-bn',
          initialPage: 0,
          onOpenWord: open,
        ),
      );
  Future<void> waitFor(WidgetTester t, Finder marker) async {
    for (var i = 0; i < 60 && marker.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 40));
    }
    expect(marker, findsOneWidget);
  }

  testWidgets(
    'Reviewed non-graded page supports exact tapped word, accessible list and reference navigation',
    (t) async {
      String? opened;
      await t.runAsync(
        () => t.pumpWidget(
          app((_, word) async {
            opened = word.senseId;
          }),
        ),
      );
      final image = find.byKey(const ValueKey('study-scene-image'));
      await waitFor(t, image);
      final rect = t.getRect(image);
      await t.tapAt(
        Offset(rect.left + rect.width * .6, rect.top + rect.height * .3),
      );
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('selected-study:bank-river')),
        findsOneWidget,
      );
      final open = find.byKey(const ValueKey('open-study-word-card'));
      await t.ensureVisible(open);
      await t.tap(open);
      await t.pump();
      expect(opened, 'bank-river');
      final row = find.byKey(const ValueKey('study-region:bank-finance'));
      await t.ensureVisible(row);
      await t.tap(row);
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('selected-study:bank-finance')),
        findsOneWidget,
      );
      await t.ensureVisible(find.byKey(const ValueKey('study-next-page')));
      await t.tap(find.byKey(const ValueKey('study-next-page')));
      await t.pump();
      await waitFor(t, find.byKey(const ValueKey('study-reference-only')));
      expect(
        find.byKey(const ValueKey('study-region:bank-finance')),
        findsNothing,
      );
      expect(engine.sceneFor('en-bn', 'bank-finance'), isNull);
    },
  );
  testWidgets(
    'Each reviewed dictionary page retains its own selection and zoom',
    (t) async {
      await t.runAsync(() => t.pumpWidget(app((_, __) async {})));
      final image = find.byKey(const ValueKey('study-scene-image'));
      await waitFor(t, image);
      final row = find.byKey(const ValueKey('study-region:bank-finance'));
      await t.ensureVisible(row);
      await t.tap(row);
      await t.pumpAndSettle();
      Matrix4 zoom() => t
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!
          .value;
      final selectedZoom = Matrix4.copy(zoom());
      expect(selectedZoom.getMaxScaleOnAxis(), greaterThan(1));
      expect(
        find.byKey(const ValueKey('selected-study:bank-finance')),
        findsOneWidget,
      );
      await t.tap(find.byKey(const ValueKey('study-next-page')));
      await t.pump();
      await waitFor(t, find.byKey(const ValueKey('study-reference-only')));
      await waitFor(t, image);
      expect(zoom().getMaxScaleOnAxis(), 1);
      t
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!
          .value = Matrix4.identity()
        ..setEntry(0, 0, 1.5)
        ..setEntry(1, 1, 1.5);
      await t.pump();
      await t.tap(find.byKey(const ValueKey('study-previous-page')));
      await t.pump();
      await waitFor(t, image);
      expect(
        find.byKey(const ValueKey('selected-study:bank-finance')),
        findsOneWidget,
      );
      expect(zoom().storage, orderedEquals(selectedZoom.storage));
      await t.tap(find.byKey(const ValueKey('study-next-page')));
      await t.pump();
      await waitFor(t, image);
      expect(zoom().getMaxScaleOnAxis(), 1.5);
      expect(find.byKey(const ValueKey('open-study-word-card')), findsNothing);
    },
  );

  for (final reduced in [false, true]) {
    testWidgets(
      'Reviewed markers pulse only when motion is allowed: $reduced',
      (t) async {
        await t.runAsync(
          () => t.pumpWidget(
            MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: reduced),
                child: child!,
              ),
              home: CourseStudySceneScreen(
                engine: engine,
                courseId: 'en-bn',
                initialPage: 0,
                onOpenWord: (_, __) async {},
              ),
            ),
          ),
        );
        await waitFor(t, find.byKey(const ValueKey('study-scene-image')));
        expect(
          find.byKey(const ValueKey('study-marker:bank-finance')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('study-marker:bank-river')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('study-marker-pulse:bank-finance')),
          reduced ? findsNothing : findsOneWidget,
        );
        await t.pumpAndSettle();
      },
    );
  }

  testWidgets(
    'Bad scene bytes remove tap map but retain approved vocabulary fallback',
    (t) async {
      await t.runAsync(() => file.writeAsBytes([0]));
      String? opened;
      await t.runAsync(
        () => t.pumpWidget(
          app((_, word) async {
            opened = word.senseId;
          }),
        ),
      );
      await waitFor(t, find.byKey(const ValueKey('study-scene-unavailable')));
      expect(find.byKey(const ValueKey('study-scene-image')), findsNothing);
      final row = find.byKey(const ValueKey('study-region:bank-finance'));
      await t.ensureVisible(row);
      await t.tap(row);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('open-study-word-card')));
      await t.pump();
      expect(opened, 'bank-finance');
    },
  );

  testWidgets(
    'Dictionary page list keeps both illustrated and reference pages and opens browse route',
    (t) async {
      await t.runAsync(
        () => t.pumpWidget(
          MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: CourseStudySceneList(
              engine: engine,
              courseId: 'en-bn',
              onOpenWord: (_, __) async {},
            ),
          ),
        ),
      );
      final page = find.byKey(
        const ValueKey('reviewed-dictionary-page:fixture-scene'),
      );
      final reference = find.byKey(
        const ValueKey('reviewed-dictionary-page:fixture-ref'),
      );
      expect(page, findsOneWidget);
      expect(reference, findsOneWidget);
      await t.enterText(
        find.byKey(const ValueKey('reviewed-dictionary-search')),
        'ব্যাংক',
      );
      await t.pump();
      expect(page, findsOneWidget);
      expect(reference, findsNothing);
      await t.enterText(
        find.byKey(const ValueKey('reviewed-dictionary-search')),
        '',
      );
      await t.pump();
      t.testTextInput.hide();
      await t.pump();
      expect(reference, findsOneWidget);

      await t.runAsync(() => t.tap(page));
      await t.pump();
      for (
        var i = 0;
        i < 50 && find.byType(CourseStudySceneScreen).evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(find.byType(CourseStudySceneScreen), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
