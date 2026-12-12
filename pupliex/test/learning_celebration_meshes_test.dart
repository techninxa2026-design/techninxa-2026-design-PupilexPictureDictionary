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
  kind: id == 't092_07'
      ? 'phrase'
      : learningCelebrationActionIds.contains(id)
      ? 'action'
      : 'word',
  page: 0,
  topicId: id.split('_').first,
);
void main() {
  test('All 33 learning and celebration models have distinct finite cached geometry', () {
    expect(learningCelebrationIds, {
      't085_01',
      't085_03',
      't085_04',
      't085_05',
      't085_06',
      't085_09',
      't085_012',
      't085_0B',
      't085_0C',
      't085_0D',
      't092_01',
      't092_02',
      't092_03',
      't092_04',
      't092_06',
      't092_07',
      't092_08',
      't092_09',
      't092_010',
      't092_011',
      't092_012',
      't128_0A',
      't128_0B',
      't128_0C',
      't128_0D',
      't128_0E',
      't128_0F',
      't128_0G',
      't128_0H',
      't128_0I',
      't128_0J',
      't128_0K',
      't128_0L',
    });
    expect(meshCollections['t085'], compositionIds);
    expect(meshCollections['t092'], schoolSubjectIds);
    expect(meshCollections['t128'], partyIds);
    final seen = <String>{};
    for (final id in learningCelebrationIds) {
      final f = objectFaces(word(id));
      expect(hasMeshObject(word(id)), isTrue, reason: id);
      expect(f, isNotEmpty, reason: id);
      expect(identical(f, learningCelebrationFaces(id)), isTrue, reason: id);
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
  test('All 15 action geometries change', () {
    expect(learningCelebrationActionIds, {
      't085_0B',
      't085_0C',
      't085_0D',
      't128_0A',
      't128_0B',
      't128_0C',
      't128_0D',
      't128_0E',
      't128_0F',
      't128_0G',
      't128_0H',
      't128_0I',
      't128_0J',
      't128_0K',
      't128_0L',
    });
    for (final id in learningCelebrationActionIds) {
      expect(hasContextAction(id), isTrue);
      expect(
        sig(learningCelebrationActionFaces(id, 0)),
        isNot(sig(learningCelebrationActionFaces(id, .4))),
        reason: id,
      );
    }
  });
  testWidgets('Learning and celebration models paint', (t) async {
    for (final id in learningCelebrationIds) {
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
