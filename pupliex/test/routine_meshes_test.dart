import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) =>
    const {'t019_0G', 't019_0H', 't019_0I'}.contains(id) ? 'phrase' : 'action';
Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: _kind(id),
  page: 0,
  topicId: 't019',
);
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
    )
    .join('|');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Twelve daily routine IDs register distinct finite cached models', () {
    expect(routineMeshIds, {
      for (final letter in 'ABCDEFGHIJKL'.split('')) 't019_0$letter',
    });
    expect(meshCollections['t019'], routineMeshIds);
    expect(meshStudyTopicIds, contains('t019'));
    final signatures = <String>{};
    for (final id in routineMeshIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(faces.length, greaterThan(100), reason: id);
      expect(
        faces.every((f) => f.wordId == id && f.vertices.length >= 3),
        isTrue,
        reason: id,
      );
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
      );
      expect(identical(faces, routineMeshFaces(id)), isTrue);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(routineMeshFaces('t019_unknown'), isEmpty);
    expect(hasMeshObject(_word('t019_unknown')), isFalse);
  });
  test(
    'Every routine has distinct sampled animated poses with finite geometry',
    () {
      for (final id in routineMeshIds) {
        expect(hasContextAction(id), isTrue);
        expect(meshActionLabel(id), 'Play action');
        final poses = [
          for (final t in [0.0, .25, .5, .75, 1.0]) contextActionFaces(id, t),
        ];
        expect(
          poses.map(_signature).toSet().length,
          greaterThan(1),
          reason: id,
        );
        for (final pose in poses) {
          expect(
            pose.every((f) => f.wordId == id && f.vertices.length >= 3),
            isTrue,
          );
          expect(
            pose
                .expand((f) => f.vertices)
                .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
            isTrue,
          );
        }
        expect(_signature(routineActionFaces(id, -1)), _signature(poses.first));
        expect(_signature(routineActionFaces(id, 2)), _signature(poses.last));
      }
      expect(routineActionFaces('t019_unknown', .5), isEmpty);
    },
  );
  test('Contextual routines remain excluded from graded pictures', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t019'],
        },
      ],
      'topics': [
        {
          'id': 't019',
          'unit': 'u',
          'title': 'Routines',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in routineMeshIds)
              {
                'id': id,
                'label': '',
                'text': id,
                'kind': _kind(id),
                'page': 0,
                'hx': .5,
                'hy': .5,
              },
          ],
        },
      ],
    });
    final approvals = await PictureApprovals.load(repo);
    expect(approvals.ids.intersection(routineMeshIds), isEmpty);
  });
  testWidgets(
    'Each routine renders in the preview and at sampled action phases',
    (t) async {
      for (final id in routineMeshIds) {
        final w = _word(id), faces = objectFaces(w);
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: SizedBox.square(
                  dimension: 180,
                  child: MeshObjectPreview(word: w),
                ),
              ),
            ),
          ),
        );
        expect(t.takeException(), isNull, reason: id);
        final bounds = [
          for (final phase in [0.0, .25, .5, .75, 1.0])
            ...contextActionFaces(id, phase),
        ];
        for (final phase in [0.0, .5, 1.0]) {
          await t.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox.square(
                    dimension: 180,
                    child: CustomPaint(
                      painter: MeshObjectPainter(
                        faces,
                        action: id,
                        actionPhase: phase,
                        actionBounds: bounds,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          expect(t.takeException(), isNull, reason: id);
        }
      }
    },
  );
}
