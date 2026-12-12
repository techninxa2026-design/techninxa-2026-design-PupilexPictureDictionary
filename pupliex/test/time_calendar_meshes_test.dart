import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/time_calendar_meshes.dart';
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
  final ids = {...timeMeshIds, ...calendarMeshIds, ...measurementMeshIds};
  test('All 63 time, calendar and measurement IDs route to finite geometry', () {
    expect(timeMeshIds.length, 21);
    expect(calendarMeshIds.length, 31);
    expect(measurementMeshIds.length, 11);
    expect(ids.length, 63);
    final signatures = <String>{};
    for (final id in ids) {
      final word = _word(id), faces = timeCalendarFaces(id);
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
                '${f.color.toARGB32()}:${f.vertices.map((p) => '${p.x},${p.y},${p.z}').join(';')}',
          )
          .join('|');
      expect(signatures.add(signature), isTrue, reason: id);
    }
    expect(meshCollections['t011']!.length, 39);
    expect(timeCalendarFaces('t012_unknown'), isEmpty);
  });
  testWidgets('Representative structured models render in native preview', (
    t,
  ) async {
    for (final id in [
      't012_01',
      't012_121',
      't012_131',
      't012_133',
      't013_08',
      't013_126',
      't013_140',
      't013_141',
      't011_110',
      't011_115',
      't011_117',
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
