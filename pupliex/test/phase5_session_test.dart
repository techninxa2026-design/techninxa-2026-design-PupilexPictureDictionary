import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/core/theme.dart';
import 'package:pupliex/screens/session_screen.dart';
import 'package:pupliex/screens/result_screen.dart';

import 'phase3_engine_test.dart' show makeRepo;

class TestSpeaker extends Speaker {
  TestSpeaker(super.store);
  @override
  Future<void> say(String text, {bool slow = false}) async {
    available = true;
  }

  @override
  Future<void> stop() async {}
  @override
  void good() {}
  @override
  void bad() {}
  @override
  void celebrate() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProgressStore store;
  late Repository repo;
  late SessionBuilder engine;
  late TestSpeaker speaker;
  late DateTime clock;
  Future<void> setup() async {
    SharedPreferences.setMockInitialValues({});
    clock = DateTime(2026, 12, 10, 9);
    store = await ProgressStore.load(clock: () => clock);
    store.updateSettings(autoSpeak: false);
    await store.flush();
    repo = makeRepo();
    engine = SessionBuilder(repo, store, rnd: Random(2));
    speaker = TestSpeaker(store);
  }

  Future<void> cleanup() async {
    await store.flush();
    store.dispose();
  }

  List<Question> make(int n) => [
    for (var i = 0; i < n; i++)
      engine.make(QType.listenPick, repo.word('w$i')!)!,
  ];
  Widget host(
    List<Question> Function() factory, {
    bool timed = false,
    double scale = 1,
    Brightness brightness = Brightness.dark,
    bool reduced = true,
  }) => Provider<Speaker>.value(
    value: speaker,
    child: MaterialApp(
      theme: buildTheme(brightness),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduced,
          textScaler: TextScaler.linear(scale),
        ),
        child: child!,
      ),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SessionScreen(
                    builder: engine,
                    questions: factory,
                    timed: timed,
                    clock: () => clock,
                  ),
                ),
              ),
              child: const Text('Open practice'),
            ),
          ),
        ),
      ),
    ),
  );
  Future<void> tap(WidgetTester t, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        finder,
        180,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await t.ensureVisible(finder);
    await t.pump();
    await t.tap(finder);
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
  }

  test(
    'Ungraded skip preserves mastery and disqualifies perfect bonus',
    () async {
      await setup();
      addTearDown(cleanup);
      final run = SessionRun(store, repo, make(5));
      expect(run.skip(), isTrue);
      expect(run.skippedInitial, 1);
      expect(run.attempted, 0);
      expect(store.progressOf('w0'), isNull);
      for (var i = 0; i < 4; i++) {
        run.answer(true);
        run.advance();
      }
      expect(run.done, isTrue);
      expect(run.initialResolved, 5);
      expect(run.unattempted, 0);
      run.finish();
      expect(store.xp, 45);
      expect(store.perfectSessions, 0);
      expect(run.finish(), isEmpty);
      expect(store.sessions, 1);
    },
  );
  test(
    'Timed interruption retains earned XP and cannot finish twice',
    () async {
      await setup();
      addTearDown(cleanup);
      final run = SessionRun(store, repo, make(5));
      run.answer(true);
      run.advance();
      expect(run.finish(), isEmpty);
      expect(run.finished, isFalse);
      run.finish(timed: true);
      expect(run.unattempted, 4);
      expect(store.xp, 10);
      run.finish(timed: true);
      expect(store.sessions, 1);
    },
  );
  test('Result summary distinguishes wrong, skipped and unanswered', () {
    final s = SessionSummary(
      planned: 10,
      attempted: 4,
      correct: 3,
      skipped: 2,
      recovered: 1,
      xp: 30,
      elapsedSeconds: 60,
      timedOut: true,
    );
    expect(s.wrong, 1);
    expect(s.remaining, 4);
    expect(s.accuracy, .75);
    expect(s.stars, 2);
    expect(s.perfect, isFalse);
  });
  testWidgets('Feedback, results, replay and done preserve rewards', (t) async {
    await setup();
    var generated = 0;
    await t.pumpWidget(
      host(() {
        generated++;
        return make(1);
      }),
    );
    await tap(t, find.text('Open practice'));
    await tap(t, find.byTooltip('Play pronunciation'));
    await tap(t, find.text(repo.word('w0')!.display));
    expect(find.text('Nice!'), findsOneWidget);
    expect(store.xp, 10);
    await tap(t, find.text('Continue'));
    await t.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 12),
    );
    expect(find.byType(ResultScreen), findsOneWidget);
    expect(store.sessions, 1);
    await tap(t, find.text('Practice again'));
    expect(generated, 2);
    expect(store.xp, 10);
    expect(find.byType(ResultScreen), findsNothing);
    await tap(t, find.byTooltip('Close practice'));
    await tap(t, find.text('Leave'));
    await t.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 12),
    );
    expect(find.text('Open practice'), findsOneWidget);
    expect(store.sessions, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await cleanup();
  });
  testWidgets('Lightning auto-advances after answer without duplicate XP', (
    t,
  ) async {
    await setup();
    await t.pumpWidget(host(() => make(2), timed: true));
    await tap(t, find.text('Open practice'));
    await tap(t, find.byTooltip('Play pronunciation'));
    await tap(t, find.text(repo.word('w0')!.display));
    expect(store.xp, 10);
    await t.pump(const Duration(milliseconds: 900));
    await t.pumpAndSettle();
    expect(find.text('Nice!'), findsNothing);
    expect(store.xp, 10);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await cleanup();
  });
  testWidgets('Timeout ends session without grading unanswered words', (
    t,
  ) async {
    await setup();
    await t.pumpWidget(host(() => make(2), timed: true));
    await tap(t, find.text('Open practice'));
    clock = clock.add(const Duration(seconds: 61));
    await t.pump(const Duration(milliseconds: 250));
    await t.pumpAndSettle();
    expect(find.byType(ResultScreen), findsOneWidget);
    final result = t.widget<ResultScreen>(find.byType(ResultScreen)).summary;
    expect(result.timedOut, isTrue);
    expect(result.attempted, 0);
    expect(result.remaining, 2);
    expect(result.elapsedSeconds, 60);
    expect(store.xp, 0);
    expect(store.sessions, 0);
    await tap(t, find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('Open practice'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await cleanup();
  });
  testWidgets('Empty question pool offers a safe exit', (t) async {
    await setup();
    await t.pumpWidget(host(() => []));
    await tap(t, find.text('Open practice'));
    expect(find.text('No questions available'), findsOneWidget);
    await tap(t, find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('Open practice'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await cleanup();
  });
  for (final brightness in Brightness.values) {
    testWidgets(
      'Wrong and correct feedback at 200% text in ${brightness.name}',
      (t) async {
        await setup();
        t.view.physicalSize = const Size(360, 640);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final questions = make(1), q = questions.single;
        await t.pumpWidget(
          host(() => questions, scale: 2, brightness: brightness),
        );
        await tap(t, find.text('Open practice'));
        await tap(t, find.byTooltip('Play pronunciation'));
        final wrong = q.options.firstWhere((w) => w.id != q.word.id);
        final wrongFinder = find.text(wrong.display).hitTestable();
        await t.scrollUntilVisible(
          wrongFinder,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tap(t, wrongFinder);
        expect(find.text('Not quite'), findsOneWidget);
        expect(store.xp, 0);
        final next = find.text('Continue');
        final feedbackScroll = find
            .ancestor(of: next, matching: find.byType(Scrollable))
            .first;
        await t.scrollUntilVisible(
          next.hitTestable(),
          80,
          scrollable: feedbackScroll,
        );
        await tap(t, next.hitTestable());
        await tap(t, find.byTooltip('Play pronunciation'));
        final right = find.text(q.word.display).hitTestable();
        await t.scrollUntilVisible(
          right,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tap(t, right);
        expect(find.text('Recovered!'), findsOneWidget);
        expect(store.xp, 0);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await t.pump();
        await cleanup();
      },
    );
  }

  for (final reduced in [false, true]) {
    testWidgets('Spelling flight and immediate undo (reduced=$reduced)', (
      t,
    ) async {
      await setup();
      final q = engine.make(QType.spell, repo.word('w0')!)!;
      await t.pumpWidget(host(() => [q], reduced: reduced));
      await tap(t, find.text('Open practice'));
      await tap(t, find.byTooltip('Play pronunciation'));
      final tray = find.byKey(const ValueKey('letter:0'));
      await t.ensureVisible(tray);
      await t.pumpAndSettle();
      final letter = t
          .widget<Text>(find.descendant(of: tray, matching: find.byType(Text)))
          .data!;
      await t.tap(tray);
      await t.pump();
      final slot = find.widgetWithText(OutlinedButton, letter);
      expect(slot, findsOneWidget);
      expect(store.xp, 0);
      await t.pump(const Duration(milliseconds: 110));
      expect(t.takeException(), isNull);
      await t.pump(const Duration(milliseconds: 120));
      await t.ensureVisible(slot);
      await t.pump();
      await t.tap(slot);
      await t.pumpAndSettle();
      expect(find.widgetWithText(OutlinedButton, letter), findsNothing);
      expect(
        t
            .widget<Text>(
              find.descendant(of: tray, matching: find.byType(Text)),
            )
            .data,
        letter,
      );
      expect(store.xp, 0);
      await t.pumpWidget(const SizedBox());
      await t.pump();
      await cleanup();
    });
  }

  for (final reduced in [false, true]) {
    testWidgets(
      'Feedback sheet settles and respects motion preference (reduced=$reduced)',
      (t) async {
        await setup();
        final q = make(1).single;
        await t.pumpWidget(host(() => [q], reduced: reduced));
        await tap(t, find.text('Open practice'));
        await tap(t, find.byTooltip('Play pronunciation'));
        final choice = find.text(q.word.display);
        await t.ensureVisible(choice);
        await t.pumpAndSettle();
        await t.tap(choice);
        await t.pump();
        final slide = find.byKey(const ValueKey('feedback:slide'));
        final content = find.byKey(const ValueKey('feedback:content'));
        double y() => t.widget<FractionalTranslation>(slide).translation.dy;
        double opacity() => t.widget<Opacity>(content).opacity;
        if (reduced) {
          expect(y(), closeTo(0, .001));
          expect(opacity(), 1);
        } else {
          expect(y(), greaterThan(.9));
          expect(opacity(), 0);
          await t.pump(const Duration(milliseconds: 60));
          expect(y(), lessThan(1));
          expect(opacity(), 0);
          await t.pump(const Duration(milliseconds: 100));
          expect(opacity(), greaterThan(0));
          expect(opacity(), lessThan(1));
          await t.pump(const Duration(milliseconds: 120));
          expect(y(), closeTo(0, .001));
          expect(opacity(), 1);
        }
        expect(store.xp, 10);
        expect(find.text('Nice!'), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await t.pump();
        await cleanup();
      },
    );
  }
}
