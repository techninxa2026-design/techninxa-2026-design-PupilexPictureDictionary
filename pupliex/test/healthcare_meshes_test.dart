import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/anatomy_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => healthcareActionIds.contains(id) ? 'action' : 'word';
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
  test('All 40 Healthcare IDs have distinct registered cached geometry', () {
    expect(healthcareIds, {
      't060_01',
      't060_02',
      't060_03',
      't060_04',
      't060_05',
      't060_06',
      't060_07',
      't060_08',
      't060_09',
      't060_010',
      't060_011',
      't060_012',
      't060_013',
      't060_014',
      't060_015',
      't060_116',
      't060_117',
      't060_118',
      't060_119',
      't060_120',
      't060_121',
      't060_122',
      't060_123',
      't060_124',
      't060_125',
      't060_126',
      't060_127',
      't060_128',
      't060_129',
      't060_130',
      't060_131',
      't060_133',
      't060_135',
      't060_136',
      't060_0A',
      't060_0B',
      't060_0C',
      't060_0D',
      't060_0E',
      't060_0F',
    });
    expect(healthcareActionIds, {
      't060_0A',
      't060_0B',
      't060_0C',
      't060_0D',
      't060_0E',
      't060_0F',
    });
    expect(meshCollections['t060'], healthcareIds);
    expect(meshStudyTopicIds, containsAll(['t060']));
    final signatures = <String>{};
    for (final id in healthcareIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, healthcareFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(healthcareFaces('t060_unknown'), isEmpty);
    expect(hasMeshObject(_word('t060_unknown')), isFalse);
  });
  test(
    'Each healthcare action changes finite geometry and clamps invalid phases',
    () {
      for (final id in healthcareActionIds) {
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
          _signature(healthcareActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(
          _signature(healthcareActionFaces(id, 2)),
          _signature(frames.last),
        );
        expect(
          _signature(healthcareActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(healthcareActionFaces('t060_unknown', .5), isEmpty);
    },
  );
  test('Contextual healthcare scenes remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t060'],
        },
      ],
      'topics': [
        for (final topic in ['t060'])
          {
            'id': topic,
            'unit': 'u',
            'title': topic,
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in healthcareIds.where(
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
    expect(approvals.ids.intersection(healthcareIds), isEmpty);
  });
  testWidgets('Healthcare previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in healthcareIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasHealthcareAction(id)) continue;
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
