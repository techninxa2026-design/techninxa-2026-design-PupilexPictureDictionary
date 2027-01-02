import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/multilingual/course_flashcards.dart';

import 'v3_course_visual_question_test.dart' show visualFixture, visualEngine;

void main() {
  test(
    'Flashcards order due, unrated, then later; filters are course-local',
    () {
      final engine = visualEngine(visualFixture());
      final history = [
        {'sense_id': 'bank-finance', 'box': 1, 'due_at': 100, 'last_at': 1},
        {'sense_id': 'bank-river', 'box': 2, 'due_at': 1000, 'last_at': 1},
      ];
      final words = planReviewedFlashcards(
        engine,
        'en-bn',
        reviews: history,
        now: 200,
      );
      expect(words.first.senseId, 'bank-finance');
      expect(words.last.senseId, 'bank-river');
      expect(
        planReviewedFlashcards(
          engine,
          'en-bn',
          reviews: history,
          now: 200,
          dueOnly: true,
        ).single.senseId,
        'bank-finance',
      );
      expect(
        planReviewedFlashcards(
          engine,
          'en-bn',
          reviews: history,
          now: 200,
          saved: {'tree'},
        ).single.senseId,
        'tree',
      );
    },
  );
  testWidgets(
    'Rating is only available after reveal, advances exactly once and does not claim graded XP',
    (t) async {
      final engine = visualEngine(visualFixture());
      final cards = engine.words('en-bn').take(2).toList();
      final logged = <Object>[];
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CourseFlashcardsScreen(
            cards: cards,
            pictures: const {},
            onRate: (word, know) async {
              logged.add((word.senseId, know));
              return true;
            },
          ),
        ),
      );
      expect(find.text(cards.first.target.headword), findsNothing);
      expect(
        find.byKey(const ValueKey('reviewed-flashcard-know')),
        findsNothing,
      );
      final flip = find.byKey(const ValueKey('reviewed-flashcard-flip'));
      await t.tap(flip);
      await t.pumpAndSettle();
      expect(find.text(cards.first.target.headword), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('reviewed-flashcard-know')));
      await t.pumpAndSettle();
      expect(logged, [(cards.first.senseId, true)]);
      expect(find.text(cards.last.target.headword), findsNothing);
      await t.tap(flip);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('reviewed-flashcard-again')));
      await t.pumpAndSettle();
      expect(logged, [
        (cards.first.senseId, true),
        (cards.last.senseId, false),
      ]);
      expect(
        find.byKey(const ValueKey('reviewed-flashcard-result')),
        findsOneWidget,
      );
      expect(
        find.text('Self-check only: no automatic grade or XP.'),
        findsOneWidget,
      );
    },
  );
}
