import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/vocabulary_editorial.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

void main() {
  test('All 19 reconciled IDs have finite distinct study geometry', () {
    expect(reconciledSourceIds, {
      't002_0B',
      't007_04',
      't010_010',
      't016_026',
      't031_017',
      't031_018',
      't045_03',
      't047_017',
      't052_140',
      't052_141',
      't053_131',
      't053_133',
      't055_05',
      't065_126',
      't067_122',
      't080_012',
      't101_014',
      't125_09',
      't127_01',
    });
    expect(provisionalSourceIds, {
      't002_0B',
      't010_010',
      't016_026',
      't031_017',
      't031_018',
    });
    expect(
      meshReconciliationCollections.values.expand((ids) => ids).toSet(),
      reconciledSourceIds,
    );
    final signatures = <String>{};
    for (final id in reconciledSourceIds) {
      final topic = id.split('_').first,
          w = Word(
            id: id,
            label: '',
            text: id,
            kind: id == 't002_0B' ? 'action' : 'word',
            page: 0,
            topicId: topic,
          );
      expect(meshCollectionIdsForTopic(topic), contains(id));
      expect(hasMeshObject(w), isTrue, reason: id);
      final f = objectFaces(w);
      expect(f, isNotEmpty, reason: id);
      expect(identical(f, reconciledSourceFaces(id)), isTrue);
      expect(
        f.every(
          (p) => p.vertices.every(
            (v) => v.x.isFinite && v.y.isFinite && v.z.isFinite,
          ),
        ),
        isTrue,
        reason: id,
      );
      expect(
        signatures.add(
          f
              .map(
                (p) =>
                    p.color.toARGB32().toString() +
                    p.vertices.map((v) => [v.x, v.y, v.z].join(',')).join(';'),
              )
              .join('|'),
        ),
        isTrue,
        reason: id,
      );
      expect(reconciledSourceStudyNote(id), isNotNull);
      if (provisionalSourceIds.contains(id)) {
        expect(
          reconciledSourceStudyNote(id),
          contains('Source review required'),
        );
      }
    }
  });
  test('Editorial corrections match only exact damaged source labels and preserve stable IDs', () {
    expect(sourceEditorialCorrections.length, 14);
    for (final e in sourceEditorialCorrections.entries) {
      expect(correctedSourceText(e.key, e.value.$1), e.value.$2);
      expect(
        correctedSourceText(e.key, 'already corrected'),
        'already corrected',
      );
    }
    for (final id in provisionalSourceIds) {
      expect(sourceEditorialCorrections.containsKey(id), isFalse);
    }
    final w = Word.fromJson({
      'id': 't052_140',
      'label': '40',
      'text': 'dow tie',
      'kind': 'word',
      'page': 0,
    }, topicId: 't052');
    expect(w.id, 't052_140');
    expect(w.text, 'bow tie');
  });
  test('Example surname action changes geometry without inventing the missing instruction', () {
    expect(hasContextAction('t002_0B'), isTrue);
    expect(
      contextActionFaces('t002_0B', 0).last.vertices.map((v) => v.x).toList(),
      isNot(
        contextActionFaces('t002_0B', 1).last.vertices.map((v) => v.x).toList(),
      ),
    );
  });
}
