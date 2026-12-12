import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/worlds/house_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't026');
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('House models exactly match known vocabulary IDs and have distinct finite geometry', () {
    expect(houseMeshIds, houseArt.keys.toSet());
    expect(houseMeshIds.length, 22);
    final signatures = <String>{};
    for (final id in houseMeshIds) {
      final faces = houseMeshFaces(id);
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
    expect(houseMeshFaces('t026_unknown'), isEmpty);
    final topic = Topic(
      id: 't026',
      unitId: 'housing',
      title: 'House exterior',
      emoji: '',
      pages: const [],
      words: houseMeshIds.map(_word).toList(),
    );
    expect(supports3DTopic(topic), isTrue);
    expect(meshStudyTopicIds, contains(topic.id));
  });
  testWidgets('All house models paint in the 3D viewer', (t) async {
    for (final id in houseMeshIds) {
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
