import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String _kind(String id) => 'action';
Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: _kind(id),
  page: 0,
  topicId: 't034',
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
  test('All twelve Housework IDs have distinct registered cached geometry', () {
    expect(houseworkIds, {
      't034_0A',
      't034_0B',
      't034_0C',
      't034_0D',
      't034_0E',
      't034_0F',
      't034_0G',
      't034_0H',
      't034_0I',
      't034_0J',
      't034_0K',
      't034_0L',
    });
    expect(meshCollections['t034'], houseworkIds);
    expect(meshStudyTopicIds, contains('t034'));
    final signatures = <String>{};
    for (final id in houseworkIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(_finite(faces, id), isTrue, reason: id);
      expect(identical(faces, houseworkFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(houseworkFaces('t034_unknown'), isEmpty);
    expect(hasMeshObject(_word('t034_unknown')), isFalse);
  });
  test(
    'Each housework action changes finite geometry and clamps invalid phases',
    () {
      for (final id in houseworkIds) {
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
          _signature(houseworkActionFaces(id, -1)),
          _signature(frames.first),
        );
        expect(
          _signature(houseworkActionFaces(id, 2)),
          _signature(frames.last),
        );
        expect(
          _signature(houseworkActionFaces(id, double.nan)),
          _signature(frames.first),
        );
      }
      expect(houseworkActionFaces('t034_unknown', .5), isEmpty);
    },
  );
  test('Contextual housework scenes remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t034'],
        },
      ],
      'topics': [
        {
          'id': 't034',
          'unit': 'u',
          'title': 'Housework',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in houseworkIds)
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
    expect(approvals.ids.intersection(houseworkIds), isEmpty);
  });
  testWidgets('Housework previews and sampled action phases paint', (t) async {
    Future<void> paint(Widget child) async {
      final frame = SizedBox.square(dimension: 180, child: child);
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull);
    }

    for (final id in houseworkIds) {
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
