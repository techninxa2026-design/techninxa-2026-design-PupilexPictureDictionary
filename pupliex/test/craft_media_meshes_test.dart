import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

String sig(List<MeshFace> f) => f
    .map(
      (p) =>
          p.color.toARGB32().toString() +
          p.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';'),
    )
    .join('|');
Word word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: craftMediaActionIds.contains(id) ? 'action' : 'word',
  page: 0,
  topicId: id.split('_').first,
);
void main() {
  test(
    'All 63 craft and media models have distinct finite cached geometry',
    () {
      expect(craftMediaIds, {
        't124_01',
        't124_02',
        't124_03',
        't124_04',
        't124_05',
        't124_06',
        't124_07',
        't124_08',
        't124_09',
        't124_010',
        't124_011',
        't124_012',
        't124_013',
        't124_014',
        't124_015',
        't124_016',
        't124_117',
        't124_118',
        't124_119',
        't124_120',
        't124_121',
        't124_122',
        't124_123',
        't124_124',
        't124_125',
        't124_126',
        't124_127',
        't124_128',
        't124_129',
        't124_130',
        't124_131',
        't124_132',
        't125_01',
        't125_02',
        't125_03',
        't125_04',
        't125_05',
        't125_08',
        't125_011',
        't125_012',
        't125_016',
        't125_017',
        't125_018',
        't125_119',
        't125_120',
        't125_121',
        't125_122',
        't125_123',
        't125_124',
        't125_125',
        't125_127',
        't125_128',
        't125_129',
        't125_130',
        't125_131',
        't125_132',
        't125_133',
        't125_1A',
        't125_1B',
        't125_1C',
        't125_1D',
        't125_1E',
        't125_1F',
      });
      expect(meshCollections['t124'], hobbyIds);
      expect(meshCollections['t125'], electronicsStudyIds);
      expect(craftMediaFaces('t125_09'), isEmpty);
      final seen = <String>{};
      for (final id in craftMediaIds) {
        final f = objectFaces(word(id));
        expect(hasMeshObject(word(id)), isTrue, reason: id);
        expect(f, isNotEmpty, reason: id);
        expect(identical(f, craftMediaFaces(id)), isTrue, reason: id);
        expect(
          f.every(
            (p) => p.vertices.every(
              (v) => v.x.isFinite && v.y.isFinite && v.z.isFinite,
            ),
          ),
          isTrue,
          reason: id,
        );
        expect(seen.add(sig(f)), isTrue, reason: id);
      }
    },
  );
  test('Media action geometry changes', () {
    expect(craftMediaActionIds, {
      't125_1A',
      't125_1B',
      't125_1C',
      't125_1D',
      't125_1E',
      't125_1F',
    });
    for (final id in craftMediaActionIds) {
      expect(hasContextAction(id), isTrue);
      expect(
        sig(craftMediaActionFaces(id, 0)),
        isNot(sig(craftMediaActionFaces(id, .4))),
        reason: id,
      );
    }
  });
  testWidgets('All craft and media models paint', (t) async {
    for (final id in craftMediaIds) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 180,
                child: MeshObjectPreview(word: word(id)),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
    }
  });
}
