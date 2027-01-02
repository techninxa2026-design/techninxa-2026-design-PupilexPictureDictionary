import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';

import 'v3_course_visual_question_test.dart' show visualFixture, visualEngine;

Catalog memoryFixture() {
  final raw = visualFixture().source;
  (raw['concepts'] as List).add({
    'conceptId': 'lamp',
    'categoryId': 'test',
    'semanticType': 'noun',
    'difficulty': 1,
    'rightsId': 'fixture-rights',
    'legacyWordIds': <String>[],
  });
  (raw['senses'] as List).add({
    'senseId': 'lamp',
    'conceptId': 'lamp',
    'meaning': 'synthetic lamp',
    'rightsId': 'fixture-rights',
    'reviewStatus': 'approved',
    'legacyWordIds': <String>[],
  });
  for (final lang in ['en', 'bn', 'es']) {
    (raw['lexemes'] as List).add({
      'lexemeId': 'lamp-$lang',
      'senseId': 'lamp',
      'locale': lang,
      'headword': 'lamp-$lang',
      'acceptedVariants': <String>[],
      'examples': <String>[],
      'partOfSpeech': 'noun',
      'rightsId': 'fixture-rights',
      'reviewStatus': 'approved',
    });
  }
  for (final row in records(raw, 'lessons')) {
    (row['orderedSenseIds'] as List).add('lamp');
  }
  return Catalog.parse(raw);
}

void main() {
  test('Memory deck requires six distinct approved target labels and picture identities', () {
    final engine = visualEngine(memoryFixture());
    final planner = CourseVisualPlanner(engine, 'en-bn');
    final questions = planner.reviewQuestions(
      ReviewedVisualMode.wordToPicture,
      progress: const [],
      now: 1,
      seed: 1,
    );
    final deck = planner.memoryDeck(questions, Random(1))!;
    expect(deck.tiles, hasLength(12));
    for (final id in deck.tiles.map((t) => t.word.senseId).toSet()) {
      final pair = deck.tiles.where((t) => t.word.senseId == id).toList();
      expect(pair, hasLength(2));
      expect(pair.first.matches(pair.last), isTrue);
    }
    expect(
      deck.tiles
          .where((t) => t.picture)
          .map((t) => engine.pictures['en-bn']![t.word.senseId]!.sha256)
          .toSet(),
      hasLength(6),
    );
    expect(planner.memoryDeck(questions.take(5), Random(1)), isNull);
    final duplicate = CourseVisualPlanner(
      visualEngine(memoryFixture(), duplicate: true),
      'en-bn',
    );
    expect(
      duplicate.memoryDeck(
        duplicate.reviewQuestions(
          ReviewedVisualMode.wordToPicture,
          progress: const [],
          now: 1,
          seed: 1,
        ),
        Random(1),
      ),
      isNull,
    );
  });
  test('A match needs exact paired cards and ready cues, cannot farm recognition credit', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('reviewed-memory');
    final db = await V3Database.open(
      databaseFactoryFfi,
      '${dir.path}/test.sqlite',
    );
    try {
      final catalog = memoryFixture(), engine = visualEngine(catalog);
      await db.importCatalog(catalog);
      await db.createProfile('fixture-profile');
      final planner = CourseVisualPlanner(engine, 'en-bn');
      final deck = planner.memoryDeck(
        planner.reviewQuestions(
          ReviewedVisualMode.wordToPicture,
          progress: const [],
          now: 1,
          seed: 1,
        ),
        Random(1),
      )!;
      final a = 0,
          b = deck.tiles.indexWhere((tile) => deck.tiles[a].matches(tile));
      final wrong = deck.tiles.indexWhere(
        (tile) => tile.word.senseId != deck.tiles[a].word.senseId,
      );
      Future<bool> answer(int end, bool ready, String event) =>
          planner.recordMemoryMatch(
            db,
            deck: deck,
            first: a,
            second: end,
            allCuesReady: ready,
            profileId: 'fixture-profile',
            eventId: event,
            sessionId: 'session',
            timestamp: 1000,
          );
      await expectLater(
        answer(wrong, true, 'wrong-pair'),
        throwsA(isA<DataViolation>()),
      );
      await expectLater(
        answer(b, false, 'not-ready'),
        throwsA(isA<DataViolation>()),
      );
      expect(await db.db.query('events'), isEmpty);
      expect(await answer(b, true, 'matched'), isTrue);
      expect(await answer(b, true, 'matched'), isFalse);
      expect(
        (await db.progress(
          'fixture-profile',
          'en-bn',
          deck.tiles[a].word.senseId,
          Skill.recognition,
        ))!['correct'],
        1,
      );
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
}
