import 'dart:io';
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
  sqfliteFfiInit();
  late Directory dir;
  late V3Database db;
  late MultilingualEngine engine;
  const profile = 'focused-profile', course = 'en-bn';
  var now = 1000000;
  Future<V3Database> open() =>
      V3Database.open(databaseFactoryFfi, '${dir.path}/test.sqlite');
  GuidedLearning service([GuidedFocus? focus]) => GuidedLearning(
    database: db,
    engine: engine,
    profileId: profile,
    courseId: course,
    clock: () => now,
    random: Random.secure(),
    focus: focus,
  );
  setUp(() async {
    now = 1000000;
    dir = await Directory.systemTemp.createTemp('focused-guided-');
    db = await open();
    final catalog = Catalog.parse(guidedFixture());
    engine = MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
    );
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    await db.saveSense(profile, course, 'bank-finance', true, timestamp: 1);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test(
    'Focused sessions are saved independently of mixed guidance and mode',
    () async {
      const listen = GuidedFocus(GuidedFocusMode.listening, savedOnly: true);
      const type = GuidedFocus(GuidedFocusMode.typing, savedOnly: true);
      final general = (await service().start())!;
      final l = (await service(listen).start())!;
      final p = (await service(type).start())!;
      expect(l.tasks.single.kind, GuidedKind.listening);
      expect(p.tasks.single.kind, GuidedKind.production);
      expect(l.tasks.single.senseId, 'bank-finance');
      expect(p.tasks.single.senseId, 'bank-finance');
      expect({general.id, l.id, p.id}, hasLength(3));
      await expectLater(
        service(listen).answer(l, 'bank-finance'),
        throwsA(isA<DataViolation>()),
      );
      final result = await service(listen)
          .answer(l, 'bank-finance', cueReady: true);
      expect(result.feedback, Outcome.correct);
      await db.close();
      db = await open();
      expect((await service(listen).load())!.stage, GuidedStage.feedback);
      expect((await service(type).load())!.stage, GuidedStage.prompt);
      expect((await service().load())!.id, general.id);
      expect(await db.db.query('events'), hasLength(1));
    },
  );

  test(
    'Focused due scope excludes early repeated production and fresh words',
    () async {
      const type = GuidedFocus(GuidedFocusMode.typing, savedOnly: true);
      const tiles = GuidedFocus(GuidedFocusMode.tiles, savedOnly: true);
      const due = GuidedFocus(GuidedFocusMode.typing, dueOnly: true);
      expect(await service(due).start(), isNull);
      final learner = service(type);
      final first = (await learner.start())!;
      final target = engine.word(course, first.current.senseId).target.headword;
      final checked = await learner.answer(first, target);
      expect(checked.xp, 10);
      expect((await learner.advance(checked)).complete, isTrue);
      expect(await service(tiles).start(), isNull);
      expect(await service(due).start(), isNull);
      now += 86400000;
      final round = (await service(due).start())!;
      expect(round.tasks.single.senseId, 'bank-finance');
      expect(round.tasks.single.kind, GuidedKind.production);
    },
  );

  test(
    'Schema three upgrades without discarding mixed sessions and ratings',
    () async {
      final previous = (await service().start())!;
      await db.rateFlashcard(
        profile,
        course,
        'bank-finance',
        know: true,
        timestamp: now,
      );
      await db.db.execute('DROP TABLE reviewed_badges');
      await db.db.execute('DROP TABLE reviewed_memory_matches');
      await db.db.execute('DROP TABLE reviewed_lightning_steps');
    await db.db.execute('DROP TABLE reviewed_bonus_events');
      await db.db.execute('DROP TABLE reviewed_round_results');
      await db.db.execute('DROP TABLE reviewed_goal_preferences');
      await db.db.execute('DROP TABLE course_goal_days');
      await db.db.execute('DROP INDEX reviewed_events_course_time');
      await db.db.execute('DROP TABLE focused_guided_sessions');
      await db.db.execute('PRAGMA user_version=3');
      await db.close();
      db = await open();
      expect(await db.db.getVersion(), V3Database.version);
      expect((await service().load())!.id, previous.id);
      expect(await db.flashcardReviews(profile, course), hasLength(1));
      const focus = GuidedFocus(GuidedFocusMode.tiles);
      expect(await service(focus).start(), isNotNull);
      await db.resetCourseProgress(profile, course);
      expect(await service(focus).load(), isNull);
      expect(await service().load(), isNull);
    },
  );
}
