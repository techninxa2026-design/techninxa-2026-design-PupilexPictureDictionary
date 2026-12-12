import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => hasLifeAction(id) ? 'action' : 'word';
Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: _kind(id),
  page: 0,
  topicId: 't020',
);
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
    )
    .join('|');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All 20 Life Events IDs are registered and have distinct finite cached geometry', () {
    expect(lifeActionIds, {
      for (final letter in 'ABCDEFGHJKL'.split('')) 't020_0$letter',
    });
    expect(lifeDocumentIds, {for (var i = 11; i <= 19; i++) 't020_$i'});
    expect(meshCollections['t020'], lifeMeshIds);
    expect(meshStudyTopicIds, contains('t020'));
    final signatures = <String>{};
    for (final id in lifeMeshIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(faces.length, greaterThan(25), reason: id);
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
        reason: id,
      );
      expect(identical(faces, lifeMeshFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(lifeMeshFaces('t020_0I'), isEmpty);
    expect(hasMeshObject(_word('t020_0I')), isFalse);
  });
  test('Milestone timelines change geometry and clamp phases; documents are static', () {
    for (final id in lifeActionIds) {
      expect(hasContextAction(id), isTrue);
      expect(meshActionLabel(id), 'Play action');
      final poses = [
        for (final t in [0.0, .25, .5, .75, 1.0]) contextActionFaces(id, t),
      ];
      expect(poses.map(_signature).toSet().length, greaterThan(1), reason: id);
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
      expect(_signature(lifeActionFaces(id, -1)), _signature(poses.first));
      expect(_signature(lifeActionFaces(id, 2)), _signature(poses.last));
    }
    for (final id in lifeDocumentIds) {
      expect(hasContextAction(id), isFalse, reason: id);
      expect(lifeActionFaces(id, .5), isEmpty);
    }
  });
  test(
    'Contextual milestone scenes and fictional documents remain study-only',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t020'],
          },
        ],
        'topics': [
          {
            'id': 't020',
            'unit': 'u',
            'title': 'Life Events',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in lifeMeshIds)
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
      expect(approvals.ids.intersection(lifeMeshIds), isEmpty);
    },
  );
  testWidgets(
    'All milestone and document scenes paint, including sampled animation phases',
    (t) async {
      for (final id in lifeMeshIds) {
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
        if (!hasLifeAction(id)) continue;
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
