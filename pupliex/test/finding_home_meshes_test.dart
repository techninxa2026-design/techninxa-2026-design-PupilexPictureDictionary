import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => id == 't024_04' ? 'phrase' : 'action';
Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: _kind(id),
  page: 0,
  topicId: 't024',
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
  test(
    'All nine Finding a Home IDs have distinct registered cached geometry',
    () {
      expect(findingHomeIds, {
        't024_04',
        't024_0B',
        't024_0C',
        't024_0E',
        't024_0F',
        't024_0H',
        't024_0I',
        't024_0K',
        't024_0L',
      });
      expect(meshCollections['t024'], findingHomeIds);
      expect(meshStudyTopicIds, contains('t024'));
      final signatures = <String>{};
      for (final id in findingHomeIds) {
        final w = _word(id);
        expect(hasMeshObject(w), isTrue, reason: id);
        final faces = objectFaces(w);
        expect(_finite(faces, id), isTrue, reason: id);
        expect(identical(faces, findingHomeFaces(id)), isTrue, reason: id);
        expect(signatures.add(_signature(faces)), isTrue, reason: id);
      }
      expect(findingHomeFaces('t024_0A'), isEmpty);
      expect(hasMeshObject(_word('t024_0A')), isFalse);
    },
  );
  test(
    'Each housing action changes finite geometry and clamps invalid phases',
    () {
      for (final id in findingHomeIds) {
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
          _signature(findingHomeActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(
          _signature(findingHomeActionFaces(id, 2)),
          _signature(frames.last),
        );
        expect(
          _signature(findingHomeActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(findingHomeActionFaces('t024_0A', .5), isEmpty);
    },
  );
  test(
    'Contextual housing scenes remain excluded from automatic picture grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t024'],
          },
        ],
        'topics': [
          {
            'id': 't024',
            'unit': 'u',
            'title': 'Finding a Home',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in findingHomeIds)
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
      expect(approvals.ids.intersection(findingHomeIds), isEmpty);
    },
  );
  testWidgets('Finding a Home previews and sampled action phases paint', (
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

    for (final id in findingHomeIds) {
      final w = _word(id);
      await paint(MeshObjectPreview(word: w));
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
