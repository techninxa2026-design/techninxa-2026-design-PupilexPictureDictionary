import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/family_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id) =>
    Word(id: id, label: '', text: id, kind: 'word', page: 0, topicId: 't018');
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
    )
    .join('|');

Set<String> _parents(FamilyScene scene, String child) => scene.links
    .where((e) => e.kind == FamilyLinkKind.parent && e.to == child)
    .map((e) => e.from)
    .toSet();
Set<String> _targets(FamilyScene scene) => scene.nodes
    .where((n) => n.mark == FamilyMark.target)
    .map((n) => n.key)
    .toSet();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All 32 family IDs register unique finite geometry and valid graph links',
    () {
      expect(familyMeshIds, {
        for (var i = 1; i <= 22; i++)
          if (i != 7) 't018_0$i',
        for (var i = 23; i <= 33; i++) 't018_1$i',
      });
      expect(meshCollections['t018'], familyMeshIds);
      expect(meshStudyTopicIds, contains('t018'));
      final signatures = <String>{};
      for (final id in familyMeshIds) {
        final scene = familyStudyScene(id)!;
        final keys = scene.nodes.map((n) => n.key).toSet();
        expect(keys.length, scene.nodes.length, reason: id);
        expect(_targets(scene), isNotEmpty, reason: id);
        expect(
          scene.links.every(
            (e) =>
                keys.contains(e.from) && keys.contains(e.to) && e.from != e.to,
          ),
          isTrue,
          reason: id,
        );
        expect(hasMeshObject(_word(id)), isTrue, reason: id);
        final faces = objectFaces(_word(id));
        expect(faces.length, greaterThan(100), reason: id);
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
        expect(identical(faces, familyMeshFaces(id)), isTrue);
        expect(signatures.add(_signature(faces)), isTrue, reason: id);
      }
      expect(familyStudyScene('t018_07'), isNull);
      expect(familyMeshFaces('t018_07'), isEmpty);
      expect(hasMeshObject(_word('t018_07')), isFalse);
    },
  );
  test('Half siblings share exactly one parent; step siblings share none', () {
    for (final id in ['t018_129', 't018_130']) {
      final s = familyStudyScene(id)!;
      expect(_parents(s, 'self').intersection(_parents(s, 'sibling')), {
        'shared',
      });
      expect(_parents(s, 'self').length, 2);
      expect(_parents(s, 'sibling').length, 2);
    }
    for (final id in ['t018_132', 't018_133']) {
      final s = familyStudyScene(id)!;
      expect(_parents(s, 'self').intersection(_parents(s, 'sibling')), isEmpty);
      expect(s.links.where((e) => e.kind == FamilyLinkKind.partner).length, 1);
    }
  });
  test('Grandparent, cousin, niece and in-law targets are connected by the correct relationship path', () {
    final grandparents = familyStudyScene('t018_01')!;
    expect(_targets(grandparents), {'gm', 'gf'});
    expect(_parents(grandparents, 'parent'), {'gm', 'gf'});
    expect(_parents(grandparents, 'self'), {'parent'});
    final cousin = familyStudyScene('t018_012')!;
    expect(_parents(cousin, 'parent'), _parents(cousin, 'relative'));
    expect(_parents(cousin, 'self'), {'parent'});
    expect(_parents(cousin, 'cousin'), {'relative'});
    final niece = familyStudyScene('t018_017')!;
    expect(_parents(niece, 'self'), _parents(niece, 'sibling'));
    expect(_parents(niece, 'child'), {'sibling'});
    final inlaw = familyStudyScene('t018_013')!;
    expect(_targets(inlaw), {'parent'});
    expect(_parents(inlaw, 'spouse'), {'parent'});
    expect(
      inlaw.links.any(
        (e) =>
            e.from == 'self' &&
            e.to == 'spouse' &&
            e.kind == FamilyLinkKind.partner,
      ),
      isTrue,
    );
  });
  test('Partnership states are explicitly distinct', () {
    expect(
      familyStudyScene('t018_123')!.links.single.kind,
      FamilyLinkKind.partner,
    );
    expect(
      familyStudyScene('t018_124')!.links.single.kind,
      FamilyLinkKind.formerPartner,
    );
    final remarried = familyStudyScene('t018_127')!;
    expect(remarried.links.map((e) => e.kind).toSet(), {
      FamilyLinkKind.partner,
      FamilyLinkKind.formerPartner,
    });
    expect(_targets(remarried), {'person', 'current'});
  });
  test('Contextual family models remain excluded from graded images', () async {
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t018'],
        },
      ],
      'topics': [
        {
          'id': 't018',
          'unit': 'u',
          'title': 'Family',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final id in familyMeshIds)
              {
                'id': id,
                'label': '',
                'text': id,
                'kind': 'word',
                'page': 0,
                'hx': .5,
                'hy': .5,
              },
          ],
        },
      ],
    });
    final approvals = await PictureApprovals.load(repo);
    expect(approvals.ids.intersection(familyMeshIds), isEmpty);
  });
  testWidgets(
    'All family scenes paint and inspector provides its relationship legend',
    (t) async {
      for (final id in familyMeshIds) {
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
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: MeshObjectInspector(word: _word('t018_129'))),
        ),
      );
      expect(find.text(familyStudyLegend), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
