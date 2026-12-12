import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/worlds/kitchen_screen.dart';
import 'package:pupliex/worlds/living_room_world.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/illustrations/vector_art.dart';

class _Voice extends Speaker {
  _Voice(super.store);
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

Word _entry(String id, String text) => Word(
  id: id,
  label: '',
  text: text,
  kind: 'word',
  page: 0,
  topicId: livingRoomTopicId,
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Living room uses authored geometry and existing vocabulary IDs', () {
    expect(livingRoomWorld.ids, livingRoomObjectIds);
    expect(livingArt.keys, containsAll(livingRoomObjectIds));
    expect(livingRoomWorld.visibleIds.length, greaterThanOrEqualTo(10));
    for (final id in ['t030_019', 't030_023', 't030_026', 't030_027']) {
      expect(livingRoomWorld.visibleIds, contains(id));
    }
    for (final id in livingRoomWorld.visibleIds) {
      final p = livingRoomWorld.visiblePoint(id)!;
      expect((Offset.zero & MeshWorld.canvasSize).contains(p), isTrue);
      expect(livingRoomWorld.pick(p), id);
    }
    expect(livingRoomWorld.pick(Offset.zero), isNull);
    expect(meshForTopic('t030'), same(livingRoomWorld));
    expect(meshForTopic('unmapped'), isNull);
  });
  testWidgets(
    'Living room shares label-free discovery and unscored sound recall',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load(), voice = _Voice(store);
      final a = _entry('t030_019', 'sofa'),
          b = _entry('t030_023', 'coffee table');
      final topic = Topic(
        id: livingRoomTopicId,
        unitId: 'housing',
        title: 'A Living Room',
        emoji: '',
        pages: const [TopicPage(image: 'p001.webp', w: 100, h: 100, book: 1)],
        words: [a, b, _entry('t030_05', 'ceiling')],
      );
      expect(supportsMeshWorld(topic), isTrue);
      expect(supportsKitchenWorld(topic), isFalse);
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
          child: MaterialApp(home: MeshWorldScreen(topic: topic)),
        ),
      );
      // Hotspots intentionally repeat; wait for the finite zoom/sheet transitions.
      Future<void> settleScene() async {
        await t.pump();
        await t.pump(const Duration(milliseconds: 600));
        await t.pump();
      }

      await settleScene();
      expect(find.text(a.display), findsNothing);
      expect(find.text(b.display), findsNothing);
      Future<void> pick(Word word) async {
        final sheet = t.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        sheet.controller!.jumpTo(.42);
        await settleScene();
        await t.tap(find.byTooltip('Reset zoom'));
        await settleScene();
        final rect = t.getRect(find.byKey(const ValueKey('t030-mesh')));
        final p = livingRoomWorld.visiblePoint(word.id)!;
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
      for (var i = 0; i < 2; i++) {
        await pick(voice.spoken.last == a.speech ? a : b);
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
}
