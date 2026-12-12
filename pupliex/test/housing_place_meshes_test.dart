import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/housing_place_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't023');
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';')}',
    )
    .join('|');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All thirteen Housing places have distinct registered finite cached geometry', () {
    expect(housingPlaceIds, {for (var i = 1; i <= 13; i++) 't023_0$i'});
    expect(meshCollections['t023'], housingPlaceIds);
    expect(meshStudyTopicIds, contains('t023'));
    final signatures = <String>{};
    for (final id in housingPlaceIds) {
      final w = _word(id);
      expect(hasMeshObject(w), isTrue, reason: id);
      final faces = objectFaces(w);
      expect(faces.length, greaterThan(20), reason: id);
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
      expect(identical(faces, housingPlaceFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(housingPlaceFaces('t023_014'), isEmpty);
    expect(hasMeshObject(_word('t023_014')), isFalse);
  });
  test('City buildings are taller than suburban houses and contextual places carry study notes', () {
    double top(String id) =>
        housingPlaceFaces(id)
            .expand((f) => f.vertices)
            .map((v) => v.z)
            .reduce((a, b) => a > b ? a : b);
    expect(top('t023_01'), greaterThan(top('t023_02')));
    for (final id in [
      't023_09',
      't023_010',
      't023_011',
      't023_012',
      't023_013',
    ]) {
      expect(housingPlaceNote(id), isNotNull, reason: id);
    }
    expect(housingPlaceNote('t023_014'), isNull);
  });
  test(
    'Housing places do not automatically become graded picture answers',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t023'],
          },
        ],
        'topics': [
          {
            'id': 't023',
            'unit': 'u',
            'title': 'Housing',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in housingPlaceIds)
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
      expect(approvals.ids.intersection(housingPlaceIds), isEmpty);
    },
  );
  testWidgets('All Housing place thumbnails paint without exception', (
    t,
  ) async {
    for (final id in housingPlaceIds) {
      final frame = SizedBox.square(
        dimension: 180,
        child: MeshObjectPreview(word: _word(id)),
      );
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: frame)),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
    }
  });
}
