import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/concept_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: 'word',
  page: 0,
  topicId: id.split('_').first,
);

void main() {
  test('Original concept geometry is available for every registered ID', () {
    final ids = {...colorMeshIds, ...positionMeshIds, ...quantityMeshIds};
    expect(ids.length, 52);
    for (final id in ids) {
      final word = _word(id), faces = conceptMeshFaces(id);
      expect(faces, isNotEmpty, reason: id);
      expect(hasMeshObject(word), isTrue, reason: id);
      expect(objectFaces(word), same(faces), reason: id);
      expect(faces.every((f) => f.wordId == id), isTrue, reason: id);
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
        reason: id,
      );
      expect(meshCollections[word.topicId], contains(id));
    }
    expect(conceptMeshFaces('t010_010'), isEmpty);
  });
  test(
    'Colors retain distinct learning hues and quantities retain actual counts',
    () {
      expect(
        colorMeshIds
            .map((id) => conceptMeshFaces(id).first.color)
            .toSet()
            .length,
        15,
      );
      for (final id in quantityMeshIds) {
        final n = int.parse(id.split('_').last);
        // One tray (6 faces), then exactly n eleven-face cylinders.
        expect(conceptMeshFaces(id).length, 6 + 11 * n, reason: id);
      }
    },
  );
  testWidgets('Concept collections render using the original 3D viewer', (
    t,
  ) async {
    for (final id in [
      't009_01',
      't009_014',
      't010_05',
      't010_06',
      't011_0100',
    ]) {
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
