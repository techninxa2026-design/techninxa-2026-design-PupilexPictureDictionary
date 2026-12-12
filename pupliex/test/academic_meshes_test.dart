import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

void main() {
  test('All 70 academic source IDs have distinct finite cached geometry', () {
    expect(academicIds, {
      't089_01',
      't089_02',
      't089_03',
      't089_04',
      't089_05',
      't089_06',
      't089_07',
      't089_08',
      't089_09',
      't089_010',
      't089_011',
      't089_012',
      't089_013',
      't089_014',
      't089_015',
      't089_016',
      't089_017',
      't089_018',
      't089_019',
      't089_020',
      't089_021',
      't089_022',
      't089_023',
      't089_024',
      't089_025',
      't089_026',
      't089_027',
      't089_028',
      't090_01',
      't090_02',
      't090_03',
      't090_04',
      't090_05',
      't090_09',
      't090_010',
      't090_011',
      't090_012',
      't090_013',
      't090_014',
      't090_017',
      't090_018',
      't090_019',
      't090_020',
      't090_021',
      't096_01',
      't096_02',
      't096_03',
      't096_04',
      't096_05',
      't096_06',
      't096_07',
      't096_08',
      't096_09',
      't096_010',
      't096_011',
      't096_012',
      't096_013',
      't096_014',
      't096_015',
      't096_016',
      't096_017',
      't096_018',
      't096_019',
      't096_020',
      't096_021',
      't096_022',
      't096_023',
      't096_024',
      't096_025',
      't096_026',
    });
    expect(meshCollections['t089'], mathematicsIds);
    expect(meshCollections['t090'], scienceIds);
    expect(meshCollections['t096'], universeIds);
    expect(meshStudyTopicIds, containsAll(['t089', 't090', 't096']));
    final signatures = <String>{};
    for (final id in academicIds) {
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
      expect(identical(f, academicFaces(id)), isTrue, reason: id);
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
  testWidgets('All academic models paint', (t) async {
    for (final id in academicIds) {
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
