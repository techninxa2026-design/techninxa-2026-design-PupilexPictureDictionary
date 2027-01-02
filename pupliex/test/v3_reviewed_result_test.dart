import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_badges.dart';
import 'package:pupliex/v3/guided/guided_learning.dart';
import 'package:pupliex/v3/guided/guided_screen.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_result_celebration.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_e_test.dart' show guidedFixture;
import 'v3_phase_d_speech_test.dart' show FakeVoice;

void main() {
  sqfliteFfiInit();
  final catalog = Catalog.parse(guidedFixture());
  final engine = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );
  const profile = 'result-test-profile', course = 'en-bn';
  final now = DateTime(2026, 1, 4, 10);
  testWidgets(
    'Completed reviewed daily round shows actual recovered retry and new badge, without awarding again',
    (t) async {
      late V3Database db;
      late GuidedLearning learning;
      late GuidedSession state;
      late int eventCount, bonusCount;
      await t.runAsync(() async {
        db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
        await db.importCatalog(catalog);
        await db.createProfile(profile);
        learning = GuidedLearning(
          database: db,
          engine: engine,
          profileId: profile,
          courseId: course,
          dailyDate: now,
          clock: () => now.millisecondsSinceEpoch,
          random: Random(4),
        );
        state = (await learning.start())!;
        String correct() => state.current.choice
            ? state.current.senseId
            : engine.word(course, state.current.senseId).target.headword;
        final wrong = state.current.choice
            ? state.current.options.firstWhere(
                (v) => v != state.current.senseId,
              )
            : 'not the answer';
        state = await learning.answer(state, wrong, cueReady: true);
        state = await learning.advance(state);
        expect(state.stage, GuidedStage.retry);
        state = await learning.answer(state, correct(), cueReady: true);
        state = await learning.advance(state);
        while (!state.complete) {
          state = state.stage == GuidedStage.prompt
              ? await learning.answer(state, correct(), cueReady: true)
              : await learning.advance(state);
        }
        eventCount = (await db.db.query('events')).length;
        bonusCount = (await db.db.query('reviewed_bonus_events')).length;
      });
      addTearDown(db.close);
      Widget app() => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: GuidedLearningScreen(
          learning: learning,
          speechService: CourseSpeech(FakeVoice()),
        ),
      );
      Future<void> waitFor(Finder finder) async {
        for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 40));
        }
        expect(finder, findsOneWidget);
      }

      await t.pumpWidget(app());
      await waitFor(find.byKey(const ValueKey('reviewed-result-recovered')));
      expect(
        t
            .widget<Text>(
              find.byKey(const ValueKey('reviewed-result-recovered')),
            )
            .data,
        contains('1'),
      );
      expect(
        find.byKey(const ValueKey('reviewed-result-badge:first_steps')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('reviewed-result-star:0')),
        findsOneWidget,
      );
      expect(find.byType(ConfettiWidget), findsNothing);
      expect(find.textContaining('Course XP: ${state.xp}'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(app());
      await waitFor(find.byKey(const ValueKey('reviewed-result-recovered')));
      expect(
        find.byKey(const ValueKey('reviewed-result-badge:first_steps')),
        findsNothing,
      );
      await t.runAsync(() async {
        expect((await db.db.query('events')).length, eventCount);
        expect((await db.db.query('reviewed_bonus_events')).length, bonusCount);
        expect(
          (await db.db.query('reviewed_badges')).map((r) => r['badge_id']),
          contains('first_steps'),
        );
      });
      await t.pumpWidget(const SizedBox.shrink());
      expect(t.takeException(), isNull);
    },
  );

  test('Guided picture cue contributes actual visual recall, not an arbitrary event claim', () async {
    final pictures = <String, CoursePicture>{};
    for (var i = 0; i < engine.words(course).length; i++) {
      pictures[engine.words(course)[i].senseId] = CoursePicture(
        'synthetic-only',
        i.toRadixString(16).padLeft(64, '0'),
        1,
      );
    }
    final reviewed = MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
      verifiedPictures: {course: pictures},
    );
    final db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    addTearDown(db.close);
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    final word = reviewed.words(course).first;
    final task = GuidedPlanner(
      reviewed,
      course,
    ).exercise(word, GuidedKind.recognition, Random(1))!;
    expect(task.picture, isTrue);
    expect(
      () => db.recordEvent(
        LearningEvent(
          id: 'forged-picture',
          profileId: profile,
          courseId: course,
          senseId: word.senseId,
          sessionId: 'forged',
          skill: Skill.recognition,
          outcome: Outcome.correct,
          firstAttempt: true,
          timestamp: now.millisecondsSinceEpoch,
          earnedXp: 10,
          cueKind: 'picture',
        ),
      ),
      throwsA(isA<DataViolation>()),
    );
    final seeded = GuidedSession(
      id: 'guided-picture-proof',
      revision: 0,
      tasks: [task],
    );
    await db.writeGuidedCheckpoint(
      profile: profile,
      course: course,
      session: seeded.id,
      expectedRevision: null,
      payload: seeded.toJson(),
    );
    final learning = GuidedLearning(
      database: db,
      engine: reviewed,
      profileId: profile,
      courseId: course,
      clock: () => now.millisecondsSinceEpoch,
      random: Random(1),
    );
    final answer = await learning.answer(
      (await learning.start())!,
      word.senseId,
      cueReady: true,
    );
    await learning.advance(answer);
    final badges = (await CourseBadges.load(
      db,
      reviewed,
      profile,
      course,
      now: now,
    )).badges;
    expect(badges.firstWhere((b) => b.definition.id == 'eagle_eye').current, 1);
  });

  testWidgets(
    'An ungraded result has no earned stars and reduced motion has no confetti',
    (t) async {
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(
            body: CourseResultCelebration(correct: 0, attempted: 0),
          ),
        ),
      );
      expect(find.byIcon(Icons.star_rounded), findsNothing);
      expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(3));
      expect(find.byType(ConfettiWidget), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
