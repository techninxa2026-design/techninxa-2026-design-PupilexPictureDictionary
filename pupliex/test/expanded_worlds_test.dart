import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/worlds/expanded_worlds.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';
import 'package:pupliex/widgets/picture_crop.dart';

Word _word(String id) => Word(
  id: id,
  label: '',
  text: 'Test word',
  kind: 'word',
  page: 0,
  topicId: id.split('_').first,
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All six room worlds are registered and use stable vocabulary IDs', () {
    expect(meshWorldTopicIds.toSet().length, 6);
    final maps = {
      bedroomTopicId: bedroomArt,
      bathroomTopicId: bathArt,
      classroomTopicId: schoolArt,
      diningTopicId: diningArt,
    };
    final anchors = {
      bedroomTopicId: ['t032_08', 't032_04', 't032_023'],
      bathroomTopicId: ['t031_02', 't031_022', 't031_027'],
      classroomTopicId: ['t001_01', 't001_06', 't001_07'],
      diningTopicId: ['t029_016', 't029_017', 't029_04'],
    };
    for (final id in maps.keys) {
      final mesh = meshForTopic(id)!;
      expect(maps[id]!.keys, containsAll(mesh.ids), reason: id);
      expect(mesh.visibleIds.length, greaterThanOrEqualTo(8), reason: id);
      expect(mesh.visibleIds, containsAll(anchors[id]!), reason: id);
      for (final word in mesh.visibleIds) {
        final point = mesh.visiblePoint(word)!;
        expect((Offset.zero & MeshWorld.canvasSize).contains(point), isTrue);
        expect(mesh.pick(point), word);
      }
      expect(mesh.pick(Offset.zero), isNull);
      final words = mesh.visibleIds.map(_word).toList();
      final topic = Topic(
        id: id,
        unitId: 'housing',
        title: 'Room',
        emoji: '',
        pages: const [],
        words: words,
      );
      expect(supportsMeshWorld(topic), isTrue);
    }
    expect(bathroomWorld.ids, isNot(contains('t031_017')));
    expect(bathroomWorld.ids, isNot(contains('t031_018')));
  });
  test(
    'Actual fan blades and drawer faces move independently of their supports',
    () {
      final blades = diningWorld.sourceFaces.firstWhere(
        (f) =>
            f.wordId == 't029_04' &&
            f.vertices.every((v) => v.z >= 3.389 && v.z <= 3.436),
      );
      final vertex = blades.vertices.first;
      final turned = animatedMeshVertex(blades, vertex, 't029_04', .25);
      expect(turned.z, vertex.z);
      expect(
        (turned.x - vertex.x).abs() + (turned.y - vertex.y).abs(),
        greaterThan(.05),
      );
      final support = diningWorld.sourceFaces.firstWhere(
        (f) => f.wordId == 't029_04' && f.vertices.any((v) => v.z > 3.5),
      );
      expect(
        animatedMeshVertex(support, support.vertices.first, 't029_04', .25),
        same(support.vertices.first),
      );
      final kitchen = meshForTopic('t028')!;
      final drawer = kitchen.sourceFaces.firstWhere(
        (f) => f.wordId == 't028_023' && f.vertices.every((v) => v.y >= 1.259),
      );
      final d = drawer.vertices.first,
          opened = animatedMeshVertex(drawer, d, 't028_023', .5);
      expect(opened.y - d.y, closeTo(.42, .0001));
      expect(animatedMeshVertex(drawer, d, 't028_023', 0).y, d.y);
    },
  );
  testWidgets('Reduced-motion inspection stays manually controllable', (
    t,
  ) async {
    final word = _word('t029_04');
    await t.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(body: MeshObjectInspector(word: word)),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Replay rotation'), findsNothing);
    expect(find.text('Spin fan'), findsOneWidget);
    await t.tap(find.text('Spin fan'));
    await t.pumpAndSettle();
    expect(find.text('Turn model'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'Mapped thumbnails use true 3D and unmapped room vocabulary has no fake image',
    (t) async {
      final word = _word('t031_02'), missing = _word('t031_unknown');
      final topic = Topic(
        id: bathroomTopicId,
        unitId: 'housing',
        title: 'Bathroom',
        emoji: '',
        pages: const [],
        words: [word, missing],
      );
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                WordThumb(topic: topic, word: word),
                WordThumb(topic: topic, word: missing),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(MeshObjectPreview), findsOneWidget);
      expect(find.byType(VectorWordArt), findsNothing);
      expect(find.byTooltip('Audio and text only'), findsOneWidget);
    },
  );
}
