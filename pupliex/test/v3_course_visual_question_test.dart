import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';
import 'package:pupliex/v3/multilingual/language_rules.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture, approvedFixture;

Catalog visualFixture({bool ambiguous = false}) {
  final raw = ambiguous ? approvedFixture() : approvedDirectFixture();
  for (final id in ['tree', 'book', 'chair']) {
    (raw['concepts'] as List).add({
      'conceptId': id,
      'categoryId': 'test',
      'semanticType': 'noun',
      'difficulty': 1,
      'rightsId': 'fixture-rights',
      'legacyWordIds': <String>[],
    });
    (raw['senses'] as List).add({
      'senseId': id,
      'conceptId': id,
      'meaning': 'synthetic $id',
      'rightsId': 'fixture-rights',
      'reviewStatus': 'approved',
      'legacyWordIds': <String>[],
    });
    for (final lang in ['en', 'bn', 'es']) {
      (raw['lexemes'] as List).add({
        'lexemeId': '$id-$lang',
        'senseId': id,
        'locale': lang,
        'headword': '$id-$lang',
        'acceptedVariants': <String>[],
        'examples': <String>[],
        'partOfSpeech': 'noun',
        'rightsId': 'fixture-rights',
        'reviewStatus': 'approved',
      });
    }
    for (final row in records(raw, 'lessons')) {
      (row['orderedSenseIds'] as List).add(id);
    }
  }
  return Catalog.parse(raw);
}

MultilingualEngine visualEngine(Catalog catalog, {bool duplicate = false}) {
  final pictures = {
    for (final course in catalog.courses.keys)
      course: {
        for (final sense in catalog.senses.keys)
          sense: CoursePicture(
            '$sense.webp',
            duplicate && sense == 'bank-river' ? 'bank-finance' : sense,
            1,
          ),
      },
  };
  return MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
    verifiedPictures: pictures,
  );
}

void main() {
  test('Four distinct approved options and target language for both visual directions', () {
    final engine = visualEngine(visualFixture());
    for (final course in engine.courses.keys) {
      final planner = CourseVisualPlanner(engine, course);
      for (final mode in ReviewedVisualMode.values) {
        final q = planner.question('bank-finance', mode, Random(3));
        expect(q, isNotNull);
        expect(q!.options, hasLength(4));
        expect(
          q.options.where((w) => w.senseId == q.word.senseId),
          hasLength(1),
        );
        expect(
          q.options.map((w) => answerKey(w.target.headword)).toSet(),
          hasLength(4),
        );
        expect(q.word.target.locale, engine.courses[course]!.targetLocale);
        if (mode == ReviewedVisualMode.wordToPicture) {
          expect(
            q.options
                .map((w) => engine.pictures[course]![w.senseId]!.sha256)
                .toSet(),
            hasLength(4),
          );
        }
      }
    }
  });
  test(
    'Duplicate cues and ambiguous word prompt cannot create a graded question',
    () {
      final duplicate = CourseVisualPlanner(
        visualEngine(visualFixture(), duplicate: true),
        'en-bn',
      );
      expect(
        duplicate.question(
          'bank-finance',
          ReviewedVisualMode.pictureToWord,
          Random(1),
        ),
        isNull,
      );
      expect(
        duplicate.question(
          'bank-finance',
          ReviewedVisualMode.wordToPicture,
          Random(1),
        ),
        isNull,
      );
      final reverse = CourseVisualPlanner(
        visualEngine(visualFixture(ambiguous: true)),
        'bn-en',
      );
      expect(
        reverse.question(
          'bank-finance',
          ReviewedVisualMode.wordToPicture,
          Random(1),
        ),
        isNull,
      );
      expect(
        reverse.question(
          'bank-finance',
          ReviewedVisualMode.pictureToWord,
          Random(1),
        ),
        isNotNull,
      );
    },
  );
  test('Recognition event requires ready cues, exact option, and due guard across modes', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('visual-question');
    final db = await V3Database.open(
      databaseFactoryFfi,
      '${dir.path}/test.sqlite',
    );
    try {
      final catalog = visualFixture();
      final engine = visualEngine(catalog);
      await db.importCatalog(catalog);
      await db.createProfile('fixture-profile');
      final planner = CourseVisualPlanner(engine, 'en-bn');
      final q = planner.question(
        'bank-finance',
        ReviewedVisualMode.wordToPicture,
        Random(1),
      )!;
      Future<bool> answer(String selected, bool ready, String event) =>
          planner.recordAnswer(
            db,
            question: q,
            profileId: 'fixture-profile',
            selectedSenseId: selected,
            cuesReady: ready,
            eventId: event,
            sessionId: event,
            timestamp: 1000,
          );
      await expectLater(
        answer(q.word.senseId, false, 'not-ready'),
        throwsA(isA<DataViolation>()),
      );
      await expectLater(
        answer('not-an-option', true, 'bad-option'),
        throwsA(isA<DataViolation>()),
      );
      expect(await db.db.query('events'), isEmpty);
      expect(await answer(q.word.senseId, true, 'valid'), isTrue);
      expect(await answer(q.word.senseId, true, 'not-due'), isFalse);
      expect(
        (await db.progress(
          'fixture-profile',
          'en-bn',
          'bank-finance',
          Skill.recognition,
        ))!['correct'],
        1,
      );
      expect(
        await db.progress(
          'fixture-profile',
          'en-es',
          'bank-finance',
          Skill.recognition,
        ),
        isNull,
      );
      final history = await db.courseProgress('fixture-profile', 'en-bn');
      expect(
        planner.reviewQuestions(
          ReviewedVisualMode.pictureToWord,
          progress: history,
          now: 1001,
          seed: 1,
          dueOnly: true,
        ),
        isEmpty,
      );
      expect(
        planner
            .reviewQuestions(
              ReviewedVisualMode.wordToPicture,
              progress: history,
              now: 1001 + 86400000,
              seed: 1,
              dueOnly: true,
            )
            .map((q) => q.word.senseId),
        ['bank-finance'],
      );
      expect(
        planner
            .reviewQuestions(
              ReviewedVisualMode.wordToPicture,
              progress: history,
              now: 1001,
              seed: 1,
              lessonId: 'en-bn-lesson',
              saved: {'bank-river'},
            )
            .map((q) => q.word.senseId),
        ['bank-river'],
      );
      expect(
        () => planner.reviewQuestions(
          ReviewedVisualMode.pictureToWord,
          progress: history,
          now: 1001,
          seed: 1,
          lessonId: 'en-es-lesson',
        ),
        throwsA(isA<DataViolation>()),
      );
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
}
