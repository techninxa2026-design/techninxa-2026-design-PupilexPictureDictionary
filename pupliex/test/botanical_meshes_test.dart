import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

void main() {
  test('All 36 botanical source IDs have distinct finite cached geometry', () {
    expect(botanicalIds, {
      't097_02',
      't097_04',
      't097_05',
      't097_06',
      't097_07',
      't097_08',
      't097_09',
      't097_010',
      't097_011',
      't097_012',
      't097_013',
      't097_014',
      't097_015',
      't097_016',
      't097_017',
      't097_018',
      't098_01',
      't098_02',
      't098_03',
      't098_04',
      't098_05',
      't098_06',
      't098_07',
      't098_08',
      't098_010',
      't098_011',
      't098_012',
      't098_015',
      't098_016',
      't098_017',
      't098_020',
      't098_021',
      't098_022',
      't098_025',
      't098_026',
      't098_027',
    });
    expect(meshCollections['t097'], treePlantIds);
    expect(meshCollections['t098'], flowerIds);
    expect(meshStudyTopicIds, containsAll(['t097', 't098']));
    final signatures = <String>{};
    for (final id in botanicalIds) {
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
      expect(identical(f, botanicalFaces(id)), isTrue, reason: id);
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
                    p.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';'),
              )
              .join('|'),
        ),
        isTrue,
        reason: id,
      );
    }
  });
  testWidgets('All botanical models paint', (t) async {
    for (final id in botanicalIds) {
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
