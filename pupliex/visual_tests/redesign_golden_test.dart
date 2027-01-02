import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/home_screen.dart';
import 'package:pupliex/screens/app_shell.dart';
import 'package:pupliex/screens/library_screen.dart';
import 'package:pupliex/screens/settings_screen.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';
import 'package:pupliex/screens/guided_lesson_screen.dart';
import 'package:pupliex/screens/onboarding_screen.dart';
import 'package:pupliex/screens/progress_screen.dart';
import 'package:pupliex/screens/result_screen.dart';
import 'package:pupliex/screens/session_screen.dart';
import 'package:pupliex/screens/topic_screen.dart' show PictureApprovals, TopicScreen;
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/v3/transition/reviewed_bindings.dart';
import '../test/support/reviewed_fixture.dart';
import 'opening_review.dart';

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
  if (const bool.fromEnvironment('PUPILEX_PHASE_F_CANDIDATES')) {
    openingReview();
  }
  final fixed = DateTime(2026, 12, 11, 9);
  for (final brightness in Brightness.values) {
    for (final name in [
      'home',
      'topic',
      'correct',
      'wrong',
      'result',
      'progress',
      if (const bool.fromEnvironment('PUPILEX_PHASE_F_CANDIDATES')) ...[
        'library', 'practice', 'settings', 'discovery', 'onboarding',
        'shell_phone', 'shell_tablet', 'shell_landscape', 'shell_large_text',
      ],
    ]) {
      testWidgets('golden ${brightness.name} $name', (t) async {
        t.view.physicalSize = switch (name) {
          'shell_tablet' => const Size(1024, 900),
          'shell_landscape' => const Size(900, 412),
          'shell_large_text' => const Size(360, 800),
          _ => const Size(412, 915),
        };
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        // This explicit visual-test directory is intentionally outside test/.
        // ignore: invalid_use_of_visible_for_testing_member
        SharedPreferences.setMockInitialValues({});
        final store = await ProgressStore.load(clock: () => fixed);
        store.completeOnboarding(name: 'Alex', avatar: '🦊', goal: 60);
        store.updateSettings(autoSpeak: false, haptics: false);
        final fixture = name == 'topic' ? await t.runAsync(makeReviewedFixture) : null;
        final repo = fixture?.repository ?? makeRepo(), voice = _GoldenVoice(store);
        final engine = SessionBuilder(repo, store, rnd: Random(2));
        final question = engine.make(QType.listenPick, repo.word('w0')!)!;
        final screen = switch (name) {
          'home' => Scaffold(
            body: HomeScreen(onLibrary: () {}, asOf: fixed),
          ),
          'library' => const Scaffold(body: LibraryScreen()),
          'practice' => const Scaffold(body: PracticeHubScreen()),
          'settings' => const SettingsScreen(),
          'discovery' => GuidedLessonScreen(topic: repo.topics.first, words: repo.topics.first.words.take(5).toList()),
          'onboarding' => const OnboardingScreen(),
          'shell_phone' || 'shell_tablet' || 'shell_landscape' || 'shell_large_text' => const AppShell(),
          'topic' => TopicScreen(topic: repo.topics.first),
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
                Provider<Reviewed2DTransition?>.value(value: fixture?.transition),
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
                    textScaler: name == 'shell_large_text' ? const TextScaler.linear(2) : TextScaler.noScaling,
                  ),
                  child: child!,
                ),
                home: screen,
              ),
            ),
          ),
        );
        // Wait for local raster decode in addition to reviewed-scene loading.
        // No network assets or animation clocks are involved.
        for (var i = 0; i < 40; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
          await t.pump(const Duration(milliseconds: 25));
        }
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
        if (name == 'result') {
          final breakdown = find.text('Session breakdown');
          final reward = find.text('Experience earned');
          expect(breakdown, findsOneWidget);
          expect(reward, findsOneWidget);
          expect(t.getTopLeft(breakdown).dy, lessThan(t.getTopLeft(reward).dy));
        }
        if (name == 'shell_large_text') {
          expect(find.byKey(const ValueKey('large-text-navigation')), findsOneWidget);
          for (final label in ['Home', 'Library', 'Practice', 'Progress']) {
            expect(find.byKey(ValueKey('nav:$label')), findsOneWidget);
            expect(find.text(label), findsOneWidget);
          }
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
        if(fixture!=null) { await t.runAsync(fixture.dispose); }
      });
    }
  }
}

