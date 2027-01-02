import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/screens/progress_screen.dart';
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

/// Owner-only: verifies actual full private dictionary pools, using synthetic
/// locally seeded progress rather than any learner's records.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Weak and saved progress pools open complete ungraded review when voice and approved cues are unavailable',
    (t) async {
      final data = (await t.runAsync(() async {
        final repo = await Repository.load();
        final images = (await GeneratedWordImages.load(repo))!;
        return (repo: repo, images: images);
      }))!;
      expect(data.repo.wordCount, 3347);
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      final weak = data.repo.allWords.take(12).toList();
      final saved = data.repo.allWords.skip(20).take(15).toList();
      for (final w in weak) {
        store.recordAnswer(w, false);
      }
      for (final w in saved) {
        store.toggleStar(w);
      }
      await store.bookmarkReading('englishSpanish', weak.first.id);
      await store.flush();
      expect(
        store.weakWords(data.repo, limit: data.repo.wordCount),
        hasLength(12),
      );
      expect(store.starredWords(data.repo), hasLength(15));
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
            home: const Scaffold(body: ProgressScreen()),
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final (label, pool) in [
        (
          'Practice weak words',
          store.weakWords(data.repo, limit: data.repo.wordCount),
        ),
        ('Practice saved words', store.starredWords(data.repo)),
      ]) {
        final target = find.text(label);
        if (target.evaluate().isEmpty) {
          await t.scrollUntilVisible(
            target,
            240,
            scrollable: find.byType(Scrollable).first,
            maxScrolls: 40,
          );
        }
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget);
        await t.tap(target.hitTestable());
        await t.pumpAndSettle();
        final study = find.byType(StudyProduction);
        expect(study, findsOneWidget);
        final labels = <String>{};
        final expected = pool
            .where((w) => labels.add(normalizedText(w.text)))
            .take(10)
            .map((w) => w.id)
            .toList();
        expect(expected, hasLength(10));
        expect(
          t.widget<StudyProduction>(study).pool.map((w) => w.id).toList(),
          expected,
        );
        expect(
          find.byKey(const ValueKey('study-fallback-note')),
          findsOneWidget,
        );
        expect(
          t
              .widget<ChoiceChip>(
                find.byKey(
                  const ValueKey('production-direction:englishSpanish'),
                ),
              )
              .selected,
          isTrue,
        );
        expect(store.xp, 0);
        expect(store.sessions, 0);
        expect(store.wordsSeen, 12);
        Navigator.of(t.element(study)).pop();
        await t.pumpAndSettle();
        expect(find.byType(ProgressScreen), findsOneWidget);
      }
      for (final w in weak) {
        expect(store.progressOf(w.id)!.wrong, 1);
      }
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump();
      await store.flush();
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
