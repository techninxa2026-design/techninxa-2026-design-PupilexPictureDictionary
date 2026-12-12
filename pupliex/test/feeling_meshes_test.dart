import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/feeling_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't021');
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
    )
    .join('|');
String _geometry(List<MeshFace> faces) => faces
    .map((f) => f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';'))
    .join('|');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All 24 contextual feeling models are registered, distinct, finite and cached', () {
    expect(feelingMeshIds, {
      't021_01',
      't021_04',
      't021_05',
      't021_06',
      't021_07',
      't021_08',
      't021_09',
      't021_010',
      't021_011',
      't021_013',
      't021_014',
      't021_015',
      't021_016',
      't021_017',
      't021_018',
      't021_019',
      't021_120',
      't021_121',
      't021_123',
      't021_124',
      't021_127',
      't021_128',
      't021_129',
      't021_131',
    });
    expect(meshCollections['t021'], feelingMeshIds);
    expect(meshStudyTopicIds, contains('t021'));
    final signatures = <String>{};
    for (final id in feelingMeshIds) {
      final word = _word(id);
      expect(hasMeshObject(word), isTrue, reason: id);
      final faces = objectFaces(word);
      expect(faces.length, greaterThan(100), reason: id);
      expect(
        faces.every((f) => f.wordId == id && f.vertices.length >= 3),
        isTrue,
        reason: id,
      );
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
        reason: id,
      );
      expect(identical(faces, feelingMeshFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(feelingMeshFaces('t021_unknown'), isEmpty);
    expect(hasMeshObject(_word('t021_unknown')), isFalse);
  });
  test('Related feelings differ in geometry and not merely in palette', () {
    for (final pair in [
      ('t021_01', 't021_04'),
      ('t021_05', 't021_06'),
      ('t021_07', 't021_08'),
      ('t021_011', 't021_013'),
      ('t021_014', 't021_015'),
      ('t021_018', 't021_121'),
      ('t021_127', 't021_128'),
      ('t021_124', 't021_131'),
    ]) {
      expect(
        _geometry(feelingMeshFaces(pair.$1)),
        isNot(_geometry(feelingMeshFaces(pair.$2))),
        reason: pair.toString(),
      );
    }
  });
  test(
    'Unreviewed emotional interpretations cannot become graded image answers',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t021'],
          },
        ],
        'topics': [
          {
            'id': 't021',
            'unit': 'u',
            'title': 'Feelings',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in feelingMeshIds)
                {
                  'id': id,
                  'label': '',
                  'text': id,
                  'kind': 'word',
                  'page': 0,
                  'hx': .5,
                  'hy': .5,
                },
            ],
          },
        ],
      });
      final approvals = await PictureApprovals.load(repo);
      expect(approvals.ids.intersection(feelingMeshIds), isEmpty);
    },
  );
  testWidgets('All feeling study scenes paint at thumbnail size', (t) async {
    for (final id in feelingMeshIds) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 180,
                child: MeshObjectPreview(word: _word(id)),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
    }
  });
}
