import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => 'word';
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
  test('All 63 Transport IDs have distinct registered cached geometry', () {
    expect(transportIds, {
      't077_01',
      't077_02',
      't077_03',
      't077_04',
      't077_05',
      't077_06',
      't077_07',
      't077_08',
      't077_09',
      't077_010',
      't077_011',
      't077_012',
      't077_013',
      't077_014',
      't077_015',
      't077_016',
      't077_017',
      't077_018',
      't077_019',
      't077_020',
      't077_021',
      't077_022',
      't077_023',
      't078_01',
      't078_02',
      't078_03',
      't078_04',
      't078_05',
      't078_06',
      't078_07',
      't078_08',
      't078_09',
      't078_010',
      't078_011',
      't079_01',
      't079_02',
      't079_03',
      't079_04',
      't079_05',
      't079_06',
      't079_07',
      't079_08',
      't079_09',
      't079_010',
      't079_015',
      't079_016',
      't079_017',
      't079_041',
      't079_042',
      't079_043',
      't079_044',
      't080_01',
      't080_02',
      't080_03',
      't080_04',
      't080_05',
      't080_06',
      't080_07',
      't080_08',
      't080_09',
      't080_010',
      't080_013',
      't080_014',
    });
    expect(transportActionIds, {
      't078_01',
      't078_02',
      't078_03',
      't078_04',
      't078_05',
      't078_06',
      't078_07',
      't078_08',
      't078_09',
      't078_010',
      't078_011',
    });
    expect(meshCollections['t077'], transitIds);
    expect(meshCollections['t078'], motionIds);
    expect(meshCollections['t079'], vehicleIds);
    expect(meshCollections['t080'], trafficSignIds);
    expect(meshStudyTopicIds, containsAll(['t077', 't078', 't079', 't080']));
    final signatures = <String>{};
    for (final id in transportIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, transportFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(transportFaces('t077_unknown'), isEmpty);
    expect(hasMeshObject(_word('t077_unknown')), isFalse);
  });
  test(
    'Each transport action changes finite geometry and clamps invalid phases',
    () {
      for (final id in transportActionIds) {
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
          _signature(transportActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(
          _signature(transportActionFaces(id, 2)),
          _signature(frames.last),
        );
        expect(
          _signature(transportActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(transportActionFaces('t077_unknown', .5), isEmpty);
    },
  );
  test('Contextual transport scenes remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t077', 't078', 't079', 't080'],
        },
      ],
      'topics': [
        for (final topic in ['t077', 't078', 't079', 't080'])
          {
            'id': topic,
            'unit': 'u',
            'title': topic,
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in transportIds.where(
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
    expect(approvals.ids.intersection(transportIds), isEmpty);
  });
  testWidgets('Transport previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in transportIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasTransportAction(id)) continue;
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
