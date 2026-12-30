import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_lesson_list.dart';
import 'package:pupliex/v3/multilingual/course_practice_hub.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';

import 'v3_phase_e_test.dart' show guidedFixture;

void main() {
  sqfliteFfiInit();
  final raw = guidedFixture();
  const course = 'en-bn', profile = 'multilingual-local';
  final first = records(
    raw,
    'lessons',
  ).firstWhere((l) => l['courseId'] == course);
  final senses = List<String>.from(first['orderedSenseIds'] as List);
  first['orderedSenseIds'] = senses.take(4).toList();
  first['objectives'] = ['Synthetic first lesson'];
  raw['lessons'] = <Json>[
    ...records(raw, 'lessons'),
    {
      ...first,
      'lessonId': 'fixture-second-lesson',
      'orderedSenseIds': senses.skip(4).toList(),
      'objectives': ['Synthetic second lesson'],
    },
  ];
  final courseRow = records(
    raw,
    'courses',
  ).firstWhere((c) => c['courseId'] == course);
  courseRow['lessonIds'] = [first['lessonId'], 'fixture-second-lesson'];
  final catalog = Catalog.parse(raw);
  final engine = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );
  final lessonId = first['lessonId'] as String;

  test(
    'Approved lesson scope exposes only eligible mode counts in that lesson',
    () {
      final counts = reviewedPracticeCounts(engine, course, lessonId: lessonId);
      expect(counts[ReviewedPracticeMode.guided], 4);
      expect(counts[ReviewedPracticeMode.mixed], 4);
      expect(counts[ReviewedPracticeMode.flashcards], 4);
      expect(counts[ReviewedPracticeMode.listening], 4);
      expect(counts[ReviewedPracticeMode.speaking], 0);
    },
  );

  testWidgets(
    'Reviewed lesson list displays real counts and opens exact lesson',
    (t) async {
      late V3Database db;
      await t.runAsync(() async {
        db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
        await db.importCatalog(catalog);
        await db.createProfile(profile);
      });
      addTearDown(db.close);
      String? opened;
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CourseLessonListScreen(
            engine: engine,
            database: db,
            courseId: course,
            profileId: profile,
            onOpenLesson: (_, lesson) async {
              opened = lesson.id;
            },
          ),
        ),
      );
      final entry = find.byKey(
        const ValueKey('reviewed-lesson:fixture-second-lesson'),
      );
      for (var i = 0; i < 80 && entry.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(entry, findsOneWidget);
      expect(find.text('Synthetic second lesson'), findsOneWidget);
      await t.tap(entry);
      await t.pump();
      expect(opened, 'fixture-second-lesson');
      for (var i = 0; i < 80 && entry.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 40));
      }
      expect(entry, findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Reviewed Words page limits search and rows to selected lesson', (
    t,
  ) async {
    late V3Database db;
    await t.runAsync(() async {
      db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
      await db.importCatalog(catalog);
      await db.createProfile(profile);
    });
    addTearDown(db.close);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CourseVocabularyScreen(
          engine: engine,
          database: db,
          course: engine.courses[course]!,
          lessonId: lessonId,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(
      find.text(engine.word(course, senses.first).target.headword),
      findsOneWidget,
    );
    expect(
      find.text(engine.word(course, senses.last).target.headword),
      findsNothing,
    );
    await t.tap(find.byKey(const ValueKey('open-reviewed-practice-hub')));
    await t.pumpAndSettle();
    final mixed = find.byKey(const ValueKey('reviewed-mode:mixed'));
    await t.ensureVisible(mixed);
    await t.pumpAndSettle();
    await t.tap(mixed);
    await t.pump();
    final selector = find.byKey(const ValueKey('focused-lesson'));
    // The selector renders before the asynchronous SQLite progress and
    // checkpoint reads finish. Wait for the real scoped action as well.
    final start = find.byKey(const ValueKey('focused-start'));
    for (var i = 0; i < 160 && start.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 40));
    }
    expect(start, findsOneWidget);
    expect(t.widget<DropdownButton<String>>(selector).value, lessonId);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
