import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/vocabulary_editorial.dart';

void main() {
  test('Editorial corrections match only exact damaged source labels and preserve stable IDs', () {
    expect(sourceEditorialCorrections.length, 14);
    for (final e in sourceEditorialCorrections.entries) {
      expect(correctedSourceText(e.key, e.value.$1), e.value.$2);
      expect(
        correctedSourceText(e.key, 'already corrected'),
        'already corrected',
      );
    }
    for (final id in ['t002_0B','t010_010','t016_026','t031_017','t031_018']) {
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
}
