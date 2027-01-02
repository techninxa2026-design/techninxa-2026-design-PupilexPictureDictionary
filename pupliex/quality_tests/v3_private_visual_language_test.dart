import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/multilingual/language_rules.dart';
import 'package:pupliex/v3/preview/picture_study.dart';
import 'package:pupliex/v3/preview/study_visual_catalog.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

/// Owner-only private pinned corpus. Every check concerns ungraded visual
/// discovery prompts; nothing here approves artwork, translations or scores.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every draft word has four distinct target visual choices; scene and memory avoid ambiguity', () async {
    final repo = await Repository.load();
    final images = (await GeneratedWordImages.load(repo))!;
    expect(repo.wordCount, 3347);
    for (final direction in StudyVisualCatalog.directions) {
      final random = Random(19);
      final catalog = StudyVisualCatalog.build(repo, images, direction);
      final labels = <String, String>{};
      final byPage = <(String, int), Map<String, int>>{};
      for (final word in repo.allWords) {
        final meaning = images.glossary!.meaning(word.id)!;
        final expected = switch (direction) {
          StudyDirection.englishBengali => meaning.bn,
          StudyDirection.englishSpanish => meaning.es,
          StudyDirection.bengaliEnglish => word.display,
          _ => throw StateError('Unexpected direction'),
        };
        expect(catalog.term(word.id)!.label, expected);
        final key = answerKey(expected);
        expect(key, isNotEmpty);
        labels[word.id] = key;
        final counts = byPage.putIfAbsent((word.topicId, word.page), () => {});
        counts[key] = (counts[key] ?? 0) + 1;
        final options = catalog.choices(word, random);
        expect(options, hasLength(4));
        expect(options.where((w) => w.id == word.id), hasLength(1));
        expect(
          options.map((w) => catalog.term(w.id)!.key).toSet(),
          hasLength(4),
        );
        expect(options.every((w) => images.contains(w.id)), isTrue);
      }
      final all = catalog.round(
        repo.allWords,
        random,
        limit: repo.wordCount,
        requiresAlternatives: true,
      );
      expect(all.map((w) => w.id).toSet(), hasLength(3347));
      final scenes = catalog.round(
        repo.allWords,
        random,
        limit: repo.wordCount,
        unambiguousScene: true,
      );
      final expectedSceneIds = repo.allWords
          .where((w) => byPage[(w.topicId, w.page)]![labels[w.id]] == 1)
          .map((w) => w.id)
          .toSet();
      expect(scenes.map((w) => w.id).toSet(), expectedSceneIds);
      for (final topic in repo.topics.where(
        (topic) => topic.words.isNotEmpty,
      )) {
        final pairs = catalog.round(
          topic.words,
          random,
          limit: 6,
          distinctTargets: true,
        );
        final expected = topic.words.map((w) => labels[w.id]).toSet().length;
        expect(pairs, hasLength(min(6, expected)));
        expect(pairs.map((w) => labels[w.id]).toSet(), hasLength(pairs.length));
      }
      // ignore: avoid_print
      print(
        '${direction.name}: ${all.length} words have four distinct visual options; ${scenes.length} unambiguous scene prompts; ${repo.topics.where((t) => t.words.isNotEmpty).length} topic memory scopes.',
      );
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
