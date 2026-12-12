import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/vegetable_meshes.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't038');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All 29 vegetable vocabulary IDs map to distinct finite models', () {
    expect(vegetableMeshIds, vegetableArt.keys.toSet());
    expect(vegetableMeshIds.length, 29);
    final signatures = <String>{};
    for (final id in vegetableMeshIds) {
      final faces = vegetableMeshFaces(id);
      expect(faces.length, greaterThan(10), reason: id);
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
      expect(signatures.add(signature), isTrue, reason: id);
      expect(hasMeshObject(_word(id)), isTrue);
      expect(objectFaces(_word(id)), same(faces));
    }
    expect(vegetableMeshFaces('t038_missing'), isEmpty);
  });
  test('Vegetable topic uses shared 3D collection discovery', () {
    final t = Topic(
      id: 't038',
      unitId: 'food',
      title: 'Vegetables',
      emoji: '',
      pages: const [],
      words: vegetableMeshIds.map(_word).toList(),
    );
    expect(supportsMeshCollection(t), isTrue);
    expect(supports3DTopic(t), isTrue);
    expect(meshStudyTopicIds, contains(t.id));
  });
  test('Corn husk and peas move while their bases remain fixed', () {
    for (final id in ['t038_019', 't038_027']) {
      expect(meshActionLabel(id), isNotNull);
      final faces = objectFaces(_word(id));
      expect(
        faces.any(
          (f) => f.vertices.any((v) {
            final a = animatedMeshVertex(f, v, id, .5);
            return (a.x - v.x).abs() + (a.y - v.y).abs() + (a.z - v.z).abs() >
                .01;
          }),
        ),
        isTrue,
        reason: id,
      );
      expect(
        faces.any(
          (f) =>
              f.color != const Color(0xff4b8247) &&
              f.vertices.every(
                (v) => identical(animatedMeshVertex(f, v, id, .5), v),
              ),
        ),
        isTrue,
      );
    }
  });
  testWidgets('Every vegetable paints in the 3D preview', (t) async {
    for (final id in vegetableMeshIds) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                height: 180,
                child: MeshObjectPreview(word: _word(id)),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: id);
      expect(find.byType(MeshObjectPreview), findsOneWidget);
    }
  });
}
