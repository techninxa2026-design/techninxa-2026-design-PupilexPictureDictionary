import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:pupliex/v3/multilingual/course_flashcards.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'package:pupliex/v3/multilingual/reviewed_course_settings.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;
import 'v3_phase_d_speech_test.dart' show FakeVoice;

void main() {
  testWidgets(
    'Reviewed settings persist profile and voice preferences and preview selected locale',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      addTearDown(store.dispose);
      final engine = MultilingualEngine.fromCatalog(
        Catalog.parse(approvedDirectFixture()),
        verifiedActivePacks: {'fixture-pack@1.0.0'},
      );
      final voice = FakeVoice();
      int? syncedGoal;
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: store,
          child: MaterialApp(
            theme: pupilexTheme(Brightness.dark),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (ctx, child) => MediaQuery(
              data: MediaQuery.of(ctx)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: ReviewedCourseSettings(
              engine: engine,
              courseId: 'en-bn',
              speechService: CourseSpeech(voice),
              onGoalChanged: (value) async {
                syncedGoal = value;
              },
            ),
          ),
        ),
      );
      Future<void> show(Finder finder) async {
        await t.scrollUntilVisible(
          finder,
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await t.ensureVisible(finder);
        await t.pumpAndSettle();
      }

      Finder k(String key) => find.byKey(ValueKey(key));
      await show(k('reviewed-settings-name'));
      await t.enterText(k('reviewed-settings-name'), 'Pip learner');
      t.testTextInput.hide();
      await t.pump();
      await show(k('reviewed-avatar:🐼'));
      await t.tap(k('reviewed-avatar:🐼'));
      await t.pumpAndSettle();
      await show(k('reviewed-goal:60'));
      await t.tap(k('reviewed-goal:60'));
      await t.pumpAndSettle();
      expect(syncedGoal, 60);
      await show(k('reviewed-settings-auto-speak'));
      await t.tap(k('reviewed-settings-auto-speak'));
      await t.pumpAndSettle();
      await show(k('reviewed-settings-haptics'));
      await t.tap(k('reviewed-settings-haptics'));
      await t.pumpAndSettle();
      await show(k('reviewed-settings-rate'));
      final rate = t.widget<Slider>(k('reviewed-settings-rate'));
      rate.onChanged!(.2);
      rate.onChangeEnd!(.2);
      await t.pumpAndSettle();
      await show(k('reviewed-settings-pitch'));
      final pitch = t.widget<Slider>(k('reviewed-settings-pitch'));
      pitch.onChanged!(1.3);
      pitch.onChangeEnd!(1.3);
      await t.pumpAndSettle();
      await show(k('reviewed-settings-preview'));
      await t.tap(k('reviewed-settings-preview'));
      await t.pumpAndSettle();
      expect(voice.calls, contains('locale:bn-BD'));
      expect(
        voice.calls,
        contains('say:${engine.words('en-bn').first.target.headword}:false'),
      );
      await show(k('reviewed-settings-save'));
      await t.tap(k('reviewed-settings-save'));
      await t.pumpAndSettle();
      await store.flush();
      final reopened = await ProgressStore.load();
      expect(reopened.name, 'Pip learner');
      expect(reopened.avatar, '🐼');
      expect(reopened.autoSpeak, isFalse);
      expect(reopened.haptics, isFalse);
      expect(reopened.dailyGoal, 60);
      expect(reopened.ttsRate, .2);
      expect(reopened.ttsPitch, 1.3);
      reopened.dispose();
      expect(find.text('Reset English dictionary progress'), findsNothing);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Reviewed flashcards respect auto pronunciation and haptic preferences',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      addTearDown(store.dispose);
      store.updateSettings(autoSpeak: false, haptics: false);
      final engine = MultilingualEngine.fromCatalog(
        Catalog.parse(approvedDirectFixture()),
        verifiedActivePacks: {'fixture-pack@1.0.0'},
      );
      final words = engine.words('en-bn');
      final audio = <String>[], haptics = <String>[];
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments.toString());
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: store,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CourseFlashcardsScreen(
              cards: words,
              pictures: const {},
              onRate: (_, __) async => true,
              onListen: (word) async {
                audio.add(word.headword);
              },
            ),
          ),
        ),
      );
      final flip = find.byKey(const ValueKey('reviewed-flashcard-flip'));
      await t.tap(flip);
      await t.pumpAndSettle();
      expect(audio, isEmpty);
      expect(haptics, isEmpty);
      await t.tap(find.byKey(const ValueKey('reviewed-flashcard-know')));
      await t.pumpAndSettle();
      store.updateSettings(autoSpeak: true, haptics: true);
      await t.pump();
      await t.tap(flip);
      await t.pumpAndSettle();
      expect(audio, [words[1].target.headword]);
      expect(haptics, ['HapticFeedbackType.selectionClick']);
      await t.tap(find.byKey(const ValueKey('reviewed-flashcard-know')));
      await t.pumpAndSettle();
      expect(haptics, contains('HapticFeedbackType.lightImpact'));
      await t.pumpWidget(const SizedBox.shrink());
      await store.flush();
    },
  );
}
