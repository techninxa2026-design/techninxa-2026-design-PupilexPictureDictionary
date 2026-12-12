import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/anatomy_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't065');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Hospital inventory is exact and geometry is finite, distinct and cached',
    () {
      expect(hospitalIds, {
        't065_01',
        't065_02',
        't065_03',
        't065_04',
        't065_05',
        't065_06',
        't065_07',
        't065_08',
        't065_09',
        't065_010',
        't065_011',
        't065_012',
        't065_013',
        't065_014',
        't065_015',
        't065_016',
        't065_017',
        't065_118',
        't065_119',
        't065_120',
        't065_121',
        't065_122',
        't065_123',
        't065_124',
        't065_125',
        't065_127',
        't065_129',
        't065_131',
        't065_132',
        't065_133',
        't065_134',
        't065_135',
      });
      expect(meshCollections['t065'], hospitalIds);
      expect(meshStudyTopicIds, contains('t065'));
      final signatures = <String>{};
      for (final id in hospitalIds) {
        final w = _word(id), faces = hospitalFaces(id);
        expect(hasMeshObject(w), isTrue, reason: id);
        expect(identical(faces, objectFaces(w)), isTrue, reason: id);
        expect(faces.length, greaterThan(5), reason: id);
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
      expect(hospitalFaces('t065_unknown'), isEmpty);
      expect(hospitalFaces('t065_126'), isEmpty);
      expect(hasMeshObject(_word('t065_unknown')), isFalse);
    },
  );
  test('Hospital models are study only pending visual acceptance', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t065'],
        },
      ],
      'topics': [
        {
          'id': 't065',
          'unit': 'u',
          'title': 'Hospital',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in hospitalIds)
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
      (await PictureApprovals.load(repo)).ids.intersection(hospitalIds),
      isEmpty,
    );
    expect(hospitalStudyNote('t065_010'), contains('not a clinical'));
  });
  testWidgets('All 32 hospital models paint', (t) async {
    for (final id in hospitalIds) {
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
