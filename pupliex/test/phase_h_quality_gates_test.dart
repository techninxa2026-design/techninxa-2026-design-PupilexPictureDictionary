import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/app_shell.dart';
import 'package:pupliex/screens/home_screen.dart';
import 'package:pupliex/screens/library_screen.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';
import 'package:pupliex/screens/progress_screen.dart';
import 'package:pupliex/screens/session_screen.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/theme/app_theme.dart';

import 'phase3_engine_test.dart' show makeRepo;
import 'phase5_session_test.dart' show TestSpeaker;

void main() {
  late ProgressStore store;
  late Repository repo;
  late TestSpeaker voice;
  late SessionBuilder engine;
  Future<void> setup() async {
    SharedPreferences.setMockInitialValues({});
    store = await ProgressStore.load();
    store.completeOnboarding(name: 'Alex', avatar: 'A', goal: 60);
    store.updateSettings(haptics: false, soundEffects: false, autoSpeak: false);
    repo = makeRepo();
    voice = TestSpeaker(store);
    engine = SessionBuilder(repo, store, rnd: Random(2));
  }

  Widget host(Widget child, Brightness brightness) => MultiProvider(
    providers: [
      ChangeNotifierProvider<ProgressStore>.value(value: store),
      Provider<Repository>.value(value: repo),
      Provider<Speaker>.value(value: voice),
      Provider<PictureApprovals>.value(value: const PictureApprovals.empty()),
    ],
    child: MaterialApp(
      theme: pupilexTheme(brightness),
      builder: (context, c) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: const TextScaler.linear(2),
        ),
        child: c!,
      ),
      home: child,
    ),
  );
  void screen(WidgetTester t, Size size) {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  Future<void> clear(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        f,
        120,
        maxScrolls: 30,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  testWidgets(
    'Shell builds tabs lazily and preserves library search when switching',
    (t) async {
      await setup();
      screen(t, const Size(412, 915));
      await t.pumpWidget(host(const AppShell(), Brightness.dark));
      await t.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      for (final type in [LibraryScreen, PracticeHubScreen, ProgressScreen]) {
        expect(find.byType(type, skipOffstage: false), findsNothing);
      }
      await tap(t, find.byKey(const ValueKey('nav:Library')));
      await t.enterText(find.byType(TextField), 'kitten');
      await t.pumpAndSettle();
      await tap(t, find.byKey(const ValueKey('nav:Progress')));
      await tap(t, find.byKey(const ValueKey('nav:Library')));
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        'kitten',
      );
      expect(find.byType(PracticeHubScreen, skipOffstage: false), findsNothing);
      expect(t.takeException(), isNull);
      await clear(t);
    },
  );
  for (final size in [
    const Size(360, 640),
    const Size(412, 915),
    const Size(600, 900),
    const Size(640, 360),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'Session correct/wrong feedback at ${size.width}x${size.height}, ${brightness.name}, 200 percent',
        (t) async {
          await setup();
          screen(t, size);
          final handle = t.ensureSemantics();
          try {
            final question = engine.make(QType.listenPick, repo.word('w0')!)!;
            await t.pumpWidget(
              host(
                SessionScreen(builder: engine, questions: () => [question]),
                brightness,
              ),
            );
            await t.pumpAndSettle();
            await tap(t, find.byTooltip('Play pronunciation'));
            await tap(
              t,
              find.text(
                question.options
                    .firstWhere((w) => w.id != question.word.id)
                    .display,
              ),
            );
            expect(find.text('Not quite'), findsOneWidget);
            expect(store.xp, 0);
            final continueButton = find.text('Continue');
            expect(continueButton, findsOneWidget);
            await t.ensureVisible(continueButton);
            await t.pumpAndSettle();
            await t.tap(continueButton);
            await t.pumpAndSettle();
            await tap(t, find.byTooltip('Play pronunciation'));
            await tap(t, find.text(question.word.display));
            expect(find.text('Recovered!'), findsOneWidget);
            expect(
              store.xp,
              0,
            ); // retries are unscored by the locked learning engine
            expect(t.takeException(), isNull);
            await clear(t);
          } finally {
            handle.dispose();
          }
        },
      );
    }
  }
}
