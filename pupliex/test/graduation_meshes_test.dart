import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => hasGraduationAction(id) ? 'action' : 'word';
Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: _kind(id),
  page: 0,
  topicId: 't022',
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
  test('Graduation inventory is exact; all registered geometry is distinct and cached', () {
    expect(graduationWordIds, {
      't022_01',
      't022_02',
      't022_03',
      't022_04',
      't022_05',
      't022_06',
      't022_07',
      't022_08',
      't022_09',
      't022_010',
      't022_011',
      't022_112',
      't022_114',
      't022_115',
      't022_116',
      't022_117',
    });
    expect(graduationActionIds, {
      't022_0B',
      't022_0C',
      't022_0D',
      't022_0E',
      't022_1F',
      't022_1G',
      't022_1H',
      't022_1J',
    });
    expect(meshCollections['t022'], graduationMeshIds);
    expect(meshStudyTopicIds, contains('t022'));
    final signatures = <String>{};
    for (final id in graduationMeshIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, graduationMeshFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(graduationMeshFaces('t022_113'), isEmpty);
    expect(hasMeshObject(_word('t022_113')), isFalse);
  });
  test('Every action changes finite geometry and clamps phases; objects stay static', () {
    for (final id in graduationActionIds) {
      expect(hasContextAction(id), isTrue, reason: id);
      expect(meshActionLabel(id), 'Play action');
      final frames = [
        for (final p in [0.0, .25, .5, .75, 1.0]) contextActionFaces(id, p),
      ];
      expect(frames.every((f) => _finite(f, id)), isTrue, reason: id);
      expect(frames.map(_signature).toSet().length, greaterThan(1), reason: id);
      expect(
        _signature(graduationActionFaces(id, -1)),
        _signature(frames.first),
      );
      expect(_signature(graduationActionFaces(id, 2)), _signature(frames.last));
      expect(
        _signature(graduationActionFaces(id, double.nan)),
        _signature(frames.first),
      );
    }
    for (final id in graduationWordIds) {
      expect(hasContextAction(id), isFalse, reason: id);
      expect(graduationActionFaces(id, .5), isEmpty);
    }
  });
  test(
    'All new Graduation study scenes are excluded from automatic grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t022'],
          },
        ],
        'topics': [
          {
            'id': 't022',
            'unit': 'u',
            'title': 'Graduation',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in graduationMeshIds)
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
      expect(approvals.ids.intersection(graduationMeshIds), isEmpty);
    },
  );
  testWidgets(
    'Graduation thumbnails and sampled timelines paint without exceptions',
    (t) async {
      Future<void> paint(Widget child) async {
        final frame = SizedBox.square(dimension: 180, child: child);
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(body: Center(child: frame)),
          ),
        );
        expect(t.takeException(), isNull);
      }

      for (final id in graduationMeshIds) {
        final w = _word(id);
        await paint(MeshObjectPreview(word: w));
        if (!hasGraduationAction(id)) continue;
        final faces = objectFaces(w);
        final bounds = [
          for (final p in [0.0, .25, .5, .75, 1.0])
            ...contextActionFaces(id, p),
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
    },
  );
}
