import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/screens/topic_screen.dart' show PictureApprovals;

import '../test/support/study_progress.dart';
import '../test/support/world_voice.dart';

import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/preview/picture_study.dart';
import 'package:pupliex/v3/preview/study_listening.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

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

/// Owner-only, full private dictionary QA. No corpus is committed with this test.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every direction plans distinct listening choices over the complete private dictionary', () async {
    final repo = await Repository.load();
    final images = (await GeneratedWordImages.load(repo))!;
    expect(repo.wordCount, 3347);
    expect(images.glossary!.count, repo.wordCount);
    for (final direction in [
      StudyDirection.englishBengali,
      StudyDirection.bengaliEnglish,
      StudyDirection.englishSpanish,
    ]) {
      final catalog = StudyListeningCatalog.build(
        repo,
        images.glossary!,
        direction,
      );
      final random = Random(17);
      void checkQuestions(
        List<StudyListeningQuestion> questions,
        Set<String> scope,
      ) {
        expect(questions.length, lessThanOrEqualTo(10));
        expect(
          questions.map((q) => q.answer.cueKey).toSet().length,
          questions.length,
        );
        for (final q in questions) {
          expect(scope, contains(q.answer.word.id));
          expect(catalog.eligibleWordIds, contains(q.answer.word.id));
          expect(q.options.length, inInclusiveRange(2, 4));
          expect(q.options.map((o) => o.word.id), contains(q.answer.word.id));
          expect(
            q.options.map((o) => o.cueKey).toSet().length,
            q.options.length,
          );
          expect(
            q.options.map((o) => o.sourceKey).toSet().length,
            q.options.length,
          );
        }
      }

      final all = catalog.plan(repo.allWords, random);
      expect(all, hasLength(10));
      checkQuestions(all, repo.allWords.map((w) => w.id).toSet());
      var playableTopics = 0;
      for (final topic in repo.learnableTopics) {
        final scope = topic.words.map((w) => w.id).toSet();
        final questions = catalog.plan(topic.words, random);
        expect(
          questions.isNotEmpty,
          scope.any(catalog.eligibleWordIds.contains),
        );
        if (questions.isNotEmpty) playableTopics++;
        checkQuestions(questions, scope);
      }
      // Coverage is a precise count of safe draft prompts, not approval or mastery.
      // Ambiguous heard terms remain reachable in dictionary study.
      // ignore: avoid_print
      print(
        '${direction.name}: ${catalog.eligibleWordIds.length}/${repo.wordCount} eligible words; '
        '$playableTopics/${repo.learnableTopics.length} topics with listening prompts',
      );
      expect(catalog.eligibleWordIds.length, greaterThan(1000));
      expect(playableTopics, greaterThan(100));
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
  testWidgets(
    'Full private Practice hub opens unscored multilingual listening for all topics',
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
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: const Scaffold(body: PracticeHubScreen()),
          ),
        ),
      );
      final tile = find.byKey(const ValueKey('practice:mode:listen'));
      await t.scrollUntilVisible(
        tile,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(tile);
      await t.pumpAndSettle();
      await t.tap(tile);
      await t.pumpAndSettle();
      final allTopics = find.text('All topics');
      await t.ensureVisible(allTopics);
      await t.tap(allTopics);
      await t.pumpAndSettle();
      expect(find.byType(StudyListening), findsOneWidget);
      expect(find.text('Step 1 of 10'), findsOneWidget);
      final spanish = find.byKey(
        const ValueKey('listen-direction:englishSpanish'),
      );
      await t.tap(spanish);
      await t.pumpAndSettle();
      expect(voice.spoken, isEmpty);
      final replay = find.byKey(const ValueKey('listen-replay'));
      await t.ensureVisible(replay);
      await t.tap(replay);
      await t.pumpAndSettle();
      expect(voice.spoken.single, startsWith('es:'));
      final options = find.byWidgetPredicate(
        (widget) =>
            widget is OutlinedButton &&
            widget.key is ValueKey<String> &&
            (widget.key as ValueKey<String>).value.startsWith('listen-option:'),
      );
      expect(options, findsNWidgets(4));
      expect(
        t
            .widgetList<OutlinedButton>(options)
            .every((button) => button.onPressed != null),
        isTrue,
      );
      expect(store.xp, 0);
      expect(store.sessions, 0);
      expect(store.wordsSeen, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump();
      await store.flush();
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
