import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Private language pack covers every word or records an explicit source hold', () async {
    final repo = await Repository.load();
    final pictures = (await GeneratedWordImages.load(repo))!;
    final data = pictures.glossary!;
    expect(data.count + data.unclearCount, repo.wordCount);
    expect(data.count, greaterThanOrEqualTo(3345));
    final samples = <String>{};
    for (final w in repo.allWords) {
      final pair = data.meaning(w.id);
      if (pair == null) {
        expect(data.unresolved(w.id), isTrue);
      } else {
        expect(data.unresolved(w.id), isFalse);
        expect(pair.bn, isNotEmpty);
        expect(pair.es, isNotEmpty);
        if (samples.add(w.topicId)) {
          for (final q in [pair.bn, pair.es]) {
            expect(data.search(repo.allWords, q), contains(w));
          }
        }
      }
    }
    expect(samples, hasLength(127));
    final repeated = <String, Set<String>>{};
    for (final w in repo.allWords) {
      final pair = data.meaning(w.id);
      if (pair != null) {
        (repeated[w.text.toLowerCase()] ??= <String>{}).add(pair.es);
      }
    }
    expect(repeated.values.where((e) => e.length >= 3).length, greaterThan(1));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
