import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/hair_tool_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: hasHairAction(id) ? 'action' : 'word',
  page: 0,
  topicId: 't017',
);
String signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
    )
    .join('|');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Twenty-one distinct registered hair-care and hairstyle models use finite cached geometry', () {
    expect(hairToolMeshIds, {'t017_018', 't017_019', 't017_020', 't017_021'});
    expect(hairStyleMeshIds.length, 13);
    expect(hairActionMeshIds, {'t017_0A', 't017_0B', 't017_0C', 't017_0D'});
    expect(hairStudyMeshIds.length, 21);
    expect(meshCollections['t017'], hairStudyMeshIds);
    expect(meshStudyTopicIds, contains('t017'));
    final signatures = <String>{};
    for (final id in hairStudyMeshIds) {
      final w = word(id);
      expect(hasMeshObject(w), isTrue);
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
      );
      expect(identical(faces, hairToolFaces(id)), isTrue);
      expect(signatures.add(signature(faces)), isTrue);
    }
    expect(hairToolFaces('t017_unknown'), isEmpty);
    expect(hasMeshObject(word('t017_unknown')), isFalse);
    expect(objectFaces(word('t017_unknown')), isEmpty);
  });
  test(
    'Hair color examples isolate hue and bald model removes scalp geometry',
    () {
      final ids = ['t017_013', 't017_014', 't017_015', 't017_016', 't017_017'];
      String geometry(String id) => hairToolFaces(id)
          .map((f) => f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';'))
          .join('|');
      expect(ids.map(geometry).toSet().length, 1);
      expect(ids.map((id) => signature(hairToolFaces(id))).toSet().length, 5);
      expect(
        hairToolFaces('t017_012').length,
        lessThan(hairToolFaces('t017_04').length),
      );
    },
  );
  test(
    'Four contextual actions articulate geometry and retain finite bounds',
    () {
      for (final id in hairActionMeshIds) {
        expect(hasContextAction(id), isTrue);
        expect(meshActionLabel(id), 'Play action');
        final poses = [
          for (final t in [0.0, .25, .5, .75, 1.0]) contextActionFaces(id, t),
        ];
        expect(poses.map(signature).toSet().length, greaterThan(2), reason: id);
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
        expect(signature(hairActionFaces(id, -1)), signature(poses.first));
        expect(signature(hairActionFaces(id, 2)), signature(poses.last));
      }
      expect(hairActionFaces('t017_unknown', .5), isEmpty);
    },
  );
  testWidgets('Context actions paint at multiple phases without exceptions', (
    t,
  ) async {
    for (final id in hairActionMeshIds) {
      final faces = objectFaces(word(id));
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
  });
  test('Unreviewed hair-care art stays out of graded pictures', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t017'],
        },
      ],
      'topics': [
        {
          'id': 't017',
          'unit': 'u',
          'title': 'Hair',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in hairStudyMeshIds)
              {
                'id': id,
                'label': '',
                'text': id,
                'kind': hasHairAction(id) ? 'action' : 'word',
                'page': 0,
              },
          ],
        },
      ],
    });
    final approvals = await PictureApprovals.load(repo);
    expect(approvals.ids.intersection(hairStudyMeshIds), isEmpty);
  });
  testWidgets('Every hair study model paints at study thumbnail size', (
    t,
  ) async {
    for (final id in hairStudyMeshIds) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 180,
                child: MeshObjectPreview(word: word(id)),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
    }
  });
}
