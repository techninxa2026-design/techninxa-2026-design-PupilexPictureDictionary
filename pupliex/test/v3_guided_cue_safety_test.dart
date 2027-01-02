import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/guided/guided_learning.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_e_test.dart' show guidedFixture;

void main() {
  const course = 'en-bn', profile = 'duplicate-cue-profile';
  MultilingualEngine engine({bool ambiguous = false}) {
    final raw = guidedFixture();
    if (ambiguous) {
      for (final row in records(raw, 'lexemes')) {
        if (row['locale'] == 'en' && row['senseId'] == 'bank-river') {
          row['headword'] = 'bank';
        }
      }
    }
    final same = List.filled(64, 'a').join();
    return MultilingualEngine.fromCatalog(
      Catalog.parse(raw),
      verifiedActivePacks: {'fixture-pack@1.0.0'},
      verifiedPictures: {
        course: {
          'bank-finance': CoursePicture('/fixture/finance.webp', same, 1),
          'bank-river': CoursePicture('/fixture/river.webp', same, 1),
        },
      },
    );
  }

  test('Guided recognition never scores a digest shared by distinct approved senses', () {
    final unique = engine();
    final fallback = GuidedPlanner(unique, course).exercise(
      unique.word(course, 'bank-finance'),
      GuidedKind.recognition,
      Random(1),
    )!;
    expect(fallback.picture, isFalse);
    final ambiguous = engine(ambiguous: true);
    expect(
      GuidedPlanner(ambiguous, course).exercise(
        ambiguous.word(course, 'bank-finance'),
        GuidedKind.recognition,
        Random(1),
      ),
      isNull,
    );
  });

  test('Previously saved ambiguous cue cannot earn a reviewed event after reopening', () async {
    sqfliteFfiInit();
    final db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    try {
      final current = engine();
      await db.importCatalog(Catalog.parse(guidedFixture()));
      await db.createProfile(profile);
      final task = GuidedTask(
        'bank-finance',
        GuidedKind.recognition,
        options: ['bank-finance', 'bank-river'],
        picture: true,
      );
      final old = GuidedSession(
        id: 'previous-round',
        revision: 0,
        tasks: [task],
      );
      await db.writeGuidedCheckpoint(
        profile: profile,
        course: course,
        session: old.id,
        expectedRevision: null,
        payload: old.toJson(),
      );
      final learner = GuidedLearning(
        database: db,
        engine: current,
        profileId: profile,
        courseId: course,
        clock: () => 1000,
      );
      final resumed = (await learner.start())!;
      await expectLater(
        learner.answer(resumed, 'bank-finance', cueReady: true),
        throwsA(isA<DataViolation>()),
      );
      expect(await db.db.query('events'), isEmpty);
      expect((await learner.skip(resumed)).complete, isTrue);
    } finally {
      await db.close();
    }
  });
}
