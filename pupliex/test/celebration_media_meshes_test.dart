import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/city_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

void main() {
  test(
    'All 34 entertainment and holiday models have distinct finite geometry',
    () {
      expect(celebrationMediaIds, {
        't126_01',
        't126_02',
        't126_03',
        't126_04',
        't126_05',
        't126_06',
        't126_07',
        't126_08',
        't126_09',
        't126_010',
        't126_011',
        't126_012',
        't126_117',
        't126_118',
        't126_119',
        't126_120',
        't126_121',
        't126_123',
        't126_124',
        't126_125',
        't127_02',
        't127_03',
        't127_04',
        't127_05',
        't127_08',
        't127_09',
        't127_010',
        't127_011',
        't127_012',
        't127_015',
        't127_016',
        't127_017',
        't127_018',
        't127_019',
      });
      expect(meshCollections['t126'], entertainmentIds);
      expect(meshCollections['t127'], holidayIds);
      expect(celebrationMediaFaces('t127_01'), isEmpty);
      final seen = <String>{};
      for (final id in celebrationMediaIds) {
        final w = Word(
          id: id,
          label: '',
          text: id,
          kind: 'word',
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
        expect(
          seen.add(
            f
                .map(
                  (p) =>
                      p.color.toARGB32().toString() +
                      p.vertices
                          .map((v) => [v.x, v.y, v.z].join(','))
                          .join(';'),
                )
                .join('|'),
          ),
          isTrue,
          reason: id,
        );
      }
    },
  );
}
