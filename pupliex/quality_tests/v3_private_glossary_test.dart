import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Every word has both draft meanings and is reachable by either language',
    () async {
      final repo = await Repository.load();
      final pictures = (await GeneratedWordImages.load(repo))!;
      final data = pictures.glossary!;
      expect(data.count, repo.wordCount);
      expect(data.unclearCount, 0);
      expect(repo.word('t031_017')!.text, 'toilet');
      expect(repo.word('t031_018')!.text, 'mirror');
      final topics = <String>{};
      final repeated = <String, Set<String>>{};
      for (final w in repo.allWords) {
        final pair = data.meaning(w.id)!;
        expect(data.unresolved(w.id), isFalse);
        topics.add(w.topicId);
        (repeated[w.text.toLowerCase()] ??= <String>{}).add(pair.es);
        for (final q in [pair.bn, pair.es]) {
          expect(q.trim(), isNotEmpty);
          final matches = data.search(repo.allWords, q);
          expect(
            matches.contains(w),
            isTrue,
            reason: 'Unreachable word ${w.id}',
          );
        }
      }
      expect(topics, hasLength(127));
      expect(
        repeated.values.where((e) => e.length >= 3).length,
        greaterThan(1),
      );
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
