import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/anatomy_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't056');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Anatomy inventory is exact and geometry is finite, distinct and cached',
    () {
      expect(anatomyIds, {
        't056_01',
        't056_02',
        't056_03',
        't056_04',
        't056_05',
        't056_06',
        't056_07',
        't056_08',
        't056_09',
        't056_010',
        't056_011',
        't056_012',
        't056_013',
        't056_014',
        't056_015',
        't056_016',
        't056_017',
        't056_018',
        't056_019',
        't056_020',
        't056_023',
        't056_024',
        't056_025',
        't056_027',
        't056_028',
        't056_029',
        't056_032',
        't056_033',
        't056_034',
        't056_135',
        't056_136',
        't056_137',
        't056_138',
        't056_139',
        't056_140',
        't056_141',
        't056_142',
        't056_143',
        't056_144',
        't056_145',
        't056_146',
        't056_147',
        't056_148',
        't056_149',
        't056_150',
        't056_151',
        't056_152',
        't056_153',
        't056_154',
        't056_155',
        't056_160',
        't056_161',
        't056_164',
      });
      expect(meshCollections['t056'], anatomyIds);
      expect(meshStudyTopicIds, contains('t056'));
      final signatures = <String>{};
      for (final id in anatomyIds) {
        final w = _word(id), faces = anatomyFaces(id);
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
      expect(anatomyFaces('t056_unknown'), isEmpty);
      expect(hasMeshObject(_word('t056_unknown')), isFalse);
    },
  );
  test('Anatomy models are study only pending visual acceptance', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t056'],
        },
      ],
      'topics': [
        {
          'id': 't056',
          'unit': 'u',
          'title': 'Anatomy',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in anatomyIds)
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
      (await PictureApprovals.load(repo)).ids.intersection(anatomyIds),
      isEmpty,
    );
    expect(anatomyStudyNote('t056_033'), contains('not a clinical'));
  });
  testWidgets('All 53 anatomy models paint', (t) async {
    for (final id in anatomyIds) {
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
