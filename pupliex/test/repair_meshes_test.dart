import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => repairActionIds.contains(id) ? 'phrase' : 'word';
Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: _kind(id),
  page: 0,
  topicId: 't036',
);
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';')}',
    )
    .join('|');
bool _finite(List<MeshFace> faces, String id) =>
    faces.isNotEmpty &&
    faces.every(
      (f) =>
          f.wordId == id &&
          f.vertices.length >= 3 &&
          f.vertices.every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All 27 Household Repairs IDs have distinct registered cached geometry',
    () {
      expect(repairMeshIds, {
        't036_01',
        't036_02',
        't036_03',
        't036_04',
        't036_05',
        't036_06',
        't036_07',
        't036_08',
        't036_09',
        't036_010',
        't036_011',
        't036_012',
        't036_013',
        't036_014',
        't036_115',
        't036_116',
        't036_117',
        't036_118',
        't036_119',
        't036_120',
        't036_121',
        't036_122',
        't036_123',
        't036_124',
        't036_125',
        't036_126',
        't036_127',
      });
      expect(repairActionIds, {
        't036_01',
        't036_02',
        't036_03',
        't036_04',
        't036_05',
        't036_06',
        't036_07',
        't036_115',
        't036_116',
        't036_117',
        't036_118',
        't036_119',
      });
      expect(meshCollections['t036'], repairMeshIds);
      expect(meshStudyTopicIds, contains('t036'));
      final signatures = <String>{};
      for (final id in repairMeshIds) {
        final w = _word(id);
        expect(hasMeshObject(w), isTrue, reason: id);
        final faces = objectFaces(w);
        expect(_finite(faces, id), isTrue, reason: id);
        expect(identical(faces, repairFaces(id)), isTrue, reason: id);
        expect(signatures.add(_signature(faces)), isTrue, reason: id);
      }
      expect(repairFaces('t036_unknown'), isEmpty);
      expect(hasMeshObject(_word('t036_unknown')), isFalse);
    },
  );
  test(
    'Each repair phrase changes finite geometry and clamps invalid phases',
    () {
      for (final id in repairActionIds) {
        expect(hasContextAction(id), isTrue, reason: id);
        expect(meshActionLabel(id), 'Play action');
        final frames = [
          for (final p in [0.0, .25, .5, .75, 1.0]) contextActionFaces(id, p),
        ];
        expect(frames.every((f) => _finite(f, id)), isTrue, reason: id);
        expect(
          frames.map(_signature).toSet().length,
          greaterThan(1),
          reason: id,
        );
        expect(_signature(repairActionFaces(id, -1)), _signature(frames.first));
        expect(_signature(repairActionFaces(id, 2)), _signature(frames.last));
        expect(
          _signature(repairActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(repairActionFaces('t036_unknown', .5), isEmpty);
    },
  );
  test(
    'Contextual repair scenes remain excluded from automatic picture grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t036'],
          },
        ],
        'topics': [
          {
            'id': 't036',
            'unit': 'u',
            'title': 'Household Repairs',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in repairMeshIds)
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
      expect(approvals.ids.intersection(repairMeshIds), isEmpty);
    },
  );
  testWidgets('Household Repairs previews and sampled action phases paint', (
    t,
  ) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in repairMeshIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasRepairAction(id)) continue;
      final faces = objectFaces(w);
      final bounds = [
        for (final p in [0.0, .25, .5, .75, 1.0]) ...contextActionFaces(id, p),
      ];
      for (final p in [0.0, .5, 1.0]) {
        await paint(
          CustomPaint(
            painter: MeshObjectPainter(
              faces,
              action: id,
              actionPhase: p,
              actionBounds: bounds,
            ),
          ),
        );
      }
    }
  });
}
