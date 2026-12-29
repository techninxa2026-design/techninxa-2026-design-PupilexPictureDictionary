import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';
import 'package:pupliex/v3/preview/picture_study.dart';
import 'package:pupliex/v3/preview/study_production.dart';
import 'package:pupliex/v3/preview/study_review.dart';
import 'package:pupliex/v3/preview/study_review_schedule.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/support/study_progress.dart';
import '../test/support/world_voice.dart';

/// Requires the exact owner-authorized private corpus. No private data is
/// included in the test or committed with this file.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All full dictionary review directions and skills have complete draft scope', () async {
    final repo = await Repository.load();
    final images = (await GeneratedWordImages.load(repo))!;
    expect(repo.wordCount, 3347);
    final store = await freshStudyProgress();
    addTearDown(store.dispose);
    final prefs = await SharedPreferences.getInstance();
    for (final d in [
      StudyDirection.englishBengali,
      StudyDirection.bengaliEnglish,
      StudyDirection.englishSpanish,
    ]) {
      final all = StudyProductionCatalog.build(
        repo.allWords,
        images.glossary!,
        d,
        tiles: false,
      );
      expect(all, hasLength(3347));
      final ids = all.map((p) => p.word.id).toSet();
      expect(
        repo.learnableTopics.every(
          (topic) => topic.words.any((w) => ids.contains(w.id)),
        ),
        isTrue,
      );
      for (final skill in StudyReviewSkill.values) {
        final data = await StudyReviewSchedule.open(
          prefs,
          direction: d,
          skill: skill,
          prompts: all,
        );
        expect(data.totalCount, 3347);
        expect(data.newWords, hasLength(3347));
        expect(data.due, isEmpty);
        expect(data.scheduledCount, 0);
      }
    }
  });
  testWidgets(
    'Full Home and Practice use the same persisted private course reminder schedule',
    (t) async {
      final data = (await t.runAsync(() async {
        final repo = await Repository.load();
        final images = (await GeneratedWordImages.load(repo))!;
        return (repo: repo, images: images);
      }))!;
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      store.completeOnboarding(name: 'Reader', avatar: '🦊', goal: 60);
      store.updateSettings(autoSpeak: false);
      await store.flush();
      await store.bookmarkReading('englishSpanish', 't031_017');
      final speaker = WorldVoice(store);
      await t.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        Pupilex(
          repo: data.repo,
          progress: store,
          speaker: speaker,
          generatedImages: data.images,
        ),
      );
      await t.pump(const Duration(seconds: 2));
      final home = find.byKey(const ValueKey('home-course-review'));
      if (home.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          home,
          120,
          scrollable: find
              .descendant(
                of: find.byKey(const PageStorageKey('home')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
      }
      await t.ensureVisible(home);
      await t.pumpAndSettle();
      await t.tap(home);
      await t.pumpAndSettle();
      expect(find.byType(StudyReview), findsOneWidget);
      expect(find.text('0 due · 3347 new · 0 scheduled'), findsOneWidget);
      expect(
        t
            .widget<ChoiceChip>(
              find.byKey(const ValueKey('review-direction:englishSpanish')),
            )
            .selected,
        isTrue,
      );
      Future<void> tap(String key) async {
        final f = find.byKey(ValueKey(key));
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      await tap('review-new');
      await tap('review-reveal');
      await tap('review-remembered');
      expect(find.text('0 due · 3346 new · 1 scheduled'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('nav:Practice')));
      await t.pumpAndSettle();
      final practice = find.byKey(const ValueKey('practice-course-review'));
      if (practice.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          practice,
          120,
          scrollable: find
              .descendant(
                of: find.byType(PracticeHubScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
      }
      await t.ensureVisible(practice);
      await t.pumpAndSettle();
      await t.tap(practice);
      await t.pumpAndSettle();
      expect(find.byType(StudyReview), findsOneWidget);
      expect(find.text('0 due · 3346 new · 1 scheduled'), findsOneWidget);
      await tap('review-skill:production');
      expect(find.text('0 due · 3347 new · 0 scheduled'), findsOneWidget);
      expect(store.xp, 0);
      expect(store.sessions, 0);
      expect(store.wordsSeen, 0);
      expect(store.readingPosition('englishSpanish'), 't031_017');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump();
      await store.flush();
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
