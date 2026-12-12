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
        root['media'][0]['variants'][0]['path'] = '../escape.webp';
        await manifest.writeAsString(jsonEncode(root));
        await expectLater(
          PilotCatalog.open(temp, allowReviewCandidates: true),
          throwsA(isA<DataViolation>()),
        );
      });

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
            final second = scene.regions[1];
            final list = find.byKey(ValueKey('pilot-object:${second.senseId}'));
            await t.ensureVisible(list);
            await t.pump();
            expect(t.getSize(list).height, greaterThanOrEqualTo(48));
            await t.tap(list);
            await t.pump();
            expect(find.text('Selected: ${second.label}'), findsOneWidget);
            final tab = find.widgetWithText(
              ChoiceChip,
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
              ChoiceChip,
              catalog.assets[scene.assetId]!.label,
            );
            await t.ensureVisible(back);
            await t.pump();
            await t.tap(back);
            await t.pump();
            expect(find.text('Selected: ${second.label}'), findsOneWidget);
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
