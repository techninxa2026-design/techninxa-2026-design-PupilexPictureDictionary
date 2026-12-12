import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/room_extra_meshes.dart';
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
  test('Supplemental room inventories are exact, finite and distinct', () {
    expect(kitchenExtraIds, {'t028_05', 't028_021'});
    expect(diningExtraIds, {
      't029_03',
      't029_05',
      't029_06',
      't029_010',
      't029_011',
      't029_012',
      't029_013',
      't029_018',
      't029_019',
      't029_023',
      't029_027',
    });
    expect(livingExtraIds, {
      't030_03',
      't030_04',
      't030_05',
      't030_010',
      't030_011',
      't030_013',
      't030_022',
      't030_025',
    });
    expect(bathExtraIds, {'t031_05', 't031_07', 't031_09', 't031_014'});
    expect(bedExtraIds, {
      't032_010',
      't032_013',
      't032_014',
      't032_022',
      't032_024',
      't032_026',
      't032_027',
    });
    expect(childrenExtraIds, {
      't033_01',
      't033_02',
      't033_03',
      't033_04',
      't033_05',
      't033_06',
      't033_07',
      't033_08',
      't033_09',
      't033_010',
      't033_011',
      't033_012',
      't033_013',
      't033_014',
      't033_015',
      't033_016',
      't033_017',
      't033_018',
      't033_019',
      't033_020',
      't033_021',
      't033_022',
      't033_023',
      't033_024',
    });
    expect(meshCollections['t033'], childrenExtraIds);
    expect(meshStudyTopicIds, contains('t033'));
    expect(roomExtraIds.length, 56);
    expect(meshCollections['t028'], kitchenExtraIds);
    expect(meshCollections['t029'], diningExtraIds);
    final signatures = <String>{};
    for (final id in roomExtraIds) {
      final word = _word(id);
      expect(hasMeshObject(word), isTrue, reason: id);
      final faces = objectFaces(word);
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
      expect(identical(faces, roomExtraFaces(id)), isTrue, reason: id);
      final signature = faces
          .map(
            (f) =>
                '${f.color.toARGB32()}:${f.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';')}',
          )
          .join('|');
      expect(signatures.add(signature), isTrue, reason: id);
    }
    expect(roomExtraFaces('t028_unknown'), isEmpty);
    expect(roomExtraFaces('t029_unknown'), isEmpty);
  });
  test('Existing interactive room assets remain registered and renderable', () {
    for (final id in ['t028', 't029', 't030', 't031', 't032']) {
      final world = meshForTopic(id)!;
      final extras = meshCollections[id]!;
      expect(world.ids.intersection(extras), isEmpty);
      expect(world.ids, isNotEmpty);
      expect(meshStudyTopicIds, contains(id));
      for (final wordId in world.ids) {
        expect(hasMeshObject(_word(wordId)), isTrue, reason: wordId);
        expect(objectFaces(_word(wordId)), isNotEmpty, reason: wordId);
      }
    }
  });
  test(
    'Supplemental room models are not automatically approved for grading',
    () async {
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t028', 't029', 't030', 't031', 't032', 't033'],
          },
        ],
        'topics': [
          for (final topic in ['t028', 't029', 't030', 't031', 't032', 't033'])
            {
              'id': topic,
              'unit': 'u',
              'title': topic,
              'emoji': '',
              'pages': [
                {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
              ],
              'words': [
                for (final id in roomExtraIds.where(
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
      final approvals = await PictureApprovals.load(repo);
      expect(approvals.ids.intersection(roomExtraIds), isEmpty);
    },
  );
  testWidgets('All supplemental room models paint in study previews', (
    t,
  ) async {
    for (final id in roomExtraIds) {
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
