import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/multilingual/language_rules.dart';
import 'package:pupliex/v3/preview/picture_study.dart';
import 'package:pupliex/v3/preview/study_production.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

/// Requires the owner-authorized, pinned private corpus. No vocabulary or
/// private assets are included in this automated test.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Private tiles and typing cover the three full dictionary directions', () async {
    final repo = await Repository.load();
    final images = (await GeneratedWordImages.load(repo))!;
    final glossary = images.glossary!;
    expect(repo.wordCount, 3347);
    for (final direction in [
      StudyDirection.englishBengali,
      StudyDirection.bengaliEnglish,
      StudyDirection.englishSpanish,
    ]) {
      for (final tiles in [true, false]) {
        final eligible = StudyProductionCatalog.build(
          repo.allWords,
          glossary,
          direction,
          tiles: tiles,
        );
        expect(eligible.length, greaterThan(3000));
        for (final prompt in eligible) {
          expect(prompt.source.trim(), isNotEmpty);
          expect(prompt.target.trim(), isNotEmpty);
          expect(glossary.unresolved(prompt.word.id), isFalse);
          expect(
            answerKey(graphemeTiles(prompt.target).join()),
            answerKey(prompt.target),
          );
          if (tiles) {
            expect(prompt.tiles.join(), prompt.target);
            expect(prompt.tiles.length, inInclusiveRange(1, 40));
          }
        }
        var topics = 0;
        for (final topic in repo.learnableTopics) {
          final pool = StudyProductionCatalog.build(
            topic.words,
            glossary,
            direction,
            tiles: tiles,
          );
          if (pool.isNotEmpty) topics++;
          final round = StudyProductionCatalog.round(pool, Random(17));
          expect(round.length, lessThanOrEqualTo(8));
          expect(round.map((p) => p.word.id).toSet().length, round.length);
          for (final prompt in round) {
            expect(topic.words.map((w) => w.id), contains(prompt.word.id));
          }
        }
        expect(topics, greaterThan(120));
        // ignore: avoid_print
        print(
          '${direction.name} ${tiles ? 'tiles' : 'typing'}: ${eligible.length}/${repo.wordCount} eligible, $topics/${repo.learnableTopics.length} topics',
        );
      }
    }
  });
}
