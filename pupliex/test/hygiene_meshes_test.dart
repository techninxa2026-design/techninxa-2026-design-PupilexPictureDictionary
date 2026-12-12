import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/anatomy_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => hygieneActionIds.contains(id) ? 'action' : 'word';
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
  test('All 40 Hygiene IDs have distinct registered cached geometry', () {
    expect(hygieneIds, {
      't057_01',
      't057_02',
      't057_03',
      't057_04',
      't057_05',
      't057_06',
      't057_07',
      't057_08',
      't057_09',
      't057_010',
      't057_012',
      't057_013',
      't057_015',
      't057_016',
      't057_018',
      't057_019',
      't057_120',
      't057_121',
      't057_122',
      't057_123',
      't057_124',
      't057_125',
      't057_126',
      't057_127',
      't057_128',
      't057_129',
      't057_130',
      't057_131',
      't057_132',
      't057_133',
      't057_134',
      't057_135',
      't057_136',
      't057_137',
      't057_138',
      't057_139',
      't057_140',
      't057_0G',
      't057_1K',
      't057_1L',
    });
    expect(hygieneActionIds, {'t057_0G', 't057_1K', 't057_1L'});
    expect(meshCollections['t057'], hygieneIds);
    expect(meshStudyTopicIds, containsAll(['t057']));
    final signatures = <String>{};
    for (final id in hygieneIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, hygieneFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(hygieneFaces('t057_unknown'), isEmpty);
    expect(hasMeshObject(_word('t057_unknown')), isFalse);
  });
  test(
    'Each hygiene action changes finite geometry and clamps invalid phases',
    () {
      for (final id in hygieneActionIds) {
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
          _signature(hygieneActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(_signature(hygieneActionFaces(id, 2)), _signature(frames.last));
        expect(
          _signature(hygieneActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(hygieneActionFaces('t057_unknown', .5), isEmpty);
    },
  );
  test(
    'Contextual hygiene scenes remain excluded from automatic picture grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t057'],
          },
        ],
        'topics': [
          for (final topic in ['t057'])
            {
              'id': topic,
              'unit': 'u',
              'title': topic,
              'emoji': '',
              'pages': [
                {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
              ],
              'words': [
                for (final id in hygieneIds.where(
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
      expect(approvals.ids.intersection(hygieneIds), isEmpty);
    },
  );
  testWidgets('Hygiene previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in hygieneIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasHygieneAction(id)) continue;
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
