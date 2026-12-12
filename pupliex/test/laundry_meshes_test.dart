import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => laundryActionIds.contains(id) ? 'action' : 'word';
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
  test('All 28 Laundry IDs have distinct registered cached geometry', () {
    expect(laundryIds, {
      't054_01',
      't054_02',
      't054_03',
      't054_04',
      't054_05',
      't054_06',
      't054_07',
      't054_08',
      't054_09',
      't054_010',
      't054_011',
      't054_012',
      't054_013',
      't054_014',
      't054_015',
      't054_016',
      't054_017',
      't054_018',
      't054_019',
      't054_020',
      't054_0A',
      't054_0B',
      't054_0C',
      't054_0D',
      't054_0E',
      't054_0F',
      't054_0G',
      't054_0H',
    });
    expect(laundryActionIds, {
      't054_0A',
      't054_0B',
      't054_0C',
      't054_0D',
      't054_0E',
      't054_0F',
      't054_0G',
      't054_0H',
    });
    expect(meshCollections['t054'], laundryIds);
    expect(meshStudyTopicIds, containsAll(['t054']));
    final signatures = <String>{};
    for (final id in laundryIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, laundryFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(laundryFaces('t054_unknown'), isEmpty);
    expect(hasMeshObject(_word('t054_unknown')), isFalse);
  });
  test(
    'Each laundry action changes finite geometry and clamps invalid phases',
    () {
      for (final id in laundryActionIds) {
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
          _signature(laundryActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(_signature(laundryActionFaces(id, 2)), _signature(frames.last));
        expect(
          _signature(laundryActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(laundryActionFaces('t054_unknown', .5), isEmpty);
    },
  );
  test(
    'Contextual laundry scenes remain excluded from automatic picture grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t054'],
          },
        ],
        'topics': [
          for (final topic in ['t054'])
            {
              'id': topic,
              'unit': 'u',
              'title': topic,
              'emoji': '',
              'pages': [
                {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
              ],
              'words': [
                for (final id in laundryIds.where(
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
      expect(approvals.ids.intersection(laundryIds), isEmpty);
    },
  );
  testWidgets('Laundry previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in laundryIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasLaundryAction(id)) continue;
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
