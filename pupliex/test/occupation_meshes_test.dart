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
  test('Occupation inventory resolves to finite geometry', () {
    expect(occupationIds, {
      't103_01',
      't103_02',
      't103_03',
      't103_04',
      't103_05',
      't103_06',
      't103_07',
      't103_08',
      't103_09',
      't103_011',
      't103_012',
      't103_013',
      't103_014',
      't103_015',
      't103_016',
      't103_117',
      't103_118',
      't103_119',
      't103_120',
      't103_121',
      't103_122',
      't103_123',
      't103_124',
      't103_125',
      't103_126',
      't103_127',
      't103_128',
      't103_129',
      't103_130',
      't103_131',
      't103_132',
      't104_033',
      't104_035',
      't104_036',
      't104_037',
      't104_039',
      't104_040',
      't104_041',
      't104_042',
      't104_043',
      't104_044',
      't104_045',
      't104_046',
      't104_047',
      't104_048',
      't104_149',
      't104_150',
      't104_151',
      't104_152',
      't104_153',
      't104_154',
      't104_155',
      't104_156',
      't104_157',
      't104_159',
      't104_160',
      't104_161',
      't104_162',
      't104_163',
      't104_164',
      't105_0A',
      't105_0B',
      't105_0C',
      't105_0D',
      't105_0E',
      't105_0F',
      't105_0G',
      't105_0I',
      't105_0J',
      't105_0K',
      't105_0L',
      't106_0A',
      't106_0B',
      't106_0C',
      't106_0D',
      't106_0E',
      't106_0F',
      't106_0G',
      't106_0H',
      't111_01',
      't111_02',
      't111_03',
      't111_04',
      't111_05',
      't111_06',
      't111_07',
      't111_08',
      't111_09',
      't111_010',
      't111_011',
      't111_012',
      't111_013',
      't111_014',
      't111_015',
      't111_016',
      't111_017',
      't111_018',
      't111_019',
      't111_020',
      't111_021',
      't111_022',
      't111_023',
      't111_024',
    });
    expect(meshCollections['t103'], jobAHIds);
    expect(meshCollections['t104'], jobHWIds);
    expect(meshCollections['t105'], jobSkillIds);
    expect(meshCollections['t106'], jobSearchIds);
    expect(meshCollections['t111'], jobSafetyIds);
    final seen = <String>{};
    for (final id in occupationIds) {
      final w = Word(
        id: id,
        label: '',
        text: id,
        kind: occupationActionIds.contains(id) ? 'action' : 'word',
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
  test('Job actions animate', () {
    for (final id in occupationActionIds) {
      expect(hasContextAction(id), isTrue);
      expect(
        sig(occupationActionFaces(id, 0)),
        isNot(sig(occupationActionFaces(id, .4))),
        reason: id,
      );
    }
  });
}
