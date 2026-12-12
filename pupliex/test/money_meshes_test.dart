import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/money_meshes.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't014');

void main() {
  test('All five Money entries map to distinct finite native geometry', () {
    final expected = {for (var n = 13; n <= 17; n++) 't014_0$n'};
    expect(moneyMeshIds, expected);
    final signatures = <String>{};
    for (final id in expected) {
      final word = _word(id), faces = moneyMeshFaces(id);
      expect(faces.length, greaterThan(10), reason: id);
      expect(hasMeshObject(word), isTrue);
      expect(objectFaces(word), same(faces));
      expect(faces.every((f) => f.wordId == id), isTrue);
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
      );
      final signature = faces
          .map(
            (f) =>
                '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
          )
          .join('|');
      expect(signatures.add(signature), isTrue);
    }
    expect(moneyMeshFaces('t014_099'), isEmpty);
    expect(meshStudyTopicIds, contains('t014'));
  });
  testWidgets('Every Money model renders in the study viewer', (t) async {
    for (final id in moneyMeshIds) {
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
