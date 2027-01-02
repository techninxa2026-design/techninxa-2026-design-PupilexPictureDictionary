import 'dart:math';

import '../../core/models.dart';
import '../../core/repository.dart';
import '../multilingual/language_rules.dart';
import '../transition/generated_word_images.dart';
import 'picture_study.dart';

typedef StudyVisualTerm = ({Word word, String label, String key});

/// Owner-private visual self-check catalog. Target labels must be distinct
/// within a multiple-choice round or memory deck. Scene prompts with the
/// same translated label on more than one region of their page are left for
/// exploration, not an ambiguous self-check. This never grants eligibility
/// to a scored course or changes any learner history.
final class StudyVisualCatalog {
  static const directions = [
    StudyDirection.englishBengali,
    StudyDirection.bengaliEnglish,
    StudyDirection.englishSpanish,
  ];

  final Repository repo;
  final Map<String, StudyVisualTerm> _terms;
  final Set<String> _labels;
  final Map<(String, int), Map<String, int>> _pageCounts;

  StudyVisualCatalog._(this.repo, this._terms, this._labels, this._pageCounts);

  factory StudyVisualCatalog.build(
    Repository repo,
    GeneratedWordImages images,
    StudyDirection direction,
  ) {
    if (!directions.contains(direction)) {
      throw ArgumentError('Visual self-check needs a language pair');
    }
    final terms = <String, StudyVisualTerm>{};
    final labels = <String>{};
    final pageCounts = <(String, int), Map<String, int>>{};
    for (final word in repo.allWords) {
      final meaning = images.glossary?.meaning(word.id);
      if (meaning == null || !images.contains(word.id)) continue;
      final label = switch (direction.target) {
        'bn' => meaning.bn,
        'es' => meaning.es,
        _ => word.display,
      };
      final key = answerKey(label);
      if (key.isEmpty) continue;
      final term = (word: word, label: label, key: key);
      terms[word.id] = term;
      labels.add(key);
      final counts = pageCounts.putIfAbsent((
        word.topicId,
        word.page,
      ), () => <String, int>{});
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return StudyVisualCatalog._(repo, terms, labels, pageCounts);
  }

  StudyVisualTerm? term(String id) => _terms[id];
  int get distinctLabels => _labels.length;

  List<Word> round(
    Iterable<Word> pool,
    Random random, {
    required int limit,
    bool requiresAlternatives = false,
    bool distinctTargets = false,
    bool unambiguousScene = false,
  }) {
    if (requiresAlternatives && _labels.length < 2) return const [];
    final candidates = pool.toList()..shuffle(random);
    final ids = <String>{}, labels = <String>{};
    final result = <Word>[];
    for (final word in candidates) {
      if (result.length >= limit) break;
      final term = _terms[word.id];
      if (term == null || !ids.add(word.id)) continue;
      if (unambiguousScene &&
          _pageCounts[(word.topicId, word.page)]?[term.key] != 1) {
        continue;
      }
      if (distinctTargets && !labels.add(term.key)) continue;
      result.add(word);
    }
    return List.unmodifiable(result);
  }

  /// Prefer plausible topic/part-of-speech distractors but never duplicate a
  /// translated label. Fill from the available dictionary if necessary.
  List<Word> choices(Word answer, Random random) {
    final term = _terms[answer.id];
    if (term == null) return const [];
    final keys = <String>{term.key};
    final result = [answer];
    void add(Iterable<Word> candidates) {
      for (final word in candidates) {
        if (result.length >= 4) break;
        final option = _terms[word.id];
        if (option != null && keys.add(option.key)) result.add(word);
      }
    }

    add(repo.distractors(answer, 24, random));
    if (result.length < 4) {
      final fallback = _terms.values.map((t) => t.word).toList()
        ..shuffle(random);
      add(fallback);
    }
    return result..shuffle(random);
  }
}
