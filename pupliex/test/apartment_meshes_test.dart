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
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't025');
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';')}',
    )
    .join('|');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All 35 actual Apartments entries have distinct finite cached study geometry', () {
    expect(apartmentMeshIds, {
      't025_01',
      't025_02',
      't025_03',
      't025_04',
      't025_05',
      't025_06',
      't025_07',
      't025_09',
      't025_010',
      't025_011',
      't025_012',
      't025_013',
      't025_014',
      't025_015',
      for (var i = 16; i <= 36; i++) 't025_1$i',
    });
    expect(meshCollections['t025'], apartmentMeshIds);
    expect(meshStudyTopicIds, contains('t025'));
    final signatures = <String>{};
    for (final id in apartmentMeshIds) {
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
      expect(identical(faces, apartmentMeshFaces(id)), isTrue, reason: id);
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(apartmentMeshFaces('t025_08'), isEmpty);
    expect(hasMeshObject(_word('t025_08')), isFalse);
  });
  test('Floor highlights ascend in order and role examples have explicit study context', () {
    double highlightTop(String id) =>
        apartmentMeshFaces(id)
            .where((f) => f.color.toARGB32() == 0xffd5a64c)
            .expand((f) => f.vertices)
            .map((v) => v.z)
            .reduce((a, b) => a > b ? a : b);
    for (var i = 1; i < 4; i++) {
      expect(
        highlightTop('t025_0${i + 1}'),
        greaterThan(highlightTop('t025_0$i')),
      );
    }
    for (final id in [
      't025_01',
      't025_02',
      't025_03',
      't025_04',
      't025_010',
      't025_012',
      't025_122',
      't025_132',
      't025_133',
      't025_126',
      't025_135',
    ]) {
      expect(apartmentStudyNote(id), isNotNull, reason: id);
    }
    expect(apartmentStudyNote('t025_08'), isNull);
  });
  test('Apartments contextual examples remain excluded from automatic picture grading', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t025'],
        },
      ],
      'topics': [
        {
          'id': 't025',
          'unit': 'u',
          'title': 'Apartments',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in apartmentMeshIds)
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
    expect(approvals.ids.intersection(apartmentMeshIds), isEmpty);
  });
  testWidgets('All Apartments study thumbnails paint without exceptions', (
    t,
  ) async {
    for (final id in apartmentMeshIds) {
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
