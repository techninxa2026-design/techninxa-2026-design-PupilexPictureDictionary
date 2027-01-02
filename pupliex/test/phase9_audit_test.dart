import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/main.dart';

import 'phase3_engine_test.dart' show makeRepo;

class AuditVoice extends Speaker {
  AuditVoice(super.store);
  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All initial graded sessions exclude duplicate normalized vocabulary',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load(), repo = makeRepo();
      final engine = SessionBuilder(repo, store, rnd: Random(1));
      final a = repo.word('w0')!, b = repo.word('dup')!;
      final mixed = engine.fromWords([a, b], [QType.listenPick], count: 2);
      expect(mixed.length, 1);
      final run = SessionRun(store, repo, [
        engine.make(QType.listenPick, a)!,
        engine.make(QType.listenPick, b)!,
      ]);
      expect(run.initialCount, 1);
      store.recordAnswer(a, false);
      store.recordAnswer(b, false);
      final daily = engine.dailyChallenge();
      expect(
        daily.map((q) => normalizedText(q.word.text)).toSet().length,
        daily.length,
      );
      await store.flush();
      store.dispose();
    },
  );
  for (final size in [
    const Size(360, 640),
    const Size(412, 915),
    const Size(600, 900),
    const Size(640, 360),
  ]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('Main tabs at $size, $mode, text scale $scale', (t) async {
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          SharedPreferences.setMockInitialValues({});
          final store = await ProgressStore.load();
          store.completeOnboarding(name: 'Student', avatar: '🦊', goal: 50);
          store.updateSettings(theme: mode);
          await store.flush();
          await t.pumpWidget(
            Pupilex(
              repo: makeRepo(),
              progress: store,
              speaker: AuditVoice(store),
            ),
          );
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
          for (final tab in ['Library', 'Practice', 'Progress', 'Home']) {
            final destination = find.byKey(ValueKey('nav:$tab'));
            await t.ensureVisible(destination);
            await t.pumpAndSettle();
            expect(destination.hitTestable(), findsOneWidget);
            await t.tap(destination);
            await t.pumpAndSettle();
            expect(
              t.widget<IndexedStack>(find.byType(IndexedStack).first).index,
              ['Home', 'Library', 'Practice', 'Progress'].indexOf(tab),
              reason: 'Actual selected tab: $tab',
            );
            expect(t.takeException(), isNull);
          }
          await t.pumpWidget(const SizedBox());
          await store.flush();
          store.dispose();
        });
      }
    }
  }
}
