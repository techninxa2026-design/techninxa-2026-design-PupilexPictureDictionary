import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/guided/guided_learning.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_e_test.dart' show guidedFixture;

void main() {
  sqfliteFfiInit();
  final catalog = Catalog.parse(guidedFixture());
  final engine = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );
  const course = 'en-bn', profile = 'daily-profile';
  final day = DateTime(2026, 1, 3, 10);
  test('Mixed lesson round uses unique eligible senses and varied safe skills, shorter if necessary', () {
    final planner = GuidedPlanner(engine, course);
    final lesson = engine.lessons[course]!.first.id;
    final plan = planner.focusedPlan(
      GuidedFocus(GuidedFocusMode.mixed, lessonId: lesson),
      progress: const [],
      saved: const {},
      now: day.millisecondsSinceEpoch,
      seed: 7,
    );
    expect(plan.length, 8);
    expect(plan.map((t) => t.senseId).toSet(), hasLength(8));
    expect(
      plan.map((t) => t.kind).toSet(),
      containsAll([
        GuidedKind.recognition,
        GuidedKind.listening,
        GuidedKind.production,
      ]),
    );
    final saved = planner.focusedPlan(
      GuidedFocus(GuidedFocusMode.mixed, lessonId: lesson, savedOnly: true),
      progress: const [],
      saved: {'bank-finance'},
      now: day.millisecondsSinceEpoch,
      seed: 7,
    );
    expect(saved.single.senseId, 'bank-finance');
  });

  test('Daily challenge checkpoint is independent and one completed round per local day', () async {
    final db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    try {
      await db.importCatalog(catalog);
      await db.createProfile(profile);
      GuidedLearning service([DateTime? daily]) => GuidedLearning(
        database: db,
        engine: engine,
        profileId: profile,
        courseId: course,
        dailyDate: daily,
        clock: () => day.millisecondsSinceEpoch,
        random: Random.secure(),
      );
      final mixed = (await service().start())!;
      final daily = service(day);
      var state = (await daily.start())!;
      expect(state.tasks.length, 8);
      expect(state.tasks.map((t) => t.senseId).toSet(), hasLength(8));
      expect(state.id, isNot(mixed.id));
      while (!state.complete) {
        state = await daily.skip(state);
      }
      expect(state.xp, 0);
      expect(state.skipped, 8);
      expect(
        (await service(day.add(const Duration(hours: 8))).start(next: true))!
            .id,
        state.id,
      );
      expect((await service().load())!.id, mixed.id);
      final next = service(DateTime(2026, 1, 4, 9));
      expect((await next.start())!.id, isNot(state.id));
      expect(await db.db.query('events'), isEmpty);
    } finally {
      await db.close();
    }
  });
}
