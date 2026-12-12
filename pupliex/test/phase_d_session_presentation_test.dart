import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/question_views.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/screens/result_screen.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

import 'phase5_session_test.dart' show TestSpeaker;

void main() {
  testWidgets(
    'Native wrong scene tap reveals distinct correction markers, without awarding XP in the view',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      store.updateSettings(haptics: false, autoSpeak: false);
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
      final q = engine.make(QType.sceneHunt, repo.word('t001_06')!)!;
      final answers = <bool>[];
      t.view.physicalSize = const Size(412, 915);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        Provider<Speaker>.value(
          value: TestSpeaker(store),
          child: MaterialApp(
            theme: pupilexTheme(Brightness.dark),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: buildQuestionView(
                  q,
                  answers.add,
                  builder: engine,
                  onUnavailable: () => fail('unexpected skip'),
                  attemptKey: 1,
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final surface = find.byKey(const ValueKey('scene:mesh-target'));
      await t.ensureVisible(surface);
      await t.pumpAndSettle();
      final rect = t.getRect(surface);
      final point = meshForTopic('t001')!.visiblePoint('t001_07')!;
      expect(meshForTopic('t001')!.pick(point), 't001_07');
      final tap = Offset(
        rect.left + point.dx / MeshWorld.canvasSize.width * rect.width,
        rect.top + point.dy / MeshWorld.canvasSize.height * rect.height,
      );
      expect((Offset.zero & const Size(412, 915)).contains(tap), isTrue);
      await t.tapAt(tap);
      await t.pumpAndSettle();
      expect(answers, [false]);
      expect(find.byKey(const ValueKey('scene:wrong-tap')), findsOneWidget);
      expect(find.byKey(const ValueKey('scene:correct-ring')), findsOneWidget);
      expect(store.xp, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await store.flush();
      store.dispose();
    },
  );
  testWidgets(
    'Reduced-motion result shows exact XP, stars, badge and level without mutating rewards',
    (t) async {
      final summary = SessionSummary(
        planned: 10,
        attempted: 10,
        correct: 9,
        skipped: 0,
        recovered: 1,
        xp: 105,
        elapsedSeconds: 45,
        bestCombo: 4,
        levelBefore: 1,
        levelAfter: 2,
        levelFraction: .1,
        badges: [badgeDefs.first],
      );
      await t.pumpWidget(
        MaterialApp(
          theme: pupilexTheme(Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: ResultScreen(summary: summary, onAgain: () {}, onDone: () {}),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('+105 XP'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
      await t.scrollUntilVisible(
        find.text('First Steps'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('First Steps'), findsOneWidget);
      expect(summary.xp, 105);
      expect(t.takeException(), isNull);
    },
  );
}
