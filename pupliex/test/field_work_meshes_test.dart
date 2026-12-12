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
  kind: fieldWorkActionIds.contains(id) ? 'action' : 'word',
  page: 0,
  topicId: id.split('_').first,
);
void main() {
  test(
    'All 39 field work models map source IDs and have distinct finite geometry',
    () {
      expect(fieldWorkIds, {
        't112_01',
        't112_02',
        't112_03',
        't112_04',
        't112_05',
        't112_08',
        't112_09',
        't112_010',
        't112_011',
        't112_012',
        't112_015',
        't112_016',
        't112_017',
        't112_018',
        't112_019',
        't112_0A',
        't112_0B',
        't112_0C',
        't112_0D',
        't113_01',
        't113_02',
        't113_03',
        't113_04',
        't113_05',
        't113_06',
        't113_07',
        't113_08',
        't113_010',
        't113_011',
        't113_012',
        't113_013',
        't113_014',
        't113_015',
        't113_016',
        't113_017',
        't113_019',
        't113_020',
        't113_021',
        't113_022',
      });
      expect(meshCollections['t112'], farmIds);
      expect(meshCollections['t113'], constructionIds);
      expect(meshStudyTopicIds, containsAll(['t112', 't113']));
      final seen = <String>{};
      for (final id in fieldWorkIds) {
        final f = objectFaces(word(id));
        expect(hasMeshObject(word(id)), isTrue, reason: id);
        expect(f, isNotEmpty, reason: id);
        expect(identical(f, fieldWorkFaces(id)), isTrue, reason: id);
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
  test('All four farm actions change geometry', () {
    expect(fieldWorkActionIds, {'t112_0A', 't112_0B', 't112_0C', 't112_0D'});
    for (final id in fieldWorkActionIds) {
      expect(hasContextAction(id), isTrue);
      expect(
        sig(fieldWorkActionFaces(id, 0)),
        isNot(sig(fieldWorkActionFaces(id, 1))),
        reason: id,
      );
    }
  });
  testWidgets('All field work models paint', (t) async {
    for (final id in fieldWorkIds) {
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
