import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

void main() {
  test(
    'All 51 tool supply source IDs have distinct finite cached geometry',
    () {
      expect(toolSupplyIds, {
        't114_01',
        't114_02',
        't114_03',
        't114_04',
        't114_05',
        't114_06',
        't114_07',
        't114_08',
        't114_09',
        't114_010',
        't114_011',
        't114_012',
        't114_021',
        't114_022',
        't114_023',
        't114_024',
        't114_025',
        't114_026',
        't114_027',
        't114_028',
        't114_029',
        't114_030',
        't114_031',
        't114_032',
        't114_033',
        't114_034',
        't114_035',
        't114_036',
        't114_113',
        't114_114',
        't114_115',
        't114_116',
        't114_117',
        't114_118',
        't114_119',
        't114_120',
        't114_137',
        't114_138',
        't114_139',
        't114_140',
        't114_141',
        't114_142',
        't114_143',
        't114_144',
        't114_145',
        't114_146',
        't114_147',
        't114_148',
        't114_149',
        't114_150',
        't114_151',
      });
      expect(meshCollections['t114'], toolSupplyIds);
      expect(meshStudyTopicIds, contains('t114'));
      final signatures = <String>{};
      for (final id in toolSupplyIds) {
        final w = Word(
          id: id,
          label: '',
          text: id,
          kind: 'word',
          page: 0,
          topicId: 't114',
        );
        final f = objectFaces(w);
        expect(hasMeshObject(w), isTrue, reason: id);
        expect(f, isNotEmpty, reason: id);
        expect(identical(f, toolSupplyFaces(id)), isTrue, reason: id);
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
  testWidgets('All tool models paint', (t) async {
    for (final id in toolSupplyIds) {
      final w = Word(
        id: id,
        label: '',
        text: id,
        kind: 'word',
        page: 0,
        topicId: 't114',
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
