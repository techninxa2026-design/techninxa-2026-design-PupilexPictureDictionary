import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/v3/preview/picture_study.dart';
import 'package:pupliex/v3/preview/study_production.dart';
import 'package:pupliex/v3/preview/study_review_schedule.dart';

StudyProductionPrompt prompt(String id, String target) => (
  word: Word(
    id: id,
    label: id,
    text: 'box',
    kind: 'word',
    page: 0,
    topicId: 't',
  ),
  source: 'box',
  target: target,
  tiles: [target],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Draft review ratings persist independently by direction and skill, with exact intervals', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    var now = 1000000;
    final a = prompt('a', 'বাক্স'), b = prompt('b', 'বই');
    Future<StudyReviewSchedule> open(
      StudyDirection dir,
      StudyReviewSkill skill, [
      List<StudyProductionPrompt>? scope,
    ]) => StudyReviewSchedule.open(
      prefs,
      direction: dir,
      skill: skill,
      prompts: scope ?? [a, b],
      clock: () => now,
    );
    final dir = StudyDirection.englishBengali,
        skill = StudyReviewSkill.production;
    var schedule = await open(dir, skill);
    expect(schedule.due, isEmpty);
    expect(schedule.newWords.map((p) => p.word.id), ['a', 'b']);
    expect(await schedule.rate(a, remembered: true), isTrue);
    expect(schedule.entry(a)!.box, 1);
    expect(
      schedule.entry(a)!.dueAt,
      now + const Duration(days: 1).inMilliseconds,
    );
    expect(await schedule.rate(a, remembered: true), isFalse);
    expect(schedule.newWords.map((p) => p.word.id), ['b']);
    final other = await open(StudyDirection.englishSpanish, skill);
    final listening = await open(dir, StudyReviewSkill.listening);
    expect(other.newWords, hasLength(2));
    expect(listening.newWords, hasLength(2));
    schedule = await open(dir, skill);
    expect(schedule.entry(a)!.box, 1);
    expect(schedule.due, isEmpty);
    expect(schedule.scheduledCount, 1);
    for (final days in [1, 3, 7, 14, 30]) {
      now += Duration(days: days).inMilliseconds;
      expect(schedule.due.single.word.id, 'a');
      expect(await schedule.rate(a, remembered: true), isTrue);
    }
    expect(schedule.entry(a)!.box, 5);
    expect(
      schedule.entry(a)!.dueAt,
      now + const Duration(days: 30).inMilliseconds,
    );
    now += const Duration(days: 30).inMilliseconds;
    expect(await schedule.rate(a, remembered: false), isTrue);
    expect(schedule.entry(a)!.box, 4);
    expect(
      schedule.entry(a)!.dueAt,
      now + const Duration(minutes: 10).inMilliseconds,
    );
    now += const Duration(minutes: 10).inMilliseconds;
    expect(await schedule.rate(b, remembered: false), isTrue);
    expect(schedule.entry(b)!.box, 0);
    now += const Duration(minutes: 10).inMilliseconds;
    expect(schedule.due.map((p) => p.word.id), ['a', 'b']);
    final changed = await open(dir, skill, [prompt('a', 'নতুন'), b]);
    expect(changed.entry(prompt('a', 'নতুন')), isNull);
    expect(changed.newWords.single.word.id, 'a');
    expect(changed.entry(b), isNotNull);
    expect(
      prefs.getKeys().where((k) => !k.startsWith('pupilex.v3.draftReview.')),
      isEmpty,
    );
  });
  test(
    'Malformed and stale rows fail closed without affecting valid rows',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final a = prompt('a', 'caja'), b = prompt('b', 'libro');
      final dir = StudyDirection.englishSpanish,
          skill = StudyReviewSkill.recognition;
      var schedule = await StudyReviewSchedule.open(
        prefs,
        direction: dir,
        skill: skill,
        prompts: [a, b],
        clock: () => 100,
      );
      expect(await schedule.rate(a, remembered: false), isTrue);
      final key = prefs.getKeys().single;
      final raw = jsonDecode(prefs.getString(key)!) as Map<String, dynamic>;
      (raw['entries'] as Map)['b'] = {
        'revision': 'not-a-hash',
        'box': 99,
        'dueAt': -1,
      };
      await prefs.setString(key, jsonEncode(raw));
      schedule = await StudyReviewSchedule.open(
        prefs,
        direction: dir,
        skill: skill,
        prompts: [a, b],
        clock: () => 100,
      );
      expect(schedule.entry(a)!.box, 0);
      expect(schedule.entry(b), isNull);
      expect(schedule.newWords.single.word.id, 'b');
    },
  );
  test('Overlapping schedule snapshots cannot double-write a rating or erase other topics', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final a = prompt('a', 'caja'), b = prompt('b', 'libro');
    var now = 1000;
    Future<StudyReviewSchedule> open(List<StudyProductionPrompt> scope) =>
        StudyReviewSchedule.open(
          prefs,
          direction: StudyDirection.englishSpanish,
          skill: StudyReviewSkill.production,
          prompts: scope,
          clock: () => now,
        );
    final first = await open([a, b]);
    final second = await open([a]);
    final results = await Future.wait([
      first.rate(a, remembered: true),
      second.rate(a, remembered: true),
    ]);
    expect(results.where((ok) => ok), hasLength(1));
    final full = await open([a, b]);
    expect(full.entry(a)!.box, 1);
    expect(await full.rate(b, remembered: false), isTrue);
    now += const Duration(days: 1).inMilliseconds;
    final scoped = await open([a]);
    expect(await scoped.rate(a, remembered: true), isTrue);
    final reopened = await open([a, b]);
    expect(reopened.entry(a)!.box, 2);
    expect(reopened.entry(b)!.box, 0);
    expect(reopened.due.single.word.id, 'b');
  });
}
