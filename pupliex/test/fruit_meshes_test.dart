import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/worlds/fruit_meshes.dart';
import 'package:pupliex/worlds/kitchen_screen.dart';
import 'package:pupliex/worlds/mesh_object.dart';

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

Word _word(String id, String text) =>
    Word(id: id, label: '', text: text, kind: 'word', page: 0, topicId: 't037');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All 27 known fruit entries have original finite mesh geometry', () {
    expect(fruitMeshIds, fruitArt.keys.toSet());
    expect(fruitMeshIds.length, 27);
    final fingerprints = <String>{};
    for (final id in fruitMeshIds) {
      final faces = fruitMeshFaces(id);
      expect(faces.length, greaterThan(20), reason: id);
      expect(
        faces.every((f) => f.wordId == id && f.vertices.length >= 3),
        isTrue,
      );
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
      );
      expect(fruitMeshFaces(id), same(faces));
      final fingerprint = faces
          .map(
            (f) =>
                '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
          )
          .join('|');
      expect(
        fingerprints.add(fingerprint),
        isTrue,
        reason: 'Duplicate full model $id',
      );
    }
    expect(fruitMeshFaces('t037_missing'), isEmpty);
  });
  testWidgets(
    'Fruit discovery uses 3D models and hides spelling until requested',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load(), voice = _Voice(store);
      final apple = _word('t037_04', 'apple'), pear = _word('t037_06', 'pear');
      final topic = Topic(
        id: 't037',
        unitId: 'food',
        title: 'Fruit',
        emoji: '',
        pages: const [],
        words: [apple, pear],
      );
      expect(supports3DTopic(topic), isTrue);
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
      await t.pumpAndSettle();
      expect(find.byType(MeshObjectPreview), findsNWidgets(2));
      expect(find.text(apple.display), findsNothing);
      final sheet = t.widget<DraggableScrollableSheet>(
        find.byType(DraggableScrollableSheet),
      );
      sheet.controller!.jumpTo(.18);
      await t.pumpAndSettle();
      expect(find.byKey(ValueKey('hotspot:${apple.id}')), findsOneWidget);
      expect(find.byKey(ValueKey('hotspot:${pear.id}')), findsOneWidget);
      sheet.controller!.jumpTo(.42);
      await t.pumpAndSettle();
      expect(find.byKey(ValueKey('hotspot:${apple.id}')), findsNothing);
      await t.tap(find.byKey(ValueKey('model:${apple.id}')));
      await t.pumpAndSettle();
      expect(voice.spoken.last, apple.speech);
      expect(find.text(apple.display), findsNothing);
      Future<void> reach(Finder control) async {
        final scroll = find
            .descendant(
              of: find.byKey(const ValueKey('world-panel')),
              matching: find.byType(Scrollable),
            )
            .first;
        await t.scrollUntilVisible(control, 80, scrollable: scroll);
        await t.ensureVisible(control);
        await t.pumpAndSettle();
      }

      Future<void> resetPanel() async {
        final sheet = t.widget<DraggableScrollableSheet>(
          find.byType(DraggableScrollableSheet),
        );
        sheet.controller!.jumpTo(.42);
        await t.pumpAndSettle();
      }

      await reach(find.text('Show word'));
      await t.tap(find.text('Show word'));
      await t.pumpAndSettle();
      await reach(find.text(apple.display));
      expect(find.text(apple.display), findsOneWidget);
      await resetPanel();
      await t.tap(find.byKey(ValueKey('model:${pear.id}')));
      await t.pumpAndSettle();
      expect(voice.spoken.last, pear.speech);
      await reach(find.text('Find by sound').last);
      await t.tap(find.text('Find by sound').last);
      await t.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        final id = voice.spoken.last == apple.speech ? apple.id : pear.id;
        await resetPanel();
        await t.tap(find.byKey(ValueKey('model:$id')));
        await t.pumpAndSettle();
        expect(find.text('You found it!'), findsOneWidget);
        await reach(find.text('Continue'));
        await t.tap(find.text('Continue'));
        await t.pumpAndSettle();
      }
      expect(find.text('Sound recall complete'), findsOneWidget);
      expect(store.xp, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump();
      await store.flush();
      store.dispose();
    },
  );
}
