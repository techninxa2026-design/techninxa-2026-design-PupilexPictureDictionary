import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/theme.dart';
import 'package:pupliex/screens/session_screen.dart';

import 'phase3_engine_test.dart' show makeRepo;
import 'phase5_session_test.dart' show TestSpeaker;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Close and simulated system back confirm or cancel without losing earned answers',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load(
        clock: () => DateTime(2026, 12, 10, 9),
      );
      store.updateSettings(autoSpeak: false, haptics: false);
      await store.flush();
      final repo = makeRepo();
      final speaker = TestSpeaker(store);
      final engine = SessionBuilder(repo, store, rnd: Random(2));
      addTearDown(store.dispose);
      await t.pumpWidget(
        Provider<Speaker>.value(
          value: speaker,
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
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
                          questions: () => [
                            for (var i = 0; i < 3; i++)
                              engine.make(QType.listenPick, repo.word('w$i')!)!,
                          ],
                          clock: () => DateTime(2026, 12, 10, 9),
                        ),
                      ),
                    ),
                    child: const Text('Open practice'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.tap(f);
        await t.pump();
        await t.pump(const Duration(milliseconds: 350));
      }

      final close = find.byTooltip('Close practice');
      final prompt = find.text('Keep going?');
      final session = find.byType(SessionScreen);
      await tap(find.text('Open practice'));
      await tap(close);
      expect(prompt, findsOneWidget);
      await tap(find.text('Keep learning'));
      expect(prompt, findsNothing);
      expect(session, findsOneWidget);
      expect(store.xp, 0);

      await tap(find.byTooltip('Play pronunciation'));
      await tap(find.text(repo.word('w0')!.display));
      expect(store.xp, 10);
      await tap(find.text('Continue'));
      expect(session, findsOneWidget);

      // Simulate the framework back-route dispatch, not a physical Android
      // predictive-back gesture (that remains separately unverified).
      final back = t.binding.handlePopRoute();
      await t.pump();
      await back;
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
      expect(prompt, findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
      expect(prompt, findsNothing);
      expect(session, findsOneWidget);
      expect(store.xp, 10);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
      expect(prompt, findsOneWidget);
      await tap(find.text('Leave'));
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
      expect(session, findsNothing);
      expect(find.text('Open practice'), findsOneWidget);
      expect(store.xp, 10);
      expect(store.progressOf('w0')!.correct, 1);
      expect(store.sessions, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump();
      await store.flush();
    },
  );
}
