import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/pilot/pilot_catalog.dart';
import 'package:pupliex/v3/pilot/pilot_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory('content/v3_pilot/compiled');
  final present = File('${dir.path}/manifest.json').existsSync();
  // Standard legacy fixture-only CI may run before candidate compilation;
  // dedicated Phase B CI requires the complete compiled input.
  group(
    'actual compiled pilot',
    skip: present ? false : 'Run scripts/compile_v3_pilot.py first',
    () {
      test('100 distinct candidate concepts, five scenes, 40 spots, all 310 variants decode and hash', () async {
        final c = await PilotCatalog.open(dir, allowReviewCandidates: true);
        expect(c.reviewOnly, isTrue);
        expect(c.assets.length, 105);
        expect(c.scenes.length, 5);
        expect(
          c.scenes.values.fold<int>(0, (n, s) => n + s.regions.length),
          40,
        );
        expect(
          c.assets.values.fold<int>(0, (n, a) => n + a.variants.length),
          310,
        );
        expect(
          c.assets.values.where((a) => c.eligible(a, 'recognition')),
          isEmpty,
        );
        expect(c.assets.values.map((a) => a.masterHash).toSet().length, 105);
        await c.verifyAll();
        await expectLater(
          PilotCatalog.open(dir),
          throwsA(isA<DataViolation>()),
        );
      }, timeout: const Timeout(Duration(minutes: 2)));

      test('scene registration exact center, boundary and outside point for every candidate', () async {
        final c = await PilotCatalog.open(dir, allowReviewCandidates: true);
        for (final scene in c.scenes.values) {
          for (final region in scene.regions) {
            expect(scene.hit(region.bounds.center)?.senseId, region.senseId);
            expect(scene.hit(region.polygon.first)?.senseId, region.senseId);
          }
          expect(scene.hit(const Offset(.001, .001)), isNull);
        }
      });

      test('corrupt bytes, unsafe paths, forged approval and stale scene fail closed', () async {
        final temp = await Directory.systemTemp.createTemp('pilot-integrity-');
        addTearDown(() => temp.delete(recursive: true));
        final raw = await File('${dir.path}/manifest.json').readAsString();
        final manifest = File('${temp.path}/manifest.json');
        await manifest.writeAsString(raw);
        final c = await PilotCatalog.open(temp, allowReviewCandidates: true);
        final v = c.assets.values.first.variants[ImageRole.low]!;
        final image = File('${temp.path}/${v.path}');
        await image.parent.create(recursive: true);
        final bytes = await File('${dir.path}/${v.path}').readAsBytes();
        bytes[bytes.length ~/ 2] ^= 1;
        await image.writeAsBytes(bytes);
        await expectLater(c.read(v), throwsA(isA<DataViolation>()));
        Json root = jsonMap(jsonDecode(raw));
        root['status'] = 'approved';
        await manifest.writeAsString(jsonEncode(root));
        await expectLater(
          PilotCatalog.open(temp, allowReviewCandidates: true),
          throwsA(isA<DataViolation>()),
        );
        root = jsonMap(jsonDecode(raw));
        root['scenes'][0]['imageRevision'] = 999;
        await manifest.writeAsString(jsonEncode(root));
        await expectLater(
          PilotCatalog.open(temp, allowReviewCandidates: true),
          throwsA(isA<DataViolation>()),
        );
        root = jsonMap(jsonDecode(raw));
        root['media'][1]['masterSha256'] = root['media'][0]['masterSha256'];
        await manifest.writeAsString(jsonEncode(root));
        await expectLater(
          PilotCatalog.open(temp, allowReviewCandidates: true),
          throwsA(isA<DataViolation>()),
        );
        root = jsonMap(jsonDecode(raw));
        root['media'][0]['variants'][0]['path'] = '../escape.webp';
        await manifest.writeAsString(jsonEncode(root));
        await expectLater(
          PilotCatalog.open(temp, allowReviewCandidates: true),
          throwsA(isA<DataViolation>()),
        );
      });

      testWidgets(
        'decoded image signals readiness, corruption signals unavailable once; clue semantics hide answer',
        (t) async {
          final good = (await t.runAsync(
            () => PilotCatalog.open(dir, allowReviewCandidates: true),
          ))!;
          final temp = (await t.runAsync(() async {
            final d = await Directory.systemTemp.createTemp('v3-cue-test-');
            await File('${dir.path}/manifest.json')
                .copy('${d.path}/manifest.json');
            return d;
          }))!;
          final missing = (await t.runAsync(
            () => PilotCatalog.open(temp, allowReviewCandidates: true),
          ))!;
          final states = <PilotImageState>[];
          final handle = t.ensureSemantics();
          try {
            Future<void> render(PilotCatalog c) => t.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: Center(
                    child: SizedBox(
                      width: 200,
                      child: PilotImage(
                        catalog: c,
                        asset: c.assets['pilot-cup']!,
                        role: ImageRole.thumb,
                        answerFree: true,
                        onStateChanged: states.add,
                      ),
                    ),
                  ),
                ),
              ),
            );
            Future<void> until(PilotImageState expected) async {
              for (var i = 0; i < 80 && !states.contains(expected); i++) {
                await t.runAsync(
                  () => Future<void>.delayed(const Duration(milliseconds: 25)),
                );
                await t.pump(const Duration(milliseconds: 25));
              }
              expect(states, contains(expected));
            }

            await render(good);
            expect(states, contains(PilotImageState.loading));
            await until(PilotImageState.ready);
            expect(
              states.where((s) => s == PilotImageState.ready),
              hasLength(1),
            );
            expect(find.bySemanticsLabel('Picture clue'), findsOneWidget);
            expect(
              find.bySemanticsLabel(good.assets['pilot-cup']!.description),
              findsNothing,
            );
            states.clear();
            await render(missing);
            await until(PilotImageState.unavailable);
            await t.pump(const Duration(milliseconds: 100));
            expect(
              states.where((s) => s == PilotImageState.unavailable),
              hasLength(1),
            );
            expect(states, isNot(contains(PilotImageState.ready)));
            expect(
              find.text('Picture unavailable — skip without penalty'),
              findsOneWidget,
            );
            await t.pumpWidget(const SizedBox());
            await t.pump();
            expect(t.takeException(), isNull);
          } finally {
            handle.dispose();
            await t.runAsync(() => temp.delete(recursive: true));
          }
        },
      );

      testWidgets(
        'scene explorer handles shortened scope, empty pages and restricted regions',
        (t) async {
          final catalog = (await t.runAsync(
            () => PilotCatalog.open(dir, allowReviewCandidates: true),
          ))!;
          final pages = catalog.scenes.values.take(2).toList();
          Future<void> render(
            List<PilotScene> visible, {
            int? limit,
            bool lowMemory = false,
          }) => t.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: PilotSceneExplorer(
                    catalog: catalog,
                    pages: visible,
                    selectedPage: 1,
                    regionLimit: limit,
                    lowMemory: lowMemory,
                  ),
                ),
              ),
            ),
          );
          await render(pages);
          final region = pages[1].regions[1];
          final item = find.byKey(ValueKey('pilot-object:${region.senseId}'));
          await t.ensureVisible(item);
          await t.pump();
          await t.tap(item);
          await t.pump();
          expect(find.text('Selected: ${region.label}'), findsOneWidget);

          await render(pages, limit: 1, lowMemory: true);
          await t.pump();
          expect(find.text('Selected: ${region.label}'), findsNothing);
          expect(item, findsNothing);

          await render([pages.first]);
          await t.pump();
          expect(
            find.byKey(ValueKey('pilot-scene:${pages.first.id}')),
            findsOneWidget,
          );
          await render([]);
          await t.pump();
          expect(find.text('Reviewed scene unavailable.'), findsOneWidget);
          await render(pages);
          await t.pump();
          expect(
            find.byKey(ValueKey('pilot-scene:${pages[1].id}')),
            findsOneWidget,
          );
          expect(t.takeException(), isNull);
          await t.pumpWidget(const SizedBox());
          await t.pump();
        },
      );

      testWidgets(
        'scene tap and accessible list select same item; selection restores across pages at 200% text',
        (t) async {
          final c = await t.runAsync(
            () => PilotCatalog.open(dir, allowReviewCandidates: true),
          );
          final catalog = c!;
          t.view.physicalSize = const Size(412, 915);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          final handle = t.ensureSemantics();
          try {
            final pages = catalog.scenes.values.take(2).toList();
            await t.pumpWidget(
              MaterialApp(
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(2)),
                  child: child!,
                ),
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: PilotSceneExplorer(
                      catalog: catalog,
                      pages: pages,
                      lowMemory: true,
                      focusOnSelect: true,
                    ),
                  ),
                ),
              ),
            );
            final scene = pages.first, r = scene.regions.first;
            final sceneFinder = find.byKey(ValueKey('pilot-scene:${scene.id}'));
            await t.ensureVisible(sceneFinder);
            await t.pump();
            final box = t.getRect(sceneFinder);
            await t.tapAt(
              box.topLeft +
                  Offset(
                    box.width * r.bounds.center.dx,
                    box.height * r.bounds.center.dy,
                  ),
            );
            await t.pump();
            expect(find.text('Selected: ${r.label}'), findsOneWidget);
            Matrix4 zoom() => t
                .widget<InteractiveViewer>(find.byType(InteractiveViewer))
                .transformationController!
                .value;
            expect(zoom().getMaxScaleOnAxis(), greaterThan(1));
            final second = scene.regions[1];
            final list = find.byKey(ValueKey('pilot-object:${second.senseId}'));
            await t.ensureVisible(list);
            await t.pump();
            expect(t.getSize(list).height, greaterThanOrEqualTo(48));
            await t.tap(list);
            await t.pump();
            expect(find.text('Selected: ${second.label}'), findsOneWidget);
            final focused = zoom().clone();
            final tab = find.widgetWithText(
              OutlinedButton,
              catalog.assets[pages[1].assetId]!.label,
            );
            await t.ensureVisible(tab);
            await t.pump();
            await t.tap(tab);
            await t.pump();
            expect(
              find.text('Select an object on the scene or in the list.'),
              findsOneWidget,
            );
            final back = find.widgetWithText(
              OutlinedButton,
              catalog.assets[scene.assetId]!.label,
            );
            await t.ensureVisible(back);
            await t.pump();
            await t.tap(back);
            await t.pump();
            expect(find.text('Selected: ${second.label}'), findsOneWidget);
            expect(zoom().storage, orderedEquals(focused.storage));
            expect(t.takeException(), isNull);
            await t.pumpWidget(const SizedBox());
            await t.pump();
          } finally {
            handle.dispose();
          }
        },
      );
    },
  );
  test('shared hotspot boundary and nonfinite points cannot grade', () {
    Json region(String id, int order, double left, double right) => {
      'senseId': id,
      'label': id,
      'accessibleLabelKey': id,
      'order': order,
      'overlapRule': 'reject',
      'polygon': [
        [left, 0],
        [right, 0],
        [right, 1],
        [left, 1],
      ],
    };
    final scene = PilotScene.fromJson({
      'sceneId': 'fixture-scene',
      'assetId': 'fixture-image',
      'imageRevision': 1,
      'pageIndex': 0,
      'hotspots': [region('left', 0, 0, .5), region('right', 1, .5, 1)],
    });
    expect(scene.hit(const Offset(.25, .5))?.senseId, 'left');
    expect(scene.hit(const Offset(.75, .5))?.senseId, 'right');
    expect(scene.hit(const Offset(.5, .5)), isNull);
    expect(scene.hit(const Offset(double.nan, .5)), isNull);
    expect(scene.hit(const Offset(-.1, .5)), isNull);
  });

  test('nonrectangular polygon and self-intersection validation', () {
    Json region(List<List<num>> polygon) => {
      'senseId': 'x',
      'label': 'X',
      'accessibleLabelKey': 'x',
      'order': 0,
      'overlapRule': 'reject',
      'polygon': polygon,
    };
    final triangle = SceneRegion.fromJson(
      region([
        [0, 0],
        [.8, 0],
        [0, .8],
      ]),
    );
    expect(triangle.contains(const Offset(.1, .1)), isTrue);
    expect(triangle.contains(const Offset(.7, .7)), isFalse);
    expect(
      () => SceneRegion.fromJson(
        region([
          [0, 0],
          [1, 1],
          [0, 1],
          [1, 0],
        ]),
      ),
      throwsA(isA<DataViolation>()),
    );
    expect(
      () => SceneRegion.fromJson(
        region([
          [0, 0],
          [1, 0],
          [2, 1],
        ]),
      ),
      throwsA(isA<DataViolation>()),
    );
  });
}
