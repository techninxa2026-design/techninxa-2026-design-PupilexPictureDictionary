import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/home_screen.dart';
import 'package:pupliex/screens/guided_lesson_screen.dart';
import 'package:pupliex/widgets/px_button.dart';
import 'package:pupliex/widgets/ui_emoji.dart';
import 'package:pupliex/widgets/px_progress.dart';
import 'package:pupliex/theme/tokens.dart';
import 'package:pupliex/widgets/pip_mascot.dart';
import 'package:pupliex/widgets/phase_b_motion.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/screens/splash_screen.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/theme/app_theme.dart';

import 'phase3_engine_test.dart' show makeRepo;

class _PhaseBTestSpeaker extends Speaker {
  _PhaseBTestSpeaker(super.store);
  @override
  Future<void> stop() async {}
  @override
  Future<void> say(String text, {bool slow = false}) async {
    available = true;
  }
}

void main() {
  testWidgets('splash finishes within 1200ms and skips movement when reduced', (
    t,
  ) async {
    Widget host(bool reduced) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: child!,
      ),
      home: const SplashGate(child: Scaffold(body: Text('Ready'))),
    );
    await t.pumpWidget(host(false));
    expect(find.text('pupilex'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1000));
    await t.pump(const Duration(milliseconds: 200));
    expect(find.text('Ready'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(host(true));
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('pupilex'), findsNothing);
  });

  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'home practice layout: ${brightness.name} text scale $scale',
        (t) async {
          t.view.physicalSize = const Size(412, 915);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          SharedPreferences.setMockInitialValues({});
          final store = await ProgressStore.load(), repo = makeRepo();
          store.completeOnboarding(name: 'Student', avatar: '🦊', goal: 60);
          store.updateSettings(haptics: false, autoSpeak: false);
          await t.pumpWidget(
            MultiProvider(
              providers: [
                Provider<Repository>.value(value: repo),
                ChangeNotifierProvider<ProgressStore>.value(value: store),
                Provider<Speaker>.value(value: _PhaseBTestSpeaker(store)),
                Provider<PictureApprovals>.value(
                  value: const PictureApprovals.empty(),
                ),
              ],
              child: MaterialApp(
                theme: pupilexTheme(brightness),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: TextScaler.linear(scale),
                    disableAnimations: true,
                  ),
                  child: child!,
                ),
                home: Scaffold(body: HomeScreen(onLibrary: () {})),
              ),
            ),
          );
          await t.pumpAndSettle();
          final ring = t.widget<PxRing>(
            find.byKey(const ValueKey('home:goal-ring')),
          );
          expect(ring.value, 0);
          for (final background in [PxTokens.indigo, PxTokens.indigoDeep]) {
            final track = Color.alphaBlend(ring.trackColor!, background);
            expect(
              PxTokens.contrast(track, background),
              greaterThanOrEqualTo(3),
            );
          }
          final target = find.byKey(
            ValueKey(
              scale == 1 ? 'home-practice-bento' : 'home-practice-stacked',
            ),
          );
          await t.scrollUntilVisible(
            target,
            180,
            scrollable: find.byType(Scrollable).first,
          );
          await t.pumpAndSettle();
          expect(target, findsOneWidget);
          expect(find.text('Review vocabulary'), findsOneWidget);
          expect(find.text('Daily challenge'), findsOneWidget);
          expect(store.dailyGoal, 60);
          expect(store.xp, 0);
          expect(t.takeException(), isNull);
          await t.pumpWidget(const SizedBox());
          await store.flush();
          store.dispose();
        },
      );
    }
  }
  testWidgets('resume opens saved last topic without granting XP', (t) async {
    SharedPreferences.setMockInitialValues({});
    final store = await ProgressStore.load(), repo = makeRepo();
    store.completeOnboarding(name: 'Student', avatar: '🦊', goal: 60);
    store.updateSettings(haptics: false, autoSpeak: false);
    store.openTopic('t');
    await t.pumpWidget(
      MultiProvider(
        providers: [
          Provider<Repository>.value(value: repo),
          ChangeNotifierProvider<ProgressStore>.value(value: store),
          Provider<Speaker>.value(value: _PhaseBTestSpeaker(store)),
          Provider<PictureApprovals>.value(
            value: const PictureApprovals.empty(),
          ),
        ],
        child: MaterialApp(
          theme: pupilexTheme(Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: Scaffold(body: HomeScreen(onLibrary: () {})),
        ),
      ),
    );
    await t.pumpAndSettle();
    final resume = find.byKey(const ValueKey('home:resume'));
    await t.scrollUntilVisible(
      resume,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await t.ensureVisible(resume);
    await t.pumpAndSettle();
    expect(t.widget<PxButton>(resume).label, 'Continue: Demo');
    expect(
      find.byWidgetPredicate((w) => w is PipMascot && w.mood == PipMood.sleepy),
      findsWidgets,
    );
    await t.tap(resume);
    await t.pumpAndSettle();
    expect(find.byType(GuidedLessonScreen), findsOneWidget);
    expect(store.lastTopicId, 't');
    expect(store.xp, 0);
    await t.pumpWidget(const SizedBox());
    await store.flush();
    store.dispose();
  });

  testWidgets(
    'persisted onboarding profile and chosen goal survive reopening',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final original = await ProgressStore.load();
      original.completeOnboarding(
        name: 'Explorer Ada',
        avatar: '🐼',
        goal: 100,
      );
      original.updateSettings(haptics: false, autoSpeak: false);
      await original.flush();
      original.dispose();
      final store = await ProgressStore.load(), repo = makeRepo();
      await t.pumpWidget(
        Pupilex(
          repo: repo,
          progress: store,
          speaker: _PhaseBTestSpeaker(store),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('See it. Hear it. Own it.'), findsNothing);
      expect(find.text('Hi, Explorer Ada'), findsOneWidget);
      expect(store.avatar, '🐼');
      expect(find.byWidgetPredicate((w) => w is UiEmoji && w.symbol == '🐼'), findsWidgets);
      expect(find.byWidgetPredicate((w) => w is Image && w.image == const AssetImage('assets/ui_emoji/1f43c.png')), findsWidgets);
      expect(find.text('0 / 100 XP'), findsOneWidget);
      expect(store.onboarded, isTrue);
      await t.pumpWidget(const SizedBox());
      await store.flush();
      store.dispose();
    },
  );

  testWidgets(
    'decorative effects stop immediately in reduced motion and hidden tabs',
    (t) async {
      Widget host({required bool reduced, required bool visible}) =>
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
              child: child!,
            ),
            home: Scaffold(
              body: TickerMode(
                enabled: visible,
                child: PhaseBPeriodicMotion(
                  interval: const Duration(seconds: 6),
                  duration: const Duration(milliseconds: 800),
                  initialDelay: const Duration(milliseconds: 200),
                  builder: (context, phase, child) =>
                      Text(phase.toStringAsFixed(2)),
                ),
              ),
            ),
          );
      await t.pumpWidget(host(reduced: false, visible: true));
      expect(find.text('1.00'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 200));
      await t.pump(const Duration(milliseconds: 200));
      expect(find.text('1.00'), findsNothing);
      await t.pumpWidget(host(reduced: true, visible: true));
      expect(find.text('1.00'), findsOneWidget);
      await t.pump(const Duration(seconds: 7));
      expect(find.text('1.00'), findsOneWidget);
      await t.pumpWidget(host(reduced: false, visible: false));
      await t.pump(const Duration(seconds: 7));
      expect(find.text('1.00'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump();
    },
  );

  test('Home activity streak counts one per recorded day, keeps goal streak independent', () async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 12, 10, 12);
    final store = await ProgressStore.load(clock: () => now);
    store.addXp(10);
    store.addXp(5);
    expect(homeActivityStreak(store, now), 1);
    expect(store.streak, 0);
    now = DateTime(2026, 12, 11, 12);
    store.addXp(10);
    expect(homeActivityStreak(store, now), 2);
    expect(store.streak, 0);
    await store.flush();
    store.dispose();
    final restored = await ProgressStore.load(clock: () => now);
    expect(homeActivityStreak(restored, now), 2);
    now = DateTime(2026, 12, 12, 12);
    expect(homeActivityStreak(restored, now), 2);
    now = DateTime(2026, 12, 13, 12);
    expect(homeActivityStreak(restored, now), 0);
    expect(restored.xp, 25);
    restored.dispose();
  });
}

