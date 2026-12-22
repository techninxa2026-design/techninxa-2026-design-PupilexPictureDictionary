import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/theme/motion_prefs.dart';
import 'package:pupliex/theme/haptic_prefs.dart';
import 'package:pupliex/widgets/pip_mascot.dart';
import 'package:pupliex/widgets/skeleton.dart';
import 'package:pupliex/widgets/common.dart' show PulseDot;
import 'package:pupliex/widgets/motion.dart';
import 'package:pupliex/widgets/px_button.dart';

void main() {
  test('All section 8 durations are explicit', () {
    expect(
      [
        MotionPrefs.buttonPress,
        MotionPrefs.navChange,
        MotionPrefs.listEnter,
        MotionPrefs.listStagger,
        MotionPrefs.hotspotPulse,
        MotionPrefs.hotspotSelect,
        MotionPrefs.optionCorrect,
        MotionPrefs.wrongShake,
        MotionPrefs.feedbackSheet,
        MotionPrefs.comboPop,
        MotionPrefs.letterFlight,
        MotionPrefs.cardFlip,
        MotionPrefs.memoryMatch,
        MotionPrefs.streakIncrement,
        MotionPrefs.xpGain,
        MotionPrefs.levelUp,
        MotionPrefs.badgeUnlock,
        MotionPrefs.resultStar,
        MotionPrefs.resultStarStagger,
        MotionPrefs.imageReveal,
        MotionPrefs.pipIdle,
        MotionPrefs.reducedFade,
      ].map((d) => d.inMilliseconds).toList(),
      [
        120,
        320,
        320,
        40,
        1600,
        480,
        300,
        400,
        280,
        250,
        220,
        480,
        420,
        700,
        600,
        1200,
        700,
        450,
        150,
        200,
        200,
        80,
      ],
    );
  });
  testWidgets(
    'Pip, skeleton and pulse stop for reduced motion, hidden tabs and app pause',
    (t) async {
      Future<void> mount({bool reduced = false, bool visible = true}) =>
          t.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: MediaQueryData(disableAnimations: reduced),
                child: TickerMode(
                  enabled: visible,
                  child: const Scaffold(
                    body: Column(
                      children: [
                        PipMascot(),
                        PxSkeleton(height: 30),
                        PulseDot(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
      await mount();
      await t.pump(const Duration(milliseconds: 100));
      expect(t.binding.hasScheduledFrame, isTrue);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await t.pump();
      await t.pump(const Duration(seconds: 9));
      expect(t.binding.transientCallbackCount, 0);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(t.binding.hasScheduledFrame, isTrue);
      await mount(visible: false);
      await t.pump(const Duration(seconds: 9));
      expect(t.binding.transientCallbackCount, 0);
      await mount(reduced: true);
      await t.pump(const Duration(seconds: 9));
      expect(t.binding.transientCallbackCount, 0);
      await t.pumpWidget(const SizedBox());
      await t.pump();
      expect(t.takeException(), isNull);
    },
  );
  testWidgets('Reduced entrance has no travel and completes 80ms fade', (
    t,
  ) async {
    await t.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: StaggeredArrival(index: 3, child: Text('Entry')),
          ),
        ),
      ),
    );
    final opacity = find
        .ancestor(of: find.text('Entry'), matching: find.byType(Opacity))
        .first;
    final translation = find
        .descendant(
          of: find.byType(StaggeredArrival),
          matching: find.byType(Transform),
        )
        .first;
    expect(t.widget<Opacity>(opacity).opacity, 0);
    expect(t.widget<Transform>(translation).transform.getTranslation().y, 0);
    await t.pump(const Duration(milliseconds: 80));
    expect(t.widget<Opacity>(opacity).opacity, 1);
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'Haptics toggle independent of reduced motion and never blocks keycap action',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      store.updateSettings(haptics: false, soundEffects: false);
      final calls = <String>[];
      var presses = 0;
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          calls.add(call.arguments.toString());
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      late BuildContext ctx;
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: store,
          child: MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: Scaffold(
                body: Builder(
                  builder: (context) {
                    ctx = context;
                    return PxButton(label: 'Press', onTap: () => presses++);
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Press'));
      await t.pumpAndSettle();
      expect(presses, 1);
      expect(calls, isEmpty);
      store.updateSettings(haptics: true);
      await t.pump();
      await t.tap(find.text('Press'));
      await t.pumpAndSettle();
      expect(presses, 2);
      expect(calls, ['HapticFeedbackType.selectionClick']);
      HapticPrefs.play(ctx, PxHaptic.light);
      HapticPrefs.play(ctx, PxHaptic.medium);
      HapticPrefs.play(ctx, PxHaptic.heavy);
      await t.pump();
      expect(calls, [
        'HapticFeedbackType.selectionClick',
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.mediumImpact',
        'HapticFeedbackType.heavyImpact',
      ]);
      await t.pumpWidget(const SizedBox());
      await t.pump();
      await store.flush();
      store.dispose();
    },
  );
}
