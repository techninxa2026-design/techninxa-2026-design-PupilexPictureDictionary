import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/screens/flashcards_screen.dart';
import 'package:pupliex/screens/memory_match_screen.dart';
import 'package:pupliex/screens/speak_screen.dart';
import 'package:pupliex/screens/progress_screen.dart';
import 'package:pupliex/screens/settings_screen.dart';

import 'phase3_engine_test.dart' show makeRepo;

class SettingsTestVoice extends Speaker {
  SettingsTestVoice(super.store);
  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Practice words deduplicate by ID and normalized spelling', () {
    final repo = makeRepo();
    final list = distinctPracticeWords(
      [...repo.allWords, ...repo.allWords],
      limit: 100,
      random: Random(1),
    );
    expect(list.map((w) => w.id).toSet().length, list.length);
    expect(list.map((w) => normalizedText(w.text)).toSet().length, list.length);
  });
  test('Memory deck requires six approved, distinct picture pairs', () {
    final repo = makeRepo();
    final words = [
      for (var i = 0; i < 6; i++)
        Word(
          id: 'm$i',
          label: '$i',
          text: 'Object $i',
          kind: 'word',
          page: 0,
          topicId: 't',
          hx: .2,
          hy: .3,
        ),
    ];
    expect(memoryDeck(repo.allWords, {}), isEmpty);
    expect(memoryDeck(words, {'m0', 'm1', 'm2', 'm3', 'm4'}), isEmpty);
    final deck = memoryDeck(
      words,
      words.map((w) => w.id).toSet(),
      random: Random(1),
    );
    expect(deck.length, 12);
    for (final tile in deck) {
      expect(deck.where(tile.matches).length, 1);
    }
  });
  test(
    'Speech similarity is normalized Levenshtein, not phonetic accuracy',
    () {
      expect(speechSimilarity('Apple', ' APPLE! '), 1);
      expect(speechSimilarity('apple', 'appl'), closeTo(.8, .00001));
      expect(speechPasses('apple', 'appl'), isTrue);
      expect(speechPasses('cat', 'cut'), isFalse);
      expect(speechPasses('apple', ''), isFalse);
      expect(speechPasses('', 'apple'), isFalse);
    },
  );
  test('Calendar spans exactly fourteen local dates across month boundary', () {
    final days = recentDays(DateTime(2027, 1, 3, 23, 59));
    expect(days.length, 14);
    expect(dayKey(days.first), '2026-12-21');
    expect(dayKey(days.last), '2027-01-03');
  });
  testWidgets(
    'Settings route saves profile and preserves it after progress reset',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      store.completeOnboarding(name: 'Student', avatar: '🦊', goal: 50);
      store.addXp(60);
      await store.flush();
      await tester.pumpWidget(
        Pupilex(
          repo: makeRepo(),
          progress: store,
          speaker: SettingsTestVoice(store),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(TextField),
        ),
        'Explorer',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Save settings'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(SettingsScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text('Save settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save settings'));
      await tester.pumpAndSettle();
      expect(store.name, 'Explorer');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Reset learning progress'),
        150,
        scrollable: find
            .descendant(
              of: find.byType(SettingsScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text('Reset learning progress'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(store.xp, 60);
      await tester.tap(find.text('Reset learning progress'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset progress'));
      await tester.pumpAndSettle();
      expect(store.xp, 0);
      expect(store.name, 'Explorer');
      await tester.pumpWidget(const SizedBox());
      await store.flush();
      store.dispose();
    },
  );
}
