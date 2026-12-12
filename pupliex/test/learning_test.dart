import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/catalog.dart';
import 'package:pupliex/learning.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Category choices contain one correct theme', () {
    final w = vocabulary.first;
    final result = categoryOptions(w, random: Random(42));
    expect(result.length, 4);
    expect(result.toSet().length, 4);
    expect(result, contains(unitFor(w)));
  });
  test('All illustrated pages indexed exactly once', () {
    expect(
      lessons.map((l) => l.page).toList(),
      List.generate(168, (i) => i + 11),
    );
    expect(lessons.map((l) => l.unit).toSet().length, 12);
    expect(vocabulary.length, 2318);
    expect(lessons.every((l) => l.words.isNotEmpty), isTrue);
  });
  test('Answer normalization and options', () {
    expect(normalize('  DRIVER’S   LICENSE '), "driver's license");
    final target = const Word(1, 'apple');
    final choices = options(target, [
      target,
      const Word(1, 'banana'),
      const Word(1, 'pear'),
      const Word(1, 'orange'),
    ], random: Random(1));
    expect(choices.length, 4);
    expect(choices.toSet().length, 4);
    expect(choices, contains('apple'));
  });
  test('Spaced review schedule', () {
    final now = DateTime(2026, 1, 1);
    expect(nextReview(now, 0, true), now.add(const Duration(days: 1)));
    expect(nextReview(now, 4, true), now.add(const Duration(days: 30)));
    expect(nextReview(now, 3, false), now.add(const Duration(minutes: 10)));
  });
  test(
    'Progress survives reload and custom entries are deduplicated',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final s = Learning(prefs)..load();
      final w = s.all.first;
      await s.answer(w, true);
      await s.toggle(w);
      await s.linkPicture(w, [.1, .2, .3, .4]);
      await s.add(lessons.first, 'new practice word');
      await s.add(lessons.first, 'NEW PRACTICE WORD');
      final reloaded = Learning(prefs)..load();
      expect(reloaded.todayXp, 10);
      expect(reloaded.streak, 1);
      expect(reloaded.level(w), 1);
      expect(reloaded.xp, 10);
      expect(reloaded.saved, contains(w.id));
      expect(reloaded.pictureRects[w.id], [.1, .2, .3, .4]);
      expect(
        reloaded
            .words(lessons.first)
            .where((w) => w.text == 'new practice word')
            .length,
        1,
      );
    },
  );
}
