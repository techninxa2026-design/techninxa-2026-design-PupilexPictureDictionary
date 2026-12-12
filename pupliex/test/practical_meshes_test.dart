import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => practicalActionIds.contains(id) ? 'action' : 'word';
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
  test('All 73 Practical IDs have distinct registered cached geometry', () {
    expect(practicalIds, {
      't081_01',
      't081_02',
      't081_03',
      't081_04',
      't081_05',
      't081_06',
      't081_07',
      't081_010',
      't081_011',
      't081_012',
      't081_013',
      't081_014',
      't081_015',
      't081_016',
      't081_019',
      't081_020',
      't081_021',
      't081_022',
      't081_023',
      't081_024',
      't081_025',
      't081_028',
      't081_029',
      't081_030',
      't081_031',
      't081_032',
      't081_033',
      't081_134',
      't081_135',
      't081_136',
      't081_137',
      't081_143',
      't081_144',
      't081_145',
      't081_146',
      't081_148',
      't081_149',
      't081_152',
      't081_153',
      't081_154',
      't081_155',
      't081_156',
      't081_157',
      't081_158',
      't069_01',
      't069_02',
      't069_03',
      't069_04',
      't069_05',
      't069_06',
      't069_0A',
      't069_0B',
      't069_0C',
      't069_0D',
      't069_0E',
      't069_0F',
      't069_0G',
      't069_0H',
      't069_17',
      't069_18',
      't069_19',
      't069_110',
      't069_112',
      't069_113',
      't069_118',
      't069_119',
      't069_120',
      't069_121',
      't069_122',
      't069_126',
      't069_127',
      't069_128',
      't069_129',
    });
    expect(practicalActionIds, {
      't069_0A',
      't069_0B',
      't069_0C',
      't069_0D',
      't069_0E',
      't069_0F',
      't069_0G',
      't069_0H',
    });
    expect(meshCollections['t081'], carPartIds);
    expect(meshCollections['t069'], childcareIds);
    expect(meshStudyTopicIds, containsAll(['t081', 't069']));
    final signatures = <String>{};
    for (final id in practicalIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, practicalFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(practicalFaces('t081_unknown'), isEmpty);
    expect(hasMeshObject(_word('t081_unknown')), isFalse);
  });
  test(
    'Each practical action changes finite geometry and clamps invalid phases',
    () {
      for (final id in practicalActionIds) {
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
          _signature(practicalActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(
          _signature(practicalActionFaces(id, 2)),
          _signature(frames.last),
        );
        expect(
          _signature(practicalActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(practicalActionFaces('t081_unknown', .5), isEmpty);
    },
  );
  test('Contextual practical scenes remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t081', 't069'],
        },
      ],
      'topics': [
        for (final topic in ['t081', 't069'])
          {
            'id': topic,
            'unit': 'u',
            'title': topic,
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in practicalIds.where(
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
    expect(approvals.ids.intersection(practicalIds), isEmpty);
  });
  testWidgets('Practical previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in practicalIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasPracticalAction(id)) continue;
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
