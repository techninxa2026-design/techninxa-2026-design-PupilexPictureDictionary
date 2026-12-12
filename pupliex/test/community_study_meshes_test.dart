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
void main() {
  test('All civic models are registered with distinct finite geometry', () {
    expect(communityStudyIds, {
      't073_01',
      't073_02',
      't073_03',
      't073_04',
      't073_05',
      't073_06',
      't073_07',
      't073_08',
      't073_09',
      't073_010',
      't073_011',
      't073_012',
      't073_013',
      't073_014',
      't074_01',
      't074_02',
      't074_03',
      't074_04',
      't074_05',
      't074_06',
      't074_07',
      't074_08',
      't074_09',
      't075_0A',
      't075_0B',
      't075_0C',
      't075_0D',
      't075_0E',
      't075_0F',
      't075_0G',
      't075_0H',
      't076_01',
      't076_02',
      't076_03',
      't076_04',
      't076_05',
      't076_06',
      't076_07',
      't076_08',
      't076_09',
      't076_110',
      't076_111',
      't076_112',
      't076_113',
      't076_114',
      't076_115',
      't076_116',
      't076_117',
      't087_01',
      't087_02',
      't087_03',
      't087_04',
      't087_05',
      't087_06',
      't087_07',
      't087_08',
      't087_09',
      't087_0A',
      't087_0B',
      't087_0C',
      't087_0D',
      't087_0E',
      't087_0F',
      't087_0G',
      't087_0H',
      't094_15',
      't094_17',
    });
    expect(meshCollections['t073'], lawStudyIds);
    expect(meshCollections['t074'], crimeStudyIds);
    expect(meshCollections['t075'], publicSafetyIds);
    expect(meshCollections['t076'], disasterStudyIds);
    expect(meshCollections['t087'], citizenshipIds);
    expect(meshCollections['t094'], continentStudyIds);
    final seen = <String>{};
    for (final id in communityStudyIds) {
      final w = Word(
        id: id,
        label: '',
        text: id,
        kind: communityActionIds.contains(id) ? 'action' : 'word',
        page: 0,
        topicId: id.split('_').first,
      );
      final f = objectFaces(w);
      expect(hasMeshObject(w), isTrue, reason: id);
      expect(f, isNotEmpty, reason: id);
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
  test('Civic action geometry changes', () {
    for (final id in communityActionIds) {
      expect(hasContextAction(id), isTrue);
      expect(
        sig(communityActionFaces(id, 0)),
        isNot(sig(communityActionFaces(id, .4))),
        reason: id,
      );
    }
  });
}
