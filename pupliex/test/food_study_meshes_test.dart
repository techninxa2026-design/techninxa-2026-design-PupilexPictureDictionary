import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => foodStudyActionIds.contains(id) ? 'action' : 'word';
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
  test('All 26 Food Study IDs have distinct registered cached geometry', () {
    expect(kitchenMeasureIds, {
      't043_01',
      't043_02',
      't043_03',
      't043_04',
      't043_05',
      't043_06',
      't043_07',
      't043_08',
      't043_09',
      't043_010',
      't043_011',
      't043_012',
      't043_030',
      't043_0A',
    });
    expect(foodPrepIds, {
      't044_045',
      't044_0A',
      't044_0B',
      't044_0C',
      't044_0D',
      't044_0E',
      't044_0F',
      't044_0G',
      't044_0H',
      't044_0I',
      't044_0J',
      't044_0K',
    });
    expect(foodStudyIds.length, 26);
    expect(foodStudyActionIds, {
      't043_0A',
      't044_0A',
      't044_0B',
      't044_0C',
      't044_0D',
      't044_0E',
      't044_0F',
      't044_0G',
      't044_0H',
      't044_0I',
      't044_0J',
      't044_0K',
    });
    expect(meshCollections['t043'], kitchenMeasureIds);
    expect(meshCollections['t044'], foodPrepIds);
    expect(meshStudyTopicIds, containsAll(['t043', 't044']));
    final signatures = <String>{};
    for (final id in foodStudyIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, foodStudyFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(foodStudyFaces('t044_unknown'), isEmpty);
    expect(hasMeshObject(_word('t044_unknown')), isFalse);
  });
  test(
    'Each food study action changes finite geometry and clamps invalid phases',
    () {
      for (final id in foodStudyActionIds) {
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
          _signature(foodStudyActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(
          _signature(foodStudyActionFaces(id, 2)),
          _signature(frames.last),
        );
        expect(
          _signature(foodStudyActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(foodStudyActionFaces('t044_unknown', .5), isEmpty);
    },
  );
  test('Contextual food study scenes remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t043', 't044'],
        },
      ],
      'topics': [
        for (final topic in ['t043', 't044'])
          {
            'id': topic,
            'unit': 'u',
            'title': topic,
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in foodStudyIds.where(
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
    expect(approvals.ids.intersection(foodStudyIds), isEmpty);
  });
  testWidgets('Food Study previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in foodStudyIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasFoodStudyAction(id)) continue;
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
