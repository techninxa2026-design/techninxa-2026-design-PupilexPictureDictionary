import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/multilingual/course_flashcard_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/guided/guided_learning.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_flashcards.dart';
import 'package:pupliex/v3/multilingual/course_lesson_list.dart';
import 'package:pupliex/v3/multilingual/course_practice_hub.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_reviewed_badges_units_test.dart' show categorizedFixture;

void main() {
  sqfliteFfiInit();
  const course = 'en-bn';
  final catalog = Catalog.parse(categorizedFixture());
  final base = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );
  final pictures = {
    for (var i = 0; i < base.words(course).length; i++)
      base.words(course)[i].senseId: CoursePicture(
        'synthetic',
        i.toRadixString(16).padLeft(64, '0'),
        1,
      ),
  };
  final engine = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
    verifiedPictures: {course: pictures},
  );

  test('Signed category scopes isolate every candidate and preserve old checkpoint keys', () {
    final topic = engine.topics(course, 'test').single;
    expect(topic.id, 'topic-a');
    final ids = engine.scopeIds(course, categoryId: topic.id)!;
    expect(ids, topic.senseIds);
    expect(ids.length, 4);
    expect(
      engine.scopeIds(course, categoryId: 'unit-b')!.intersection(ids),
      isEmpty,
    );
    expect(
      () => engine.scopeIds(course, categoryId: 'not-approved'),
      throwsA(isA<DataViolation>()),
    );
    final counts = reviewedPracticeCounts(engine, course, categoryId: topic.id);
    expect(counts[ReviewedPracticeMode.guided], 4);
    expect(counts[ReviewedPracticeMode.flashcards], 4);
    expect(counts[ReviewedPracticeMode.pictureQuiz], 4);
    expect(counts[ReviewedPracticeMode.findPicture], 4);
    expect(counts[ReviewedPracticeMode.memory], 0);
    expect(counts[ReviewedPracticeMode.lightning], 4);
    final focus = GuidedFocus(GuidedFocusMode.mixed, categoryId: topic.id);
    expect(focus.key, isNot(const GuidedFocus(GuidedFocusMode.mixed).key));
    expect(
      const GuidedFocus(GuidedFocusMode.mixed).key,
      canonicalJson({
        'mode': 'mixed',
        'lesson': null,
        'saved': false,
        'due': false,
      }),
    );
    final planner = GuidedPlanner(engine, course);
    final tasks = planner.focusedPlan(
      focus,
      progress: [],
      saved: {},
      now: 0,
      seed: 1,
    );
    expect(tasks, isNotEmpty);
    expect(tasks.every((task) => ids.contains(task.senseId)), isTrue);
    expect(
      planner
          .plan(
            progress: [],
            exposures: {},
            now: 0,
            seed: 1,
            categoryId: topic.id,
          )
          .every((task) => ids.contains(task.senseId)),
      isTrue,
    );
    final card = planReviewedFlashcards(
      engine,
      course,
      reviews: [],
      now: 0,
      categoryId: topic.id,
    );
    expect(card.map((word) => word.senseId).toSet(), ids);
    final visual = CourseVisualPlanner(
      engine,
      course,
    ).lightningQuestions(progress: [], now: 0, seed: 1, categoryId: topic.id);
    expect(visual.map((q) => q.word.senseId).toSet(), ids);
  });

  test('A stale scoped checkpoint cannot grade a sense that moved outside its signed topic', () async {
    final db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
    addTearDown(db.close);
    await db.importCatalog(catalog);
    await db.createProfile('category-resume');
    final focus = const GuidedFocus(
      GuidedFocusMode.mixed,
      categoryId: 'topic-a',
    );
    final outside = engine
        .words(course)
        .firstWhere((w) => engine.topicBySense(course)[w.senseId] == 'topic-b');
    final task = GuidedPlanner(
      engine,
      course,
    ).exercise(outside, GuidedKind.recognition, Random(1))!;
    final seeded = GuidedSession(
      id: 'stale-category-session',
      revision: 0,
      tasks: [task],
    );
    await db.writeGuidedCheckpoint(
      profile: 'category-resume',
      course: course,
      session: seeded.id,
      expectedRevision: null,
      payload: seeded.toJson(),
      scope: focus.key,
    );
    final learning = GuidedLearning(
      database: db,
      engine: engine,
      profileId: 'category-resume',
      courseId: course,
      focus: focus,
      clock: () => 1000000,
      random: Random(1),
    );
    final current = (await learning.start())!;
    expect(learning.taskAvailable(current.current), isFalse);
    await expectLater(
      learning.answer(current, outside.senseId, cueReady: true),
      throwsA(isA<DataViolation>()),
    );
    final skipped = await learning.skipUnavailable(current);
    expect(skipped.complete, isTrue);
    expect(skipped.skipped, 1);
    expect(skipped.xp, 0);
    expect(await db.db.query('events'), isEmpty);
    final next = (await learning.start(next: true))!;
    expect(
      next.tasks.every(
        (t) => engine.topicBySense(course)[t.senseId] == 'topic-a',
      ),
      isTrue,
    );
  });

  testWidgets(
    'Library opens a real signed topic and scoped word list excludes the other unit',
    (t) async {
      late V3Database db;
      await t.runAsync(() async {
        db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
        await db.importCatalog(catalog);
        await db.createProfile('multilingual-local');
      });
      addTearDown(db.close);
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      addTearDown(store.dispose);
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: store,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CourseLessonListScreen(
              engine: base,
              database: db,
              courseId: course,
              profileId: 'multilingual-local',
              onOpenLesson: (_, __) async {},
              onOpenCategory: (ctx, id) => Navigator.of(ctx).push(
                MaterialPageRoute<void>(
                  builder: (_) => CourseVocabularyScreen(
                    engine: base,
                    database: db,
                    course: base.courses[course]!,
                    categoryId: id,
                  ),
                ),
              ),
            ),
          ),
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

      final browse = find.byKey(const ValueKey('reviewed-browse-units'));
      await waitFor(browse);
      await t.tap(browse);
      await t.pump();
      final unit = find.byKey(const ValueKey('reviewed-browse-unit:test'));
      await waitFor(unit);
      await t.pumpAndSettle();
      await t.tap(unit);
      await t.pump();
      final topic = find.byKey(const ValueKey('reviewed-browse-topic:topic-a'));
      await waitFor(topic);
      await t.pumpAndSettle();
      await t.tap(topic);
      await t.pumpAndSettle();
      expect(find.text('Topic A'), findsOneWidget);
      final inside = base
          .words(course)
          .firstWhere((w) => base.topicBySense(course)[w.senseId] == 'topic-a');
      final outside = base
          .words(course)
          .firstWhere((w) => base.topicBySense(course)[w.senseId] == 'topic-b');
      expect(find.text(inside.target.headword), findsOneWidget);
      expect(find.text(outside.target.headword), findsNothing);
      final practice = find.byKey(const ValueKey('open-reviewed-practice-hub'));
      await t.ensureVisible(practice);
      await t.tap(practice);
      await t.pumpAndSettle();
      expect(
        t
            .widget<CoursePracticeHubScreen>(
              find.byType(CoursePracticeHubScreen),
            )
            .categoryId,
        'topic-a',
      );
      final flashcards = find.byKey(const ValueKey('reviewed-mode:flashcards'));
      await t.ensureVisible(flashcards);
      await t.tap(flashcards);
      await t.pump();
      await waitFor(find.byKey(const ValueKey('reviewed-flashcard-start')));
      expect(
        t
            .widget<CourseFlashcardPicker>(find.byType(CourseFlashcardPicker))
            .initialCategoryId,
        'topic-a',
      );

      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 5));
      expect(t.takeException(), isNull);
    },
  );
}
