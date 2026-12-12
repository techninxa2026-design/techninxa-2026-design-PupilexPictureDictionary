import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/anatomy_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => symptomActionIds.contains(id) ? 'action' : 'word';
Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: _kind(id),
  page: 0,
  topicId: id.split('_').first,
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
  test('All 21 Symptoms IDs have distinct registered cached geometry', () {
    expect(symptomIds, {
      't058_01',
      't058_02',
      't058_03',
      't058_04',
      't058_05',
      't058_06',
      't058_07',
      't058_08',
      't058_09',
      't058_010',
      't058_011',
      't058_012',
      't058_013',
      't058_014',
      't058_015',
      't058_016',
      't058_0A',
      't058_0B',
      't058_0C',
      't058_0D',
      't058_0E',
    });
    expect(symptomActionIds, {
      't058_0A',
      't058_0B',
      't058_0C',
      't058_0D',
      't058_0E',
    });
    expect(meshCollections['t058'], symptomIds);
    expect(meshStudyTopicIds, containsAll(['t058']));
    final signatures = <String>{};
    for (final id in symptomIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, symptomFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(symptomFaces('t058_unknown'), isEmpty);
    expect(hasMeshObject(_word('t058_unknown')), isFalse);
  });
  test(
    'Each symptom action changes finite geometry and clamps invalid phases',
    () {
      for (final id in symptomActionIds) {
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
        expect(
          _signature(symptomActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(_signature(symptomActionFaces(id, 2)), _signature(frames.last));
        expect(
          _signature(symptomActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(symptomActionFaces('t058_unknown', .5), isEmpty);
    },
  );
  test(
    'Contextual symptom scenes remain excluded from automatic picture grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t058'],
          },
        ],
        'topics': [
          for (final topic in ['t058'])
            {
              'id': topic,
              'unit': 'u',
              'title': topic,
              'emoji': '',
              'pages': [
                {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
              ],
              'words': [
                for (final id in symptomIds.where(
                  (id) => id.startsWith('${topic}_'),
                ))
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
      expect(approvals.ids.intersection(symptomIds), isEmpty);
    },
  );
  testWidgets('Symptoms previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in symptomIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasSymptomAction(id)) continue;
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
