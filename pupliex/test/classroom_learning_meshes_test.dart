import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/classroom_learning_meshes.dart';
import 'package:pupliex/worlds/kitchen_screen.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';

import 'phase3_engine_test.dart' show makeRepo;

Word _word(String id) => Word(
  id: id,
  label: '',
  text: id,
  kind: 'word',
  page: 0,
  topicId: id.split('_').first,
);
String _signature(List<MeshFace> faces) => faces
    .map(
      (f) =>
          '${f.color.toARGB32()}:${f.vertices.map((v) => '${v.x},${v.y},${v.z}').join(';')}',
    )
    .join('|');

class _SilentSpeaker extends Speaker {
  _SilentSpeaker(super.store);
  @override
  Future<void> say(String text, {bool slow = false}) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ids = {
    ...classroomExtraIds,
    ...studyingMeshIds,
    ...conversationMeshIds,
  };
  test('All supplemental classroom, studying and conversation models have distinct finite geometry', () {
    expect(classroomExtraIds.length, 23);
    expect(studyingMeshIds.length, 11);
    expect(conversationMeshIds.length, 7);
    expect(ids.length, 41);
    final signatures = <String>{};
    for (final id in ids) {
      final w = _word(id), faces = classroomLearningFaces(id);
      expect(faces.length, greaterThan(10), reason: id);
      expect(hasMeshObject(w), isTrue, reason: id);
      expect(objectFaces(w), same(faces), reason: id);
      expect(faces.every((f) => f.wordId == id), isTrue, reason: id);
      expect(
        faces
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
        reason: id,
      );
      expect(signatures.add(_signature(faces)), isTrue, reason: id);
    }
    expect(hasMeshObject(_word('t001_01')), isTrue);
    expect(objectFaces(_word('t001_01')), isNotEmpty);
    expect(classroomLearningFaces('t001_unknown'), isEmpty);
    expect(meshStudyTopicIds, containsAll(['t001', 't004', 't005']));
  });
  test('Every authored action changes geometry between sampled poses', () {
    final actions = ids.where(hasClassroomAction).toList();
    expect(actions.length, 24);
    for (final id in actions) {
      final poses = [
        for (final p in [0.0, .25, .5, .75, 1.0])
          classroomLearningFaces(id, phase: p),
      ];
      expect(poses.map(_signature).toSet().length, greaterThan(1), reason: id);
      expect(
        poses
            .expand((fs) => fs)
            .expand((f) => f.vertices)
            .every((v) => v.x.isFinite && v.y.isFinite && v.z.isFinite),
        isTrue,
        reason: id,
      );
      expect(meshActionLabel(id), isNotNull);
    }
  });
  testWidgets(
    'Supplemental artwork and action poses render in native preview',
    (t) async {
      for (final id in ids) {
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
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 180,
                child: CustomPaint(
                  painter: MeshObjectPainter(
                    classroomLearningFaces('t001_0A'),
                    action: 't001_0A',
                    actionPhase: .5,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'Classroom keeps the original scene and exposes supplemental model collection',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load(), repo = makeRepo();
      store.updateSettings(autoSpeak: false, haptics: false);
      final topic = Topic(
        id: 't001',
        unitId: 'everyday',
        title: 'Classroom',
        emoji: '',
        pages: const [],
        words: [_word('t001_01'), _word('t001_02'), _word('t001_0A')],
      );
      await t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Repository>.value(value: repo),
            ChangeNotifierProvider<ProgressStore>.value(value: store),
            Provider<Speaker>.value(value: _SilentSpeaker(store)),
            Provider<PictureApprovals>.value(
              value: const PictureApprovals.empty(),
            ),
          ],
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: MeshWorldScreen(topic: topic),
          ),
        ),
      );
      await t.pump();
      expect(find.byKey(const ValueKey('t001-mesh')), findsOneWidget);
      await t.tap(find.byTooltip('Show all 3D models'));
      await t.pump();
      expect(find.byKey(const ValueKey('model:t001_02')), findsOneWidget);
      expect(find.byKey(const ValueKey('model:t001_0A')), findsOneWidget);
      await t.tap(find.byTooltip('Show interactive scene'));
      await t.pump();
      expect(find.byKey(const ValueKey('t001-mesh')), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await store.flush();
    },
  );
}
