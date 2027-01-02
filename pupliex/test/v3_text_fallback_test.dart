import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/screens/topic_screen.dart';

import 'phase3_engine_test.dart' show makeRepo;

class NoVoice extends Speaker {
  NoVoice(super.store) {
    available = false;
  }
  @override
  Future<void> init() async {
    available = false;
  }

  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final kind in [
    PracticeKind.mixed,
    PracticeKind.review,
    PracticeKind.daily,
  ]) {
    testWidgets(
      'No voice or reviewed cues offers safe ungraded text-only ${kind.name}',
      (t) async {
        SharedPreferences.setMockInitialValues({});
        var now = DateTime(2026, 12, 1);
        final store = await ProgressStore.load(clock: () => now);
        addTearDown(store.dispose);
        final repo = makeRepo(), phrase = repo.word('phrase')!;
        if (kind == PracticeKind.review) {
          store.markSeen(phrase);
          now = now.add(const Duration(minutes: 11));
        }
        await store.flush();
        final before = store.progressOf(phrase.id)?.toJson();
        final voice = NoVoice(store);
        await t.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => t.binding.setSurfaceSize(null));
        await t.pumpWidget(
          MultiProvider(
            providers: [
              Provider<Repository>.value(value: repo),
              Provider<Speaker>.value(value: voice),
              Provider<PictureApprovals>.value(
                value: const PictureApprovals.empty(),
              ),
              ChangeNotifierProvider<ProgressStore>.value(value: store),
            ],
            child: MaterialApp(
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: Builder(
                builder: (context) => Scaffold(
                  body: FilledButton(
                    onPressed: () => launchPractice(
                      context,
                      kind,
                      words: kind == PracticeKind.mixed ? [phrase] : null,
                    ),
                    child: const Text('Open no-cue practice'),
                  ),
                ),
              ),
            ),
          ),
        );
        Finder k(String key) => find.byKey(ValueKey(key));
        Future<void> tap(String key) async {
          await t.ensureVisible(k(key));
          await t.pumpAndSettle();
          await t.tap(k(key));
          await t.pumpAndSettle();
        }

        await t.tap(find.text('Open no-cue practice'));
        await t.pumpAndSettle();
        expect(k('text-study-fallback'), findsOneWidget);
        expect(k('text-study-reference'), findsOneWidget);
        if (kind != PracticeKind.daily) {
          expect(
            find.descendant(
              of: k('text-study-reference'),
              matching: find.text(phrase.display),
            ),
            findsOneWidget,
          );
        }
        await tap('text-study-hide');
        expect(k('text-study-reference'), findsNothing);
        await t.ensureVisible(k('text-study-input'));
        await t.enterText(k('text-study-input'), 'take a walk');
        await t.pumpAndSettle();
        await tap('text-study-reveal');
        expect(k('text-study-reference'), findsOneWidget);
        await tap('text-study-next');
        if (kind != PracticeKind.daily) {
          expect(find.text('Practice complete'), findsOneWidget);
        }
        expect(store.xp, 0);
        expect(store.sessions, 0);
        expect(store.progressOf(phrase.id)?.toJson(), before);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      },
    );
  }
}
