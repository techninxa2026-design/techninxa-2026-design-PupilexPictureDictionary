import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/anatomy_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't059');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Conditions inventory is exact and geometry is finite, distinct and cached',
    () {
      expect(conditionIds, {
        't059_01',
        't059_02',
        't059_03',
        't059_04',
        't059_05',
        't059_06',
        't059_07',
        't059_08',
        't059_09',
        't059_010',
        't059_011',
        't059_012',
        't059_013',
        't059_014',
        't059_015',
      });
      expect(meshCollections['t059'], conditionIds);
      expect(meshStudyTopicIds, contains('t059'));
      final signatures = <String>{};
      for (final id in conditionIds) {
        final w = _word(id), faces = conditionFaces(id);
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
      expect(conditionFaces('t059_unknown'), isEmpty);
      expect(hasMeshObject(_word('t059_unknown')), isFalse);
    },
  );
  test('Conditions models are study only pending visual acceptance', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t059'],
        },
      ],
      'topics': [
        {
          'id': 't059',
          'unit': 'u',
          'title': 'Conditions',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in conditionIds)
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
      (await PictureApprovals.load(repo)).ids.intersection(conditionIds),
      isEmpty,
    );
    expect(conditionStudyNote('t059_010'), contains('cannot be inferred'));
  });
  testWidgets('All 15 condition models paint', (t) async {
    for (final id in conditionIds) {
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
