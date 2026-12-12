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
  test('All 82 sports and venue models have distinct finite geometry', () {
    expect(sportsVenueIds, {
      't115_01',
      't115_02',
      't115_03',
      't115_04',
      't115_05',
      't115_06',
      't115_07',
      't115_08',
      't115_09',
      't115_010',
      't115_011',
      't115_012',
      't115_013',
      't115_014',
      't115_015',
      't115_016',
      't115_017',
      't115_018',
      't115_019',
      't115_020',
      't115_021',
      't115_022',
      't115_023',
      't115_024',
      't115_025',
      't115_026',
      't115_027',
      't119_0A',
      't119_0B',
      't119_0C',
      't119_0D',
      't119_0E',
      't119_0F',
      't119_0H',
      't119_0I',
      't119_0J',
      't119_0K',
      't119_0L',
      't120_01',
      't120_02',
      't120_03',
      't120_04',
      't120_05',
      't120_06',
      't120_07',
      't120_08',
      't120_09',
      't120_010',
      't120_011',
      't120_012',
      't120_013',
      't120_014',
      't120_015',
      't121_01',
      't121_02',
      't121_03',
      't121_04',
      't121_05',
      't121_06',
      't121_07',
      't121_08',
      't121_09',
      't121_010',
      't121_012',
      't121_013',
      't121_014',
      't121_015',
      't121_016',
      't121_017',
      't121_018',
      't122_01',
      't122_02',
      't122_03',
      't122_04',
      't122_05',
      't122_06',
      't122_07',
      't122_08',
      't122_09',
      't122_010',
      't122_011',
      't122_012',
    });
    expect(meshCollections['t115'], venueIds);
    expect(meshCollections['t119'], sportVerbIds);
    expect(meshCollections['t120'], teamSportIds);
    expect(meshCollections['t121'], individualSportIds);
    expect(meshCollections['t122'], winterWaterSportIds);
    final seen = <String>{};
    for (final id in sportsVenueIds) {
      final w = Word(
        id: id,
        label: '',
        text: id,
        kind: sportVerbIds.contains(id) ? 'action' : 'word',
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
  test('Sports action geometry changes', () {
    for (final id in sportVerbIds) {
      expect(hasContextAction(id), isTrue);
      expect(
        sig(sportsVenueActionFaces(id, 0)),
        isNot(sig(sportsVenueActionFaces(id, .4))),
        reason: id,
      );
    }
  });
}
