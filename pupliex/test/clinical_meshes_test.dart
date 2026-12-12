import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/anatomy_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => clinicalActionIds.contains(id) ? 'action' : 'word';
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
  test('All 56 Clinical IDs have distinct registered cached geometry', () {
    expect(clinicalIds, {
      't061_0A',
      't061_0B',
      't061_0C',
      't061_0D',
      't061_0E',
      't061_0F',
      't061_0G',
      't061_0H',
      't061_0J',
      't061_0K',
      't061_0L',
      't062_01',
      't062_02',
      't062_03',
      't062_04',
      't062_05',
      't062_06',
      't062_07',
      't062_08',
      't062_09',
      't062_010',
      't062_011',
      't062_012',
      't062_013',
      't062_014',
      't062_015',
      't062_016',
      't062_017',
      't062_018',
      't063_01',
      't063_02',
      't063_03',
      't063_04',
      't063_05',
      't063_06',
      't063_07',
      't063_08',
      't063_09',
      't063_010',
      't063_011',
      't063_012',
      't063_013',
      't063_014',
      't063_015',
      't063_016',
      't063_019',
      't063_022',
      't064_0A',
      't064_0C',
      't064_0D',
      't064_0E',
      't064_0F',
      't064_0G',
      't064_0H',
      't064_0J',
      't064_0K',
    });
    expect(clinicalActionIds, {
      't061_0A',
      't061_0B',
      't061_0C',
      't061_0D',
      't061_0E',
      't061_0F',
      't061_0G',
      't061_0H',
      't061_0J',
      't061_0K',
      't061_0L',
      't064_0A',
      't064_0C',
      't064_0D',
      't064_0E',
      't064_0F',
      't064_0G',
      't064_0H',
      't064_0J',
      't064_0K',
    });
    expect(meshCollections['t061'], emergencyIds);
    expect(meshCollections['t062'], firstAidIds);
    expect(meshCollections['t063'], clinicIds);
    expect(meshCollections['t064'], examIds);
    expect(meshStudyTopicIds, containsAll(['t061', 't062', 't063', 't064']));
    final signatures = <String>{};
    for (final id in clinicalIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, clinicalFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(clinicalFaces('t061_unknown'), isEmpty);
    expect(hasMeshObject(_word('t061_unknown')), isFalse);
  });
  test(
    'Each clinical action changes finite geometry and clamps invalid phases',
    () {
      for (final id in clinicalActionIds) {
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
          _signature(clinicalActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(_signature(clinicalActionFaces(id, 2)), _signature(frames.last));
        expect(
          _signature(clinicalActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(clinicalActionFaces('t061_unknown', .5), isEmpty);
    },
  );
  test(
    'Contextual clinical scenes remain excluded from automatic picture grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t061', 't062', 't063', 't064'],
          },
        ],
        'topics': [
          for (final topic in ['t061', 't062', 't063', 't064'])
            {
              'id': topic,
              'unit': 'u',
              'title': topic,
              'emoji': '',
              'pages': [
                {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
              ],
              'words': [
                for (final id in clinicalIds.where(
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
      expect(approvals.ids.intersection(clinicalIds), isEmpty);
    },
  );
  testWidgets('Clinical previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in clinicalIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
      if (!hasClinicalAction(id)) continue;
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
