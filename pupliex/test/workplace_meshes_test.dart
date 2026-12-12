import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => workplaceActionIds.contains(id) ? 'action' : 'word';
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
  test('All 72 Workplace IDs have distinct registered cached geometry', () {
    expect(workplaceIds, {
      't107_01',
      't107_02',
      't107_03',
      't107_04',
      't107_05',
      't107_06',
      't107_07',
      't107_08',
      't107_09',
      't107_011',
      't107_012',
      't107_013',
      't107_014',
      't107_0A',
      't107_0B',
      't107_0C',
      't107_0D',
      't107_0E',
      't107_0F',
      't107_115',
      't107_116',
      't107_117',
      't107_118',
      't107_119',
      't107_120',
      't107_121',
      't107_122',
      't107_123',
      't107_124',
      't107_125',
      't107_126',
      't107_127',
      't107_128',
      't107_129',
      't107_130',
      't107_131',
      't107_132',
      't107_133',
      't107_134',
      't107_135',
      't107_136',
      't107_137',
      't107_138',
      't107_139',
      't107_140',
      't107_141',
      't107_142',
      't107_143',
      't107_144',
      't107_145',
      't108_01',
      't108_02',
      't108_03',
      't108_04',
      't108_05',
      't108_06',
      't108_07',
      't108_08',
      't108_09',
      't108_010',
      't108_011',
      't108_012',
      't108_013',
      't108_014',
      't108_015',
      't108_016',
      't108_017',
      't108_018',
      't108_019',
      't108_020',
      't108_021',
      't108_022',
    });
    expect(workplaceActionIds, {
      't107_0A',
      't107_0B',
      't107_0C',
      't107_0D',
      't107_0E',
      't107_0F',
    });
    expect(meshCollections['t107'], officeIds);
    expect(meshCollections['t108'], computerIds);
    expect(meshStudyTopicIds, containsAll(['t107', 't108']));
    final signatures = <String>{};
    for (final id in workplaceIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, workplaceFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(workplaceFaces('t107_unknown'), isEmpty);
    expect(hasMeshObject(_word('t107_unknown')), isFalse);
  });
  test(
    'Each workplace action changes finite geometry and clamps invalid phases',
    () {
      for (final id in workplaceActionIds) {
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
          _signature(workplaceActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(
          _signature(workplaceActionFaces(id, 2)),
          _signature(frames.last),
        );
        expect(
          _signature(workplaceActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(workplaceActionFaces('t107_unknown', .5), isEmpty);
    },
  );
  test('Contextual workplace scenes remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t107', 't108'],
        },
      ],
      'topics': [
        for (final topic in ['t107', 't108'])
          {
            'id': topic,
            'unit': 'u',
            'title': topic,
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in workplaceIds.where(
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
    expect(approvals.ids.intersection(workplaceIds), isEmpty);
  });
  testWidgets('Workplace previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in workplaceIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasWorkplaceAction(id)) continue;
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
