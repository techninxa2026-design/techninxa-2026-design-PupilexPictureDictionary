import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/vocabulary_editorial.dart';

void main() {
  test('Editorial corrections match only exact damaged source labels and preserve stable IDs', () {
    expect(sourceEditorialCorrections.length, 23);
    for (final e in sourceEditorialCorrections.entries) {
      final word = Word.fromJson({
        'id': e.key,
        'label': '1',
        'text': e.value.$1,
        'kind': 'word',
        'page': 0,
      }, topicId: e.key.split('_').first);
      expect(word.sourceText, e.value.$1);
      expect(word.speech, e.value.$2);
      expect(word.text, e.value.$2);
      expect(correctedSourceText(e.key, e.value.$1), e.value.$2);
      expect(
        correctedSourceText(e.key, 'already corrected'),
        'already corrected',
      );
    }
    for (final id in ['t002_0B', 't010_010', 't016_026']) {
      expect(sourceEditorialCorrections.containsKey(id), isFalse);
    }
    final w = Word.fromJson({
      'id': 't052_140',
      'label': '40',
      'text': 'dow tie',
      'kind': 'word',
      'page': 0,
    }, topicId: 't052');
    expect(w.id, 't052_140');
    expect(w.text, 'bow tie');
  });

  test(
    'Confirmed bathroom corrections preserve identity, speech and spelling',
    () {
      for (final (id, source, corrected) in const [
        ('t031_017', 'tone', 'toilet'),
        ('t031_018', 'rica', 'mirror'),
      ]) {
        final word = Word.fromJson({
          'id': id,
          'label': id,
          'text': source,
          'kind': 'word',
          'page': 0,
        }, topicId: 't031');
        expect(word.id, id);
        expect(word.sourceText, source);
        expect(word.text, corrected);
        expect(word.speech, corrected);
        expect(word.letters, corrected);
        expect(correctedSourceText('other', source), source);
        expect(correctedSourceText(id, 'different'), 'different');
      }
    },
  );
}
