import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/city_meshes.dart';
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
  test(
    'City inventory is exact and geometry is finite, distinct and cached',
    () {
      expect(cityIds, {
        't066_01',
        't066_02',
        't066_03',
        't066_04',
        't066_05',
        't066_06',
        't066_07',
        't066_08',
        't066_09',
        't066_010',
        't066_011',
        't066_012',
        't066_013',
        't066_014',
        't066_015',
        't066_116',
        't066_117',
        't066_118',
        't066_119',
        't066_120',
        't066_121',
        't066_122',
        't066_123',
        't066_124',
        't066_125',
        't066_126',
        't066_127',
        't066_128',
        't066_129',
        't067_01',
        't067_02',
        't067_03',
        't067_04',
        't067_05',
        't067_06',
        't067_07',
        't067_08',
        't067_09',
        't067_010',
        't067_011',
        't067_012',
        't067_013',
        't067_014',
        't067_015',
        't067_116',
        't067_117',
        't067_118',
        't067_119',
        't067_120',
        't067_121',
        't067_123',
        't067_124',
        't067_125',
        't067_126',
        't067_127',
        't067_128',
        't067_129',
        't067_130',
        't067_131',
        't068_01',
        't068_02',
        't068_03',
        't068_04',
        't068_05',
        't068_06',
        't068_07',
        't068_08',
        't068_09',
        't068_010',
        't068_011',
        't068_012',
        't068_113',
        't068_114',
        't068_115',
        't068_116',
        't068_117',
        't068_118',
        't068_119',
        't068_120',
        't068_121',
        't068_122',
      });
      expect(meshCollections['t066'], cityStreetIds);
      expect(meshCollections['t067'], intersectionIds);
      expect(meshCollections['t068'], mallIds);
      expect(meshStudyTopicIds, containsAll(['t066', 't067', 't068']));
      final signatures = <String>{};
      for (final id in cityIds) {
        final w = _word(id), faces = cityFaces(id);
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
      expect(cityFaces('t066_unknown'), isEmpty);
      expect(cityFaces('t067_122'), isEmpty);
      expect(hasMeshObject(_word('t066_unknown')), isFalse);
    },
  );
  test('City models are study only pending visual acceptance', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t066', 't067', 't068'],
        },
      ],
      'topics': [
        for (final topic in ['t066', 't067', 't068'])
          {
            'id': topic,
            'unit': 'u',
            'title': 'City',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final id in cityIds.where(
                (id) => id.startsWith('${topic}_'),
              ))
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
      (await PictureApprovals.load(repo)).ids.intersection(cityIds),
      isEmpty,
    );
    expect(cityStudyNote('t066_010'), contains('Illustrative'));
  });
  testWidgets('All 81 city models paint', (t) async {
    for (final id in cityIds) {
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
