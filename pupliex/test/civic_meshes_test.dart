import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => civicActionIds.contains(id) ? 'action' : 'word';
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
  test('All 51 Civic IDs have distinct registered cached geometry', () {
    expect(civicIds, {
      't070_01',
      't070_02',
      't070_03',
      't070_04',
      't070_05',
      't070_06',
      't070_07',
      't070_08',
      't070_09',
      't070_010',
      't070_011',
      't070_012',
      't070_013',
      't070_014',
      't070_015',
      't071_01',
      't071_02',
      't071_03',
      't071_04',
      't071_05',
      't071_06',
      't071_08',
      't071_09',
      't071_0A',
      't071_0B',
      't071_0C',
      't071_0D',
      't071_0E',
      't071_0F',
      't072_01',
      't072_02',
      't072_03',
      't072_04',
      't072_05',
      't072_06',
      't072_07',
      't072_08',
      't072_09',
      't072_010',
      't072_011',
      't072_012',
      't072_013',
      't072_014',
      't072_015',
      't072_016',
      't072_017',
      't072_018',
      't072_019',
      't072_020',
      't072_021',
      't072_022',
    });
    expect(civicActionIds, {
      't071_0A',
      't071_0B',
      't071_0C',
      't071_0D',
      't071_0E',
      't071_0F',
    });
    expect(meshCollections['t070'], mailIds);
    expect(meshCollections['t071'], bankIds);
    expect(meshCollections['t072'], libraryIds);
    expect(meshStudyTopicIds, containsAll(['t070', 't071', 't072']));
    final signatures = <String>{};
    for (final id in civicIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, civicFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(civicFaces('t070_unknown'), isEmpty);
    expect(hasMeshObject(_word('t070_unknown')), isFalse);
  });
  test(
    'Each civic action changes finite geometry and clamps invalid phases',
    () {
      for (final id in civicActionIds) {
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
        expect(_signature(civicActionFaces(id, -1)), _signature(frames.first));
        expect(_signature(civicActionFaces(id, 2)), _signature(frames.last));
        expect(
          _signature(civicActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(civicActionFaces('t070_unknown', .5), isEmpty);
    },
  );
  test(
    'Contextual civic scenes remain excluded from automatic picture grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t070', 't071', 't072'],
          },
        ],
        'topics': [
          for (final topic in ['t070', 't071', 't072'])
            {
              'id': topic,
              'unit': 'u',
              'title': topic,
              'emoji': '',
              'pages': [
                {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
              ],
              'words': [
                for (final id in civicIds.where(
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
      expect(approvals.ids.intersection(civicIds), isEmpty);
    },
  );
  testWidgets('Civic previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in civicIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasCivicAction(id)) continue;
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
