import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

void main() {
  test(
    'All 69 landscape and workplace entries have distinct finite cached models',
    () {
      expect(landscapeWorkIds, {
        't088_01',
        't088_02',
        't088_03',
        't088_04',
        't088_05',
        't088_06',
        't088_07',
        't088_08',
        't088_09',
        't088_010',
        't088_011',
        't088_012',
        't088_013',
        't088_014',
        't088_015',
        't088_016',
        't088_017',
        't088_018',
        't088_019',
        't088_020',
        't088_021',
        't095_01',
        't095_02',
        't095_03',
        't095_04',
        't095_05',
        't095_06',
        't095_07',
        't095_08',
        't095_09',
        't095_010',
        't095_011',
        't095_012',
        't095_013',
        't095_014',
        't095_015',
        't109_01',
        't109_02',
        't109_03',
        't109_04',
        't109_05',
        't109_06',
        't109_07',
        't109_08',
        't109_09',
        't109_010',
        't109_011',
        't109_012',
        't109_013',
        't109_014',
        't109_015',
        't109_016',
        't109_017',
        't109_018',
        't109_019',
        't109_020',
        't110_03',
        't110_04',
        't110_06',
        't110_07',
        't110_08',
        't110_09',
        't110_010',
        't110_011',
        't110_012',
        't110_013',
        't110_014',
        't110_015',
        't110_016',
      });
      expect(meshCollections['t088'], terrainIds);
      expect(meshCollections['t095'], energyIds);
      expect(meshCollections['t109'], hotelIds);
      expect(meshCollections['t110'], factoryIds);
      expect(meshStudyTopicIds, containsAll(['t088', 't095', 't109', 't110']));
      final signatures = <String>{};
      for (final id in landscapeWorkIds) {
        final w = Word(
          id: id,
          label: '',
          text: id,
          kind: 'word',
          page: 0,
          topicId: id.split('_').first,
        );
        final f = objectFaces(w);
        expect(hasMeshObject(w), isTrue, reason: id);
        expect(f, isNotEmpty, reason: id);
        expect(identical(f, landscapeWorkFaces(id)), isTrue, reason: id);
        expect(
          f.every(
            (p) => p.vertices.every(
              (v) => v.x.isFinite && v.y.isFinite && v.z.isFinite,
            ),
          ),
          isTrue,
          reason: id,
        );
        expect(
          signatures.add(
            f
                .map(
                  (p) =>
                      p.color.toARGB32().toString() +
                      p.vertices
                          .map((v) => [v.x, v.y, v.z].join(','))
                          .join(';'),
                )
                .join('|'),
          ),
          isTrue,
          reason: id,
        );
      }
    },
  );
  testWidgets('Landscape and workplace models paint', (t) async {
    for (final id in landscapeWorkIds) {
      final w = Word(
        id: id,
        label: '',
        text: id,
        kind: 'word',
        page: 0,
        topicId: id.split('_').first,
      );
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 180,
                child: MeshObjectPreview(word: w),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
    }
  });
}
