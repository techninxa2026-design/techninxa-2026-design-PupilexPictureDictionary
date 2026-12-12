import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/everyday_contrast_meshes.dart';
import 'package:pupliex/worlds/everyday_records_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: 'word',
  page: 0,
  topicId: id.split('_').first,
);
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
    )
    .join('|');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ids = {...contrastMeshIds, ...personalMeshIds, ...shoppingMeshIds};
  test('All 52 new mappings have distinct finite original geometry', () {
    expect(contrastMeshIds.length, 23);
    expect(personalMeshIds.length, 19);
    expect(shoppingMeshIds.length, 10);
    expect(ids.length, 52);
    final signatures = <String>{};
    for (final id in ids) {
      final w = _word(id), faces = objectFaces(w);
      expect(hasMeshObject(w), isTrue, reason: id);
      expect(meshCollections[w.topicId], contains(id));
      expect(faces.length, greaterThan(10), reason: id);
      expect(faces.every((f) => f.wordId == id), isTrue, reason: id);
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
        reason: id,
      );
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(recordMeshFaces('t002_0B'), isEmpty);
    expect(hasMeshObject(_word('t002_0B')), isTrue);
    expect(objectFaces(_word('t002_0B')), isNotEmpty);
    expect(hasMeshObject(_word('t002_unknown')), isFalse);
    expect(contrastMeshFaces('t008_unknown'), isEmpty);
  });
  test(
    'Five writing, spelling and shopping action demonstrations change geometry',
    () {
      final actions = ids.where(hasRecordAction).toList();
      expect(actions.length, 5);
      for (final id in actions) {
        final poses = [
          for (final phase in [0.0, .25, .5, .75, 1.0])
            contextActionFaces(id, phase),
        ];
        expect(
          poses.map(_signature).toSet().length,
          greaterThan(1),
          reason: id,
        );
        expect(
          poses
              .expand((f) => f)
              .expand((f) => f.vertices)
              .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
          isTrue,
          reason: id,
        );
        expect(meshActionLabel(id), 'Play action');
      }
    },
  );
  test(
    'Contextual models do not automatically become approved quiz answers',
    () async {
      final topicIds = ['t002', 't008', 't015'];
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': topicIds,
          },
        ],
        'topics': [
          for (final topic in topicIds)
            {
              'id': topic,
              'unit': 'u',
              'title': topic,
              'emoji': '',
              'pages': [
                {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
              ],
              'words': [
                for (final id in ids.where((i) => i.startsWith(topic)))
                  {
                    'id': id,
                    'label': '',
                    'text': id,
                    'kind': 'word',
                    'page': 0,
                  },
              ],
            },
        ],
      });
      final approvals = await PictureApprovals.load(repo);
      expect(approvals.ids.intersection(ids), isEmpty);
    },
  );
  testWidgets('Every new contextual model renders using the 3D preview', (
    t,
  ) async {
    for (final id in ids) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 180,
                child: MeshObjectPreview(word: _word(id)),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
    }
    for (final id in ids.where(hasRecordAction)) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 180,
                child: CustomPaint(
                  painter: MeshObjectPainter(
                    objectFaces(_word(id)),
                    action: id,
                    actionPhase: .5,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
    }
  });
}
