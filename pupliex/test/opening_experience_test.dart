import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/l10n/ui_locale.dart';
import 'package:pupliex/main.dart';

import 'data_test.dart' show fixture;
import 'support/study_progress.dart';
import 'support/world_voice.dart';

void main() {
  const language = ValueKey('interface-language-picker');
  const art = ValueKey('welcome-art');
  const sample = ValueKey('welcome-word-a');

  testWidgets('Word samples speak once and switching languages keeps the step', (t) async {
    final store = await freshStudyProgress();
    final voice = WorldVoice(store);
    await t.pumpWidget(Pupilex(
      progress: store,
      repo: Repository.fromJson(fixture()),
      speaker: voice,
    ));
    await t.pumpAndSettle();
    expect(find.byKey(art), findsOneWidget);
    expect(find.byKey(sample), findsOneWidget);
    // The fixture includes a differently spaced version of the same word.
    expect(find.byKey(const ValueKey('welcome-word-b')), findsNothing);
    expect(find.byIcon(Icons.volume_up_rounded), findsNWidgets(3));
    await t.tap(find.byKey(sample));
    await t.pumpAndSettle();
    expect(voice.spoken, ['apple']);
    expect(store.xp, 0);
    await t.tap(find.byKey(language));
    await t.pumpAndSettle();
    await t.tap(find.text('Español'));
    await t.pumpAndSettle();
    expect(find.text('Toca una palabra para escucharla.'), findsOneWidget);
    expect(await UiLocaleController.load(), 'es');
    await t.tap(find.text('Continuar'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Nadia');
    await t.tap(find.byKey(language));
    await t.pumpAndSettle();
    await t.tap(find.text('বাংলা'));
    await t.pumpAndSettle();
    expect(find.text('Nadia'), findsOneWidget);
    expect(await UiLocaleController.load(), 'bn');
    expect(store.onboarded, isFalse);
    await t.pumpWidget(const SizedBox());
    store.dispose();
  });

  for (final locale in UiLocaleController.supported) {
    testWidgets('Compact $locale onboarding at double text size with keyboard', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 600);
      t.view.padding = const FakeViewPadding(top: 24, bottom: 18);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(t.view.reset);
      final store = await freshStudyProgress();
      store.updateSettings(theme: ThemeMode.dark, haptics: false);
      await t.pumpWidget(Pupilex(
        progress: store,
        repo: Repository.fromJson(fixture()),
        speaker: WorldVoice(store),
        initialUiLocale: locale,
      ));
      await t.pumpAndSettle();
      expect(find.byKey(art), findsOneWidget);
      final next = find.byIcon(Icons.arrow_forward_rounded).hitTestable();
      expect(next, findsOneWidget);
      await t.ensureVisible(find.byKey(sample));
      await t.pumpAndSettle();
      expect(find.byKey(sample).hitTestable(), findsOneWidget);
      await t.tap(next);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Nadia');
      t.view.viewInsets = const FakeViewPadding(bottom: 245);
      await t.pumpAndSettle();
      expect(next, findsOneWidget);
      await t.tap(next);
      t.view.resetViewInsets();
      await t.pumpAndSettle();
      expect(next, findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await store.flush();
      store.dispose();
    });
  }
}
