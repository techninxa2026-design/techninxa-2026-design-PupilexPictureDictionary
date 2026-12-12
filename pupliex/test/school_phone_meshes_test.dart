import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/school_phone_meshes.dart';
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
  test('Every source-mapped School and Telephone entry has unique finite geometry', () {
    expect(schoolMeshIds, {
      for (final n in [1, 2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 18])
        't003_0$n',
    });
    expect(phoneMeshIds, {for (var n = 1; n <= 16; n++) 't006_0$n'});
    final signatures = <String>{};
    for (final id in {...schoolMeshIds, ...phoneMeshIds}) {
      final word = _word(id), faces = schoolPhoneFaces(id);
      expect(faces.length, greaterThan(10), reason: id);
      expect(hasMeshObject(word), isTrue, reason: id);
      expect(objectFaces(word), same(faces), reason: id);
      expect(faces.every((f) => f.wordId == id), isTrue, reason: id);
      expect(
        faces
            .expand((f) => f.vertices)
            .every((p) => p.x.isFinite && p.y.isFinite && p.z.isFinite),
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
    }
    expect(schoolPhoneFaces('t003_06'), isEmpty);
    expect(schoolPhoneFaces('t006_017'), isEmpty);
    expect(meshStudyTopicIds, containsAll(['t003', 't006']));
  });
  testWidgets(
    'School and telephone study dioramas render in the native preview',
    (t) async {
      for (final id in {...schoolMeshIds, ...phoneMeshIds}) {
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
