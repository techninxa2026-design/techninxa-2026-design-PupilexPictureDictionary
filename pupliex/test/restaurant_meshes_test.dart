import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => restaurantActionIds.contains(id) ? 'action' : 'word';
Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: _kind(id),
  page: 0,
  topicId: 't048',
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
  test('All 37 Restaurant IDs have distinct registered cached geometry', () {
    expect(restaurantIds, {
      't048_01',
      't048_02',
      't048_03',
      't048_05',
      't048_0A',
      't048_0B',
      't048_0C',
      't048_0D',
      't048_0E',
      't048_0G',
      't048_0H',
      't048_0J',
      't048_0L',
      't048_16',
      't048_17',
      't048_18',
      't048_19',
      't048_110',
      't048_111',
      't048_112',
      't048_113',
      't048_114',
      't048_115',
      't048_116',
      't048_117',
      't048_118',
      't048_119',
      't048_120',
      't048_121',
      't048_122',
      't048_123',
      't048_124',
      't048_125',
      't048_126',
      't048_127',
      't048_128',
      't048_129',
    });
    expect(restaurantActionIds, {
      't048_0A',
      't048_0B',
      't048_0C',
      't048_0D',
      't048_0E',
      't048_0G',
      't048_0H',
      't048_0J',
      't048_0L',
    });
    expect(meshCollections['t048'], restaurantIds);
    expect(meshStudyTopicIds, contains('t048'));
    final signatures = <String>{};
    for (final id in restaurantIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, restaurantFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(restaurantFaces('t048_unknown'), isEmpty);
    expect(hasMeshObject(_word('t048_unknown')), isFalse);
  });
  test(
    'Each restaurant action changes finite geometry and clamps invalid phases',
    () {
      for (final id in restaurantActionIds) {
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
          _signature(restaurantActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(
          _signature(restaurantActionFaces(id, 2)),
          _signature(frames.last),
        );
        expect(
          _signature(restaurantActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(restaurantActionFaces('t048_unknown', .5), isEmpty);
    },
  );
  test('Contextual restaurant scenes remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t048'],
        },
      ],
      'topics': [
        {
          'id': 't048',
          'unit': 'u',
          'title': 'Restaurant',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in restaurantIds)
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
    expect(approvals.ids.intersection(restaurantIds), isEmpty);
  });
  testWidgets('Restaurant previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in restaurantIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasRestaurantAction(id)) continue;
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
