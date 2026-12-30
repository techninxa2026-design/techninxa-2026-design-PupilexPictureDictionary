import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/preview/study_production.dart';
import 'package:pupliex/v3/preview/study_review_stats.dart';
import 'package:pupliex/v3/preview/study_round.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

import '../test/support/study_progress.dart';

/// Use the pinned offline edition only. No dictionary terms are copied into
/// the repository or emitted in an activity report.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All course directions can learn every topic and resume a daily round',
    () async {
      final repo = await Repository.load();
      final images = (await GeneratedWordImages.load(repo))!;
      final glossary = images.glossary!;
      final progress = await freshStudyProgress();
      addTearDown(progress.dispose);
      final now = DateTime(2026, 12, 20, 9);
      for (final direction in draftCourseDirections) {
        expect(await progress.selectStudyCourse(direction.name), isTrue);
        final history = progress.studyHistory();
        expect(history.count, 0);
        var covered = 0;
        for (final topic in repo.learnableTopics) {
          final prompts = StudyProductionCatalog.build(
            topic.words,
            glossary,
            direction,
            tiles: false,
          );
          final deck = await StudyRound.open(
            kind: StudyRoundKind.lesson,
            prompts: prompts,
            history: history,
            direction: direction,
            topic: topic.id,
            clock: () => now,
          );
          expect(deck.teaching, isTrue);
          expect(deck.total, min(5, topic.words.length));
          expect(
            deck.tasks.every((t) => t.prompt.word.topicId == topic.id),
            isTrue,
          );
          covered += prompts.length;
        }
        expect(covered, 3347);
        final prompts = StudyProductionCatalog.build(
          repo.allWords,
          glossary,
          direction,
          tiles: false,
        );
        Future<StudyRound> daily(ProgressStore store) => StudyRound.open(
          kind: StudyRoundKind.daily,
          prompts: prompts,
          history: store.studyHistory(),
          direction: direction,
          clock: () => now,
        );
        final round = await daily(progress);
        expect(round.total, 10);
        expect(round.tasks.map((t) => t.prompt.word.id).toSet(), hasLength(10));
        for (var i = 0; i < 4; i++) {
          expect(await round.advance(remembered: true), isTrue);
        }
        final restarted = await ProgressStore.load();
        expect(restarted.studyCourse, direction.name);
        final resumed = await daily(restarted);
        expect(resumed.index, 4);
        expect(
          resumed.current.prompt.word.id == round.current.prompt.word.id,
          isTrue,
        );
        expect(restarted.studyHistory().countOn(dayKey(now)), 4);
        expect(restarted.xp, 0);
        expect(restarted.sessions, 0);
        restarted.dispose();
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
