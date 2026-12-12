import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/home_screen.dart';
import 'package:pupliex/screens/progress_screen.dart';
import 'package:pupliex/screens/result_screen.dart';
import 'package:pupliex/screens/session_screen.dart';
import 'package:pupliex/screens/topic_screen.dart' show PictureApprovals;
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/worlds/kitchen_screen.dart';

import '../test/phase3_engine_test.dart' show makeRepo;

class _GoldenVoice extends Speaker {
  _GoldenVoice(super.store);
  @override
  Future<void> say(String text, {bool slow = false}) async {
    available = true;
  }

  @override
  Future<void> stop() async {}
  @override
  void tap() {}
  @override
  void good() {}
  @override
  void bad() {}
  @override
  void celebrate() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final nunito = FontLoader('Nunito')
      ..addFont(rootBundle.load('assets/fonts/Nunito-Variable.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await nunito.load();
    await icons.load();
  });
  final fixed = DateTime(2026, 12, 11, 9);
  for (final brightness in Brightness.values) {
    for (final name in [
      'home',
      'topic',
      'correct',
      'wrong',
      'result',
      'progress',
    ]) {
      testWidgets('golden ${brightness.name} $name', (t) async {
        t.view.physicalSize = const Size(412, 915);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        // This explicit visual-test directory is intentionally outside test/.
        // ignore: invalid_use_of_visible_for_testing_member
        SharedPreferences.setMockInitialValues({});
        final store = await ProgressStore.load(clock: () => fixed);
        store.completeOnboarding(name: 'Alex', avatar: 'A', goal: 60);
        store.updateSettings(autoSpeak: false, haptics: false);
        final repo = makeRepo(), voice = _GoldenVoice(store);
        final engine = SessionBuilder(repo, store, rnd: Random(2));
        final question = engine.make(QType.listenPick, repo.word('w0')!)!;
        final topic = Topic(
          id: 't028',
          unitId: 'housing',
          title: 'A Kitchen',
          emoji: '',
          pages: const [TopicPage(image: 'p001.webp', w: 100, h: 100, book: 1)],
          words: [
            const Word(
              id: 't028_09',
              label: '',
              text: 'refrigerator',
              kind: 'word',
              page: 0,
              topicId: 't028',
            ),
            const Word(
              id: 't028_010',
              label: '',
              text: 'freezer',
              kind: 'word',
              page: 0,
              topicId: 't028',
            ),
          ],
        );
        final screen = switch (name) {
          'home' => Scaffold(
            body: HomeScreen(onLibrary: () {}, asOf: fixed),
          ),
          'topic' => MeshWorldScreen(topic: topic),
          'result' => ResultScreen(
            summary: SessionSummary(
              planned: 10,
              attempted: 10,
              correct: 9,
              skipped: 0,
              recovered: 1,
              xp: 105,
              elapsedSeconds: 60,
              bestCombo: 5,
              levelBefore: 1,
              levelAfter: 2,
              levelFraction: .02,
            ),
            onAgain: () {},
            onDone: () {},
          ),
          'progress' => Scaffold(body: ProgressScreen(asOf: fixed)),
          _ => SessionScreen(
            builder: engine,
            questions: () => [question],
            clock: () => fixed,
          ),
        };
        const capture = ValueKey('golden-capture');
        await t.pumpWidget(
          RepaintBoundary(
            key: capture,
            child: MultiProvider(
              providers: [
                Provider<Repository>.value(value: repo),
                ChangeNotifierProvider<ProgressStore>.value(value: store),
                Provider<Speaker>.value(value: voice),
                Provider<PictureApprovals>.value(
                  value: const PictureApprovals.empty(),
                ),
              ],
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: pupilexTheme(brightness),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    disableAnimations: true,
                    textScaler: TextScaler.noScaling,
                  ),
                  child: child!,
                ),
                home: screen,
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        if (name == 'correct' || name == 'wrong') {
          await t.tap(find.byTooltip('Play pronunciation'));
          await t.pumpAndSettle();
          final answer = name == 'correct'
              ? question.word
              : question.options.firstWhere((w) => w.id != question.word.id);
          final choice = find.text(answer.display);
          await t.ensureVisible(choice);
          await t.pumpAndSettle();
          await t.tap(choice);
          await t.pumpAndSettle();
          expect(
            find.text(name == 'correct' ? 'Nice!' : 'Not quite'),
            findsOneWidget,
          );
        }
        expect(t.takeException(), isNull);
        await expectLater(
          find.byKey(capture),
          matchesGoldenFile('goldens/${brightness.name}_$name.png'),
        );
        await t.pumpWidget(const SizedBox());
        await t.pump();
        await store.flush();
        store.dispose();
      });
    }
  }
}
