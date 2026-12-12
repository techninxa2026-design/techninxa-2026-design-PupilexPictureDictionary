import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/widgets/picture_crop.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';
import 'package:pupliex/worlds/utensil_meshes.dart';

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
  test('All 30 complete utensil entries have distinct authored meshes', () {
    expect(utensilMeshIds, utensilArt.keys.toSet());
    expect(utensilMeshIds.length, 30);
    final signatures = <String>{};
    for (final id in utensilMeshIds) {
      final faces = utensilMeshFaces(id);
      expect(faces.length, greaterThan(5), reason: id);
      expect(faces.every((f) => f.wordId == id), isTrue);
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
      );
      final signature = faces
          .map(
            (f) =>
                '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
          )
          .join('|');
      expect(signatures.add(signature), isTrue, reason: id);
      expect(hasMeshObject(_word(id)), isTrue);
    }
    expect(utensilMeshFaces('t045_03'), isEmpty);
  });
  test('Every room has a genuine moving part', () {
    for (final id in [
      't028_023',
      't029_04',
      't030_016',
      't031_06',
      't032_03',
      't001_110',
      't045_018',
      't045_030',
    ]) {
      expect(meshActionLabel(id), isNotNull);
      final faces = objectFaces(_word(id));
      expect(
        faces.any(
          (f) => f.vertices.any((v) {
            final a = animatedMeshVertex(f, v, id, .25);
            return (a.x - v.x).abs() + (a.y - v.y).abs() + (a.z - v.z).abs() >
                .01;
          }),
        ),
        isTrue,
        reason: id,
      );
    }
  });
  test(
    '3D practice excludes legacy-only drawings and picks real mesh targets',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t001'],
          },
        ],
        'topics': [
          {
            'id': 't001',
            'unit': 'u',
            'title': 'Classroom',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (final e in {
                't001_01': 'board',
                't001_06': 'desk',
                't001_07': 'chair',
                't001_18': 'bookcase',
                't001_03': 'student',
              }.entries)
                {
                  'id': e.key,
                  'label': '',
                  'text': e.value,
                  'kind': 'word',
                  'page': 0,
                },
            ],
          },
        ],
      });
      final approvals = await PictureApprovals.load(repo);
      final engine = SessionBuilder(
        repo,
        store,
        nativeArt: true,
        meshArt: true,
        approvedPictures: approvals.ids,
        audioAvailable: false,
      );
      final desk = repo.word('t001_06')!, student = repo.word('t001_03')!;
      expect(engine.visual(desk), isTrue);
      expect(engine.visual(student), isFalse);
      expect(engine.make(QType.pictureQuiz, student), isNull);
      expect(engine.make(QType.wordToPicture, desk), isNotNull);
      final p = meshForTopic('t001')!.visiblePoint(desk.id)!;
      expect(
        engine.sceneHit(
          desk,
          p.dx / MeshWorld.canvasSize.width,
          p.dy / MeshWorld.canvasSize.height,
        ),
        isTrue,
      );
      expect(engine.sceneHit(desk, 0, 0), isFalse);
      await store.flush();
      store.dispose();
    },
  );
  testWidgets('3D-only crop never silently substitutes old flat art', (
    t,
  ) async {
    final desk = _word('t001_06'),
        student = _word('t001_03'),
        missing = _word('t001_unknown');
    final topic = Topic(
      id: 't001',
      unitId: 'u',
      title: 'Classroom',
      emoji: '',
      pages: const [],
      words: [desk, student, missing],
    );
    bool? good, studyOnly, bad;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              SizedBox(
                width: 120,
                child: PictureCrop(
                  topic: topic,
                  word: desk,
                  meshOnly: true,
                  onReady: (v) => good = v,
                ),
              ),
              SizedBox(
                width: 120,
                child: PictureCrop(
                  topic: topic,
                  word: student,
                  meshOnly: true,
                  onReady: (v) => studyOnly = v,
                ),
              ),
              SizedBox(
                width: 120,
                child: PictureCrop(
                  topic: topic,
                  word: missing,
                  meshOnly: true,
                  onReady: (v) => bad = v,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pump();
    expect(good, isTrue);
    expect(studyOnly, isTrue);
    expect(bad, isFalse);
    expect(find.byType(MeshObjectPreview), findsNWidgets(2));
    expect(find.byType(VectorWordArt), findsNothing);
  });
}
