import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/worlds/kitchen_world.dart';
import 'package:pupliex/worlds/kitchen_screen.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_hotspots.dart';

class WorldVoice extends Speaker {
  WorldVoice(super.store);
  final spoken = <String>[];
  @override
  Future<void> say(String text, {bool slow = false}) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
  @override
  void tap() {}
  @override
  void good() {}
  @override
  void bad() {}
  @override
  void celebrate() {}
}

Word entry(String id, String text) => Word(
  id: id,
  label: '',
  text: text,
  kind: 'word',
  page: 0,
  topicId: kitchenTopicId,
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Projection and picking use real visible geometry', () {
    expect(kitchenWorld.ids, kitchenObjectIds);
    expect(kitchenWorld.visibleIds.length, greaterThanOrEqualTo(12));
    for (final id in [
      't028_09',
      't028_010',
      't028_06',
      't028_022',
      't028_024',
    ]) {
      expect(kitchenWorld.visibleIds, contains(id));
    }
    for (final id in kitchenWorld.visibleIds) {
      final point = kitchenWorld.visiblePoint(id)!;
      expect((Offset.zero & MeshWorld.canvasSize).contains(point), isTrue);
      expect(kitchenWorld.pick(point), id);
    }
    expect(kitchenWorld.pick(Offset.zero), isNull);
    expect(kitchenWorld.ids, isNot(contains('t028_05')));
    expect(kitchenWorld.ids, isNot(contains('t028_021')));
  });
  testWidgets(
    'Kitchen reveals vocabulary only on request and recalls by sound',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load(), voice = WorldVoice(store);
      final a = entry('t028_09', 'refrigerator'),
          b = entry('t028_010', 'freezer');
      final topic = Topic(
        id: kitchenTopicId,
        unitId: 'housing',
        title: 'A Kitchen',
        emoji: '',
        pages: const [TopicPage(image: 'p001.webp', w: 100, h: 100, book: 1)],
        words: [a, b, entry('t028_05', 'garbage disposal')],
      );
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: store),
            Provider<Speaker>.value(value: voice),
          ],
          child: MaterialApp(home: KitchenWorldScreen(topic: topic)),
        ),
      );
      Future<void> settleScene() async {
        await t.pump();
        await t.pump(const Duration(milliseconds: 600));
        await t.pump();
      }

      await settleScene();
      expect(find.text(a.display), findsNothing);
      expect(find.text(b.display), findsNothing);
      expect(voice.spoken, isEmpty);
      Future<void> pick(Word w) async {
        final sheet = t.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        sheet.controller!.jumpTo(.42);
        await settleScene();
        await t.tap(find.byTooltip('Reset zoom'));
        await settleScene();
        final rect = t.getRect(find.byKey(const ValueKey('kitchen-mesh')));
        final p = kitchenWorld.visiblePoint(w.id)!;
        await t.tapAt(
          Offset(
            rect.left + p.dx / MeshWorld.canvasSize.width * rect.width,
            rect.top + p.dy / MeshWorld.canvasSize.height * rect.height,
          ),
        );
        await settleScene();
      }

      await pick(a);
      expect(voice.spoken.last, a.speech);
      expect(find.text(a.display), findsNothing);
      expect(
        t
            .widget<InteractiveViewer>(find.byType(InteractiveViewer))
            .transformationController!
            .value
            .getMaxScaleOnAxis(),
        closeTo(2.2, .01),
      );
      Future<void> showControl(Finder finder) async {
        final scroll = find
            .descendant(
              of: find.byKey(const ValueKey('world-panel')),
              matching: find.byType(Scrollable),
            )
            .first;
        await t.scrollUntilVisible(finder, 80, scrollable: scroll);
        await t.ensureVisible(finder);
        await settleScene();
      }

      await showControl(find.text('Show word'));
      await t.tap(find.text('Show word'));
      await settleScene();
      await showControl(find.text(a.display));
      expect(find.text(a.display), findsOneWidget);
      await pick(b);
      expect(voice.spoken.last, b.speech);
      expect(find.text(b.display), findsNothing);
      await showControl(find.text('Find by sound').last);
      await t.tap(find.text('Find by sound').last);
      await settleScene();
      expect(find.text('Listen to the clue'), findsOneWidget);
      for (var i = 0; i < 2; i++) {
        final target = voice.spoken.last == a.speech ? a : b;
        await pick(target);
        await showControl(find.text('You found it!'));
        expect(find.text('You found it!'), findsOneWidget);
        await showControl(find.text('Continue'));
        await t.tap(find.text('Continue'));
        await settleScene();
      }
      expect(find.text('Sound recall complete'), findsOneWidget);
      expect(store.xp, 0);
      expect(store.boxOf(a.id), 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump();
      await store.flush();
      store.dispose();
    },
  );
  testWidgets(
    'Hotspots repaint while visible and stop under reduced motion or muted tickers',
    (t) async {
      final transform = TransformationController();
      Future<void> mount({required bool reduced, required bool visible}) async {
        await t.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: TickerMode(
                enabled: visible,
                child: WorldHotspots(
                  artRect: const Rect.fromLTWH(0, 0, 300, 300),
                  points: const {'a': Offset(.25, .25), 'b': Offset(.75, .75)},
                  numbers: const {'a': 1, 'b': 2},
                  mastered: const {'b'},
                  selected: null,
                  transform: transform,
                ),
              ),
            ),
          ),
        );
        await t.pump();
      }

      await mount(reduced: false, visible: true);
      await t.pump(const Duration(milliseconds: 1800));
      expect(t.binding.hasScheduledFrame, isTrue);
      await mount(reduced: true, visible: true);
      await t.pumpAndSettle();
      expect(t.binding.hasScheduledFrame, isFalse);
      await mount(reduced: false, visible: false);
      await t.pumpAndSettle();
      expect(t.binding.hasScheduledFrame, isFalse);
      await mount(reduced: false, visible: true);
      await t.pump(const Duration(milliseconds: 1800));
      expect(t.binding.hasScheduledFrame, isTrue);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      transform.dispose();
      expect(t.takeException(), isNull);
    },
  );
}
