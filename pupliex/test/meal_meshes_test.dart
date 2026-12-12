import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/meal_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: 'word',
  page: 0,
  topicId: id.split('_').first,
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Meal collections have exact source inventory and distinct finite cached geometry', () {
    expect(fastFoodIds, {
      't046_01',
      't046_02',
      't046_03',
      't046_04',
      't046_05',
      't046_06',
      't046_07',
      't046_08',
      't046_09',
      't046_010',
      't046_011',
      't046_012',
      't046_013',
      't046_014',
      't046_015',
      't046_016',
      't046_017',
      't046_018',
      't046_019',
      't046_020',
      't046_021',
      't046_022',
      't046_023',
      't046_024',
      't046_025',
      't046_026',
    });
    expect(coffeeMenuIds, {
      't047_01',
      't047_02',
      't047_03',
      't047_04',
      't047_05',
      't047_06',
      't047_07',
      't047_08',
      't047_09',
      't047_010',
      't047_011',
      't047_012',
      't047_013',
      't047_014',
      't047_015',
      't047_016',
      't047_018',
      't047_019',
      't047_020',
      't047_021',
      't047_022',
      't047_023',
      't047_024',
    });
    expect(meshCollections['t047'], coffeeMenuIds);
    expect(meshStudyTopicIds, contains('t047'));
    expect(meshCollections['t046'], fastFoodIds);
    expect(meshStudyTopicIds, contains('t046'));
    final signatures = <String>{};
    for (final id in mealIds) {
      final w = _word(id), faces = mealFaces(id);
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
                    f.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';'),
              )
              .join('|'),
        ),
        isTrue,
        reason: id,
      );
    }
    expect(mealFaces('t046_unknown'), isEmpty);
    expect(mealFaces('t047_017'), isEmpty);
    expect(mealStudyNote('t047_023'), contains('identical'));
    expect(hasMeshObject(_word('t046_unknown')), isFalse);
  });
  test('Meal examples remain study only until visual acceptance', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t046', 't047'],
        },
      ],
      'topics': [
        for (final topic in ['t046', 't047'])
          {
            'id': topic,
            'unit': 'u',
            'title': topic,
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in mealIds.where(
                (id) => id.startsWith('${topic}_'),
              ))
                {'id': id, 'label': '', 'text': id, 'kind': 'word', 'page': 0},
            ],
          },
      ],
    });
    expect(
      (await PictureApprovals.load(repo)).ids.intersection(mealIds),
      isEmpty,
    );
  });
  testWidgets('All 49 food models paint in previews', (t) async {
    for (final id in mealIds) {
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
