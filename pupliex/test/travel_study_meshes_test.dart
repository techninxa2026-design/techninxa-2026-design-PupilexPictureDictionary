import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => ['t083_0D', 't083_0J', 't083_0K'].contains(id)
    ? 'phrase'
    : travelActionIds.contains(id)
    ? 'action'
    : 'word';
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
  test('All 51 Travel study IDs have distinct registered cached geometry', () {
    expect(travelStudyIds, {
      't082_01',
      't082_02',
      't082_03',
      't082_04',
      't082_05',
      't082_06',
      't082_09',
      't082_010',
      't082_011',
      't082_012',
      't082_013',
      't082_014',
      't082_017',
      't082_018',
      't082_019',
      't082_020',
      't082_021',
      't082_022',
      't083_0B',
      't083_0C',
      't083_0D',
      't083_0E',
      't083_0G',
      't083_0H',
      't083_0I',
      't083_0J',
      't083_0K',
      't083_0L',
      't091_01',
      't091_02',
      't091_03',
      't091_04',
      't091_05',
      't091_08',
      't091_09',
      't091_010',
      't091_013',
      't091_014',
      't091_015',
      't091_018',
      't091_019',
      't091_020',
      't084_01',
      't084_02',
      't084_03',
      't084_04',
      't084_05',
      't084_06',
      't084_07',
      't084_08',
      't084_09',
    });
    expect(travelActionIds, {
      't083_0B',
      't083_0C',
      't083_0D',
      't083_0E',
      't083_0G',
      't083_0H',
      't083_0I',
      't083_0J',
      't083_0K',
      't083_0L',
    });
    expect(meshCollections['t082'], airportIds);
    expect(meshCollections['t083'], planeTripIds);
    expect(meshCollections['t091'], musicStudyIds);
    expect(meshCollections['t084'], schoolTypeIds);
    expect(meshStudyTopicIds, containsAll(['t082', 't083', 't091', 't084']));
    final signatures = <String>{};
    for (final id in travelStudyIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, travelStudyFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(travelStudyFaces('t082_unknown'), isEmpty);
    expect(hasMeshObject(_word('t082_unknown')), isFalse);
  });
  test('Each travel study action changes finite geometry and clamps invalid phases', () {
    for (final id in travelActionIds) {
      expect(hasContextAction(id), isTrue, reason: id);
      expect(meshActionLabel(id), 'Play action');
      final frames = [
        for (final p in [0.0, .25, .5, .75, 1.0]) contextActionFaces(id, p),
      ];
      expect(frames.every((f) => _finite(f, id)), isTrue, reason: id);
      expect(frames.map(_signature).toSet().length, greaterThan(1), reason: id);
      expect(_signature(travelActionFaces(id, -1)), _signature(frames.first));
      expect(_signature(travelActionFaces(id, 2)), _signature(frames.last));
      expect(
        _signature(travelActionFaces(id, double.nan)),
        _signature(frames.first),
      );
    }
    expect(travelActionFaces('t082_unknown', .5), isEmpty);
  });
  test('Contextual travel study scenes remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t082', 't083', 't091', 't084'],
        },
      ],
      'topics': [
        for (final topic in ['t082', 't083', 't091', 't084'])
          {
            'id': topic,
            'unit': 'u',
            'title': topic,
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in travelStudyIds.where(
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
    expect(approvals.ids.intersection(travelStudyIds), isEmpty);
  });
  testWidgets('Travel study previews and sampled action phases paint', (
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

    for (final id in travelStudyIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasTravelAction(id)) continue;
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
