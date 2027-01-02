import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';
import 'package:pupliex/screens/topic_screen.dart' show PictureApprovals;
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/v3/preview/study_production.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

import '../test/support/study_progress.dart';

class _UnavailableVoice extends Speaker {
  _UnavailableVoice(super.store) {
    available = false;
  }
  @override
  Future<void> init() async {
    available = false;
  }

  @override
  Future<void> stop() async {}
  @override
  Future<bool> hasStudyVoice(String language) async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Full private mixed practice with no voice opens multilingual ungraded fallback',
    (t) async {
      final data = (await t.runAsync(() async {
        final repo = await Repository.load();
        final images = (await GeneratedWordImages.load(repo))!;
        return (repo: repo, images: images);
      }))!;
      expect(data.repo.wordCount, 3347);
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      await store.bookmarkReading('englishSpanish', 't031_017');
      final voice = _UnavailableVoice(store);
      await t.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Repository>.value(value: data.repo),
            Provider<Speaker>.value(value: voice),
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
      final tile = find.byKey(const ValueKey('practice:mode:mixed'));
      if (tile.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          tile,
          140,
          scrollable: find.byType(Scrollable).first,
        );
      }
      await t.ensureVisible(tile);
      await t.pumpAndSettle();
      await t.tap(tile);
      await t.pumpAndSettle();
      final all = find.text('All topics');
      await t.ensureVisible(all);
      await t.tap(all);
      await t.pumpAndSettle();
      expect(find.byType(StudyProduction), findsOneWidget);
      expect(find.byKey(const ValueKey('study-fallback-note')), findsOneWidget);
      expect(
        t
            .widget<ChoiceChip>(
              find.byKey(const ValueKey('production-direction:englishSpanish')),
            )
            .selected,
        isTrue,
      );
      expect(store.xp, 0);
      expect(store.sessions, 0);
      expect(store.wordsSeen, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
