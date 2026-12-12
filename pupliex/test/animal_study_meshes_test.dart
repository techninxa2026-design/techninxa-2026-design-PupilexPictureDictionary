import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

void main() {
  test('Animal source IDs have finite, cached, distinct geometry', () {
    expect(animalStudyIds, {
      't099_04',
      't099_05',
      't099_010',
      't099_011',
      't099_012',
      't099_013',
      't099_014',
      't099_015',
      't099_016',
      't099_017',
      't099_018',
      't099_019',
      't099_020',
      't099_021',
      't099_022',
      't099_023',
      't099_024',
      't099_129',
      't099_130',
      't099_131',
      't099_132',
      't099_133',
      't099_134',
      't099_135',
      't100_02',
      't100_03',
      't100_05',
      't100_06',
      't100_07',
      't100_08',
      't100_09',
      't100_010',
      't100_011',
      't100_012',
      't100_013',
      't100_014',
      't100_015',
      't100_016',
      't100_017',
      't100_018',
      't100_019',
      't100_022',
      't100_023',
      't100_026',
      't100_027',
      't100_030',
      't100_031',
      't101_01',
      't101_02',
      't101_03',
      't101_04',
      't101_05',
      't101_06',
      't101_07',
      't101_08',
      't101_09',
      't101_010',
      't101_011',
      't101_012',
      't101_013',
      't101_015',
      't101_016',
      't101_017',
      't101_018',
      't101_019',
      't101_020',
      't101_021',
      't101_022',
      't102_01',
      't102_02',
      't102_03',
      't102_05',
      't102_06',
      't102_07',
      't102_08',
      't102_09',
      't102_010',
      't102_011',
      't102_012',
      't102_013',
      't102_014',
      't102_015',
      't102_124',
      't102_125',
      't102_126',
      't102_127',
      't102_128',
      't102_129',
      't102_130',
      't102_131',
      't102_132',
      't102_133',
      't102_134',
      't102_135',
      't102_136',
      't102_137',
      't102_138',
      't102_139',
      't102_140',
      't102_141',
      't102_142',
      't102_143',
      't102_144',
      't102_145',
      't102_146',
    });
    expect(meshCollections['t099'], marineAnimalIds);
    expect(meshCollections['t100'], birdInsectIds);
    expect(meshCollections['t101'], domesticAnimalIds);
    expect(meshCollections['t102'], wildMammalIds);
    expect(animalStudyFaces('t101_014'), isEmpty);
    final seen = <String>{};
    for (final id in animalStudyIds) {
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
      expect(identical(f, animalStudyFaces(id)), isTrue, reason: id);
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
        seen.add(
          f
              .map(
                (p) =>
                    p.color.toARGB32().toString() +
                    p.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';'),
              )
              .join('|'),
        ),
        isTrue,
        reason: id,
      );
    }
  });
  testWidgets('Animal study models paint', (t) async {
    for (final id in animalStudyIds) {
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
