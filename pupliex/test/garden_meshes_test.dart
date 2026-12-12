import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/worlds/garden_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: gardenActionIds.contains(id) ? 'action' : 'word',
  page: 0,
  topicId: 't027',
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Garden models exactly match known vocabulary IDs and have distinct finite geometry', () {
    expect(
      gardenMeshIds.difference(gardenActionIds),
      gardenArt.keys
          .where((id) => int.tryParse(id.split('_').last) != null)
          .toSet(),
    );
    expect(gardenActionIds, {
      't027_0A',
      't027_0B',
      't027_0C',
      't027_0D',
      't027_0E',
      't027_0F',
    });
    expect(gardenMeshIds.length, 27);
    expect(meshCollections['t027'], gardenMeshIds);
    final signatures = <String>{};
    for (final id in gardenMeshIds) {
      final faces = gardenMeshFaces(id);
      expect(faces.length, greaterThan(10), reason: id);
      expect(faces.every((f) => f.wordId == id), isTrue);
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
      );
      final signature = faces
          .map(
            (f) =>
                '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
          )
          .join('|');
      expect(signatures.add(signature), isTrue, reason: id);
      expect(hasMeshObject(_word(id)), isTrue);
      expect(objectFaces(_word(id)), same(faces));
    }
    expect(gardenMeshFaces('t027_unknown'), isEmpty);
    final topic = Topic(
      id: 't027',
      unitId: 'housing',
      title: 'Garden',
      emoji: '',
      pages: const [],
      words: gardenMeshIds.map(_word).toList(),
    );
    expect(supports3DTopic(topic), isTrue);
    expect(meshStudyTopicIds, contains(topic.id));
  });
  test('Each garden action changes finite geometry and clamps phases', () {
    String signature(List<MeshFace> faces) => faces
        .map(
          (f) =>
              '${f.color.toARGB32()}:${f.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';')}',
        )
        .join('|');
    for (final id in gardenActionIds) {
      expect(hasContextAction(id), isTrue, reason: id);
      final frames = [
        for (final p in [0.0, .25, .5, .75, 1.0]) contextActionFaces(id, p),
      ];
      expect(
        frames.every(
          (f) =>
              f.isNotEmpty &&
              f.every(
                (face) =>
                    face.wordId == id &&
                    face.vertices.length >= 3 &&
                    face.vertices.every(
                      (v) => v.x.isFinite && v.y.isFinite && v.z.isFinite,
                    ),
              ),
        ),
        isTrue,
        reason: id,
      );
      expect(frames.map(signature).toSet().length, greaterThan(1), reason: id);
      expect(signature(gardenActionFaces(id, -1)), signature(frames.first));
      expect(signature(gardenActionFaces(id, 2)), signature(frames.last));
      expect(
        signature(gardenActionFaces(id, double.nan)),
        signature(frames.first),
      );
    }
    expect(gardenActionFaces('t027_01', .5), isEmpty);
  });
  test('Garden action models remain study-only', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t027'],
        },
      ],
      'topics': [
        {
          'id': 't027',
          'unit': 'u',
          'title': 'Garden',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in gardenActionIds)
              {
                'id': id,
                'label': '',
                'text': id,
                'kind': 'action',
                'page': 0,
                'hx': .5,
                'hy': .5,
              },
          ],
        },
      ],
    });
    final approvals = await PictureApprovals.load(repo);
    expect(approvals.ids.intersection(gardenActionIds), isEmpty);
  });
  testWidgets('All garden models paint in the 3D viewer', (t) async {
    for (final id in gardenMeshIds) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                height: 180,
                child: MeshObjectPreview(word: _word(id)),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
      expect(find.byType(MeshObjectPreview), findsOneWidget);
    }
  });
}
