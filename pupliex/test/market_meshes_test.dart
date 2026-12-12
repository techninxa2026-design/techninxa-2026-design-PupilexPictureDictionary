import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/routine_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't041');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Market inventory is exact and geometry is finite, distinct and cached',
    () {
      expect(marketMeshIds, {
        't041_01',
        't041_02',
        't041_03',
        't041_04',
        't041_05',
        't041_06',
        't041_07',
        't041_08',
        't041_09',
        't041_010',
        't041_011',
        't041_024',
        't041_025',
        't041_028',
        't041_029',
        't041_032',
        't041_033',
        't041_036',
        't041_037',
        't041_112',
        't041_113',
        't041_114',
        't041_115',
        't041_116',
        't041_117',
        't041_118',
        't041_119',
        't041_120',
        't041_121',
        't041_122',
        't041_123',
        't041_140',
        't041_141',
        't041_144',
        't041_145',
        't041_148',
        't041_149',
        't041_152',
        't041_153',
      });
      expect(meshCollections['t041'], marketMeshIds);
      expect(meshStudyTopicIds, contains('t041'));
      final signatures = <String>{};
      for (final id in marketMeshIds) {
        final w = _word(id), faces = marketMeshFaces(id);
        expect(hasMeshObject(w), isTrue, reason: id);
        expect(identical(faces, objectFaces(w)), isTrue, reason: id);
        expect(faces.length, greaterThan(20), reason: id);
        expect(
          faces.every(
            (f) =>
                f.wordId == id &&
                f.vertices.length >= 3 &&
                f.vertices.every(
                  (v) => v.x.isFinite && v.y.isFinite && v.z.isFinite,
                ),
          ),
          isTrue,
          reason: id,
        );
        expect(
          signatures.add(
            faces
                .map(
                  (f) =>
                      f.color.toARGB32().toString() +
                      f.vertices
                          .map((v) => [v.x, v.y, v.z].join(','))
                          .join(';'),
                )
                .join('|'),
          ),
          isTrue,
          reason: id,
        );
      }
      expect(marketMeshFaces('t041_unknown'), isEmpty);
      expect(hasMeshObject(_word('t041_unknown')), isFalse);
    },
  );
  test('Market models are study only pending visual acceptance', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t041'],
        },
      ],
      'topics': [
        {
          'id': 't041',
          'unit': 'u',
          'title': 'Market',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in marketMeshIds)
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
    expect(
      (await PictureApprovals.load(repo)).ids.intersection(marketMeshIds),
      isEmpty,
    );
    expect(marketStudyNote('t041_033'), contains('label'));
  });
  testWidgets('All 39 market models paint', (t) async {
    for (final id in marketMeshIds) {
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
