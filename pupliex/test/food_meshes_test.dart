import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';
import 'package:pupliex/worlds/meat_meshes.dart';
import 'package:pupliex/worlds/deli_meshes.dart';
import 'package:pupliex/worlds/package_meshes.dart';

Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: 'word',
  page: 0,
  topicId: id.split('_').first,
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ids = <String>{...meatMeshIds, ...deliMeshIds, ...packageMeshIds};
  test('All 79 food entries use distinct finite geometry and registered stable IDs', () {
    expect(meatMeshIds, meatArt.keys.toSet());
    expect(deliMeshIds, deliArt.keys.toSet());
    expect(packageMeshIds, packageArt.keys.toSet());
    expect(ids.length, 79);
    final signatures = <String>{};
    for (final id in ids) {
      final w = _word(id), faces = objectFaces(_word(id));
      expect(hasMeshObject(w), isTrue, reason: id);
      expect(faces.length, greaterThan(5), reason: id);
      expect(
        faces.every((f) => f.wordId == id && f.vertices.length >= 3),
        isTrue,
        reason: id,
      );
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
        reason: id,
      );
      final signature = faces
          .map(
            (f) =>
                '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
          )
          .join('|');
      expect(signatures.add(signature), isTrue, reason: id);
      expect(objectFaces(w), same(faces));
    }
    for (final topic in ['t039', 't040', 't042']) {
      final t = Topic(
        id: topic,
        unitId: 'food',
        title: 'Food',
        emoji: '',
        pages: const [],
        words: ids.where((id) => id.startsWith(topic)).map(_word).toList(),
      );
      expect(supports3DTopic(t), isTrue);
      expect(meshStudyTopicIds, contains(topic));
    }
    expect(hasMeshObject(_word('t042_unknown')), isFalse);
    expect(objectFaces(_word('t042_unknown')), isEmpty);
  });
  test(
    'Opening packages and moving claws changes only the moving geometry',
    () {
      for (final id in ['t042_01', 't042_02', 't042_05', 't040_023']) {
        final faces = objectFaces(_word(id));
        expect(meshActionLabel(id), isNotNull);
        bool moves = false, stationary = false;
        for (final f in faces) {
          for (final v in f.vertices) {
            final a = animatedMeshVertex(f, v, id, .5);
            if ((a.x - v.x).abs() + (a.y - v.y).abs() + (a.z - v.z).abs() >
                .01) {
              moves = true;
            } else {
              stationary = true;
            }
            final start = animatedMeshVertex(f, v, id, 0);
            expect(start.x, closeTo(v.x, .00001));
            expect(start.y, closeTo(v.y, .00001));
            expect(start.z, closeTo(v.z, .00001));
          }
        }
        expect(moves, isTrue, reason: id);
        expect(stationary, isTrue, reason: id);
      }
    },
  );
  testWidgets('All 79 food models render in the preview without exceptions', (
    t,
  ) async {
    for (final id in ids) {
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
