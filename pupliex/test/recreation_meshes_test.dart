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
  kind: recreationActionIds.contains(id) ? 'action' : 'word',
  page: 0,
  topicId: id.split('_').first,
);
void main() {
  test('All 81 recreation entries have distinct finite cached geometry', () {
    expect(recreationIds, {
      't116_01',
      't116_02',
      't116_03',
      't116_04',
      't116_05',
      't116_08',
      't116_09',
      't116_010',
      't116_011',
      't116_012',
      't116_0A',
      't116_0B',
      't116_0C',
      't117_01',
      't117_02',
      't117_03',
      't117_04',
      't117_05',
      't117_06',
      't117_07',
      't117_08',
      't117_09',
      't117_010',
      't117_011',
      't117_012',
      't117_015',
      't117_016',
      't117_017',
      't117_020',
      't117_021',
      't117_022',
      't118_01',
      't118_02',
      't118_03',
      't118_04',
      't118_05',
      't118_06',
      't118_07',
      't118_08',
      't118_09',
      't118_010',
      't118_011',
      't118_012',
      't118_014',
      't118_015',
      't118_016',
      't118_017',
      't118_018',
      't118_019',
      't118_020',
      't118_021',
      't118_022',
      't118_023',
      't118_024',
      't123_01',
      't123_02',
      't123_03',
      't123_04',
      't123_05',
      't123_06',
      't123_07',
      't123_08',
      't123_09',
      't123_010',
      't123_011',
      't123_012',
      't123_013',
      't123_014',
      't123_015',
      't123_016',
      't123_017',
      't123_018',
      't123_019',
      't123_020',
      't123_021',
      't123_022',
      't123_023',
      't123_024',
      't123_025',
      't123_026',
      't123_027',
    });
    expect(meshCollections['t116'], parkIds);
    expect(meshCollections['t117'], outdoorIds);
    expect(meshCollections['t118'], beachIds);
    expect(meshCollections['t123'], sportEquipmentIds);
    final seen = <String>{};
    for (final id in recreationIds) {
      final f = objectFaces(word(id));
      expect(hasMeshObject(word(id)), isTrue, reason: id);
      expect(f, isNotEmpty, reason: id);
      expect(identical(f, recreationFaces(id)), isTrue, reason: id);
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
  });
  test('Park actions animate', () {
    expect(recreationActionIds, {'t116_0A', 't116_0B', 't116_0C'});
    for (final id in recreationActionIds) {
      expect(hasContextAction(id), isTrue);
      expect(
        sig(recreationActionFaces(id, 0)),
        isNot(sig(recreationActionFaces(id, .4))),
        reason: id,
      );
    }
  });
  testWidgets('All recreation models paint', (t) async {
    for (final id in recreationIds) {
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
