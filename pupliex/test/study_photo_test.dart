import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/illustrations/vector_art.dart';

Word word(String id) => Word(id: id, label: id, text: id, kind: 'word',
    page: 0, topicId: id.split('_').first);

void main() {
  test('Photo pilot contains only the four reviewed vocabulary IDs', () {
    expect(studyPhotoIds, {'t037_01', 't037_03', 't037_04', 't037_06'});
    for (final id in studyPhotoIds) {
      expect(hasVectorArt(word(id)), isTrue);
    }
  });

  testWidgets('Unmapped words retain the existing renderer', (tester) async {
    await tester.pumpWidget(MaterialApp(home: Scaffold(body:
        StudyPhotoArt(word: word('t001_01')))));
    expect(find.byType(VectorWordArt), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
