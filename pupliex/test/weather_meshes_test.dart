import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/weather_meshes.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't007');

void main() {
  test('Weather collection covers every unambiguous weather ID with unique finite geometry', () {
    final expected = {
      for (var n = 1; n <= 21; n++)
        if (n != 4) 't007_0$n',
    };
    expect(weatherMeshIds, expected);
    final signatures = <String>{};
    for (final id in expected) {
      final word = _word(id), faces = weatherMeshFaces(id);
      expect(faces.length, greaterThan(10), reason: id);
      expect(hasMeshObject(word), isTrue, reason: id);
      expect(objectFaces(word), same(faces));
      expect(faces.every((f) => f.wordId == id), isTrue);
      expect(
        faces
            .expand((f) => f.vertices)
            .every((p) => p.x.isFinite && p.y.isFinite && p.z.isFinite),
        isTrue,
      );
      final signature = faces
          .map(
            (f) =>
                '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
          )
          .join('|');
      expect(signatures.add(signature), isTrue, reason: id);
    }
    expect(weatherMeshFaces('t007_04'), isEmpty);
    expect(hasMeshObject(_word('t007_04')), isTrue);
    expect(objectFaces(_word('t007_04')), isNotEmpty);
    expect(hasMeshObject(_word('t007_unknown')), isFalse);
    expect(meshStudyTopicIds, contains('t007'));
  });
  testWidgets(
    'Weather models render with native preview without a fallback picture',
    (t) async {
      for (final id in weatherMeshIds) {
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
        expect(find.byType(MeshObjectPreview), findsOneWidget);
      }
    },
  );
}
