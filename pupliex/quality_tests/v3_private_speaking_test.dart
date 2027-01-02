import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';
import 'package:pupliex/screens/speak_screen.dart' show SpeechRecognition;
import 'package:pupliex/screens/topic_screen.dart' show PictureApprovals;
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/v3/preview/study_speaking.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

import '../test/support/study_progress.dart';
import '../test/support/world_voice.dart';
import '../test/v3_phase_d_recognition_test.dart' show FakeRecognition;

class _Voice extends WorldVoice {
  _Voice(super.store);
  @override
  Future<bool> sayTranslation(
    String text,
    String language, {
    bool slow = false,
  }) async {
    spoken.add('$language:$text');
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Full private Practice hub opens multilingual speaking without score changes',
    (t) async {
      final data = (await t.runAsync(() async {
        final repo = await Repository.load();
        final images = (await GeneratedWordImages.load(repo))!;
        return (repo: repo, images: images);
      }))!;
      expect(data.repo.wordCount, 3347);
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      store.updateSettings(autoSpeak: false);
      final voice = _Voice(store);
      final mic = FakeRecognition();
      await t.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Repository>.value(value: data.repo),
            Provider<Speaker>.value(value: voice),
            Provider<SpeechRecognition?>.value(value: mic),
            Provider<GeneratedWordImages?>.value(value: data.images),
            Provider<PictureApprovals>.value(
              value: const PictureApprovals.empty(),
            ),
            ChangeNotifierProvider<ProgressStore>.value(value: store),
          ],
          child: MaterialApp(
            theme: pupilexTheme(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: PracticeHubScreen()),
          ),
        ),
      );
      final tile = find.byKey(const ValueKey('practice:mode:speak'));
      await t.scrollUntilVisible(
        tile,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(tile);
      await t.pumpAndSettle();
      await t.tap(tile);
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('All topics'));
      await t.tap(find.text('All topics'));
      await t.pumpAndSettle();
      expect(find.byType(StudySpeaking), findsOneWidget);
      expect(find.text('Step 1 of 8'), findsOneWidget);
      for (final entry in [
        ('englishBengali', 'bn_BD'),
        ('bengaliEnglish', 'en_US'),
        ('englishSpanish', 'es_ES'),
      ]) {
        await t.ensureVisible(
          find.byKey(ValueKey('speak-direction:${entry.$1}')),
        );
        await t.tap(find.byKey(ValueKey('speak-direction:${entry.$1}')));
        await t.pumpAndSettle();
        final start = find.byKey(const ValueKey('speak-start'));
        await t.ensureVisible(start);
        await t.tap(start);
        await t.pumpAndSettle();
        expect(mic.selected.last, entry.$2);
        expect(find.byKey(const ValueKey('speak-transcript')), findsOneWidget);
      }
      expect(store.xp, 0);
      expect(store.sessions, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );
}
