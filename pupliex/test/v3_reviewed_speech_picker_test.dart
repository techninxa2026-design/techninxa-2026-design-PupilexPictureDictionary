import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_practice_hub.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'package:pupliex/v3/multilingual/course_speech_picker.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;
import 'v3_phase_d_ui_test.dart'
    show RecordingCourseRepository, NearRecognition;
import 'v3_phase_d_recognition_test.dart' show FakeRecognition;
import 'v3_phase_d_speech_test.dart' show FakeVoice;

void main() {
  final catalog = Catalog.parse(approvedDirectFixture());
  final engine = MultilingualEngine.fromCatalog(
    catalog,
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );
  const courseId = 'en-es', profile = 'multilingual-local';
  final course = engine.courses[courseId]!;
  final word = engine.word(courseId, 'bank-finance');

  test(
    'Speech scope includes only approved distinct due or fresh target prompts',
    () {
      final rows = <Json>[
        {
          'sense_id': 'bank-finance',
          'skill': 'speech',
          'correct': 1,
          'wrong': 0,
          'due_at': 50,
        },
        {
          'sense_id': 'bank-river',
          'skill': 'speech',
          'correct': 1,
          'wrong': 0,
          'due_at': 150,
        },
      ];
      final due = reviewedSpeechWords(
        engine,
        courseId,
        progress: rows,
        now: 100,
        dueOnly: true,
      );
      expect(due.map((w) => w.senseId), ['bank-finance']);
      expect(
        reviewedSpeechWords(
          engine,
          courseId,
          progress: rows,
          now: 100,
          saved: {'bank-river'},
        ),
        isEmpty,
      );
      expect(
        reviewedPracticeCounts(engine, courseId)[ReviewedPracticeMode.speaking],
        2,
      );
    },
  );

  testWidgets(
    'Dedicated speech starts concealed and requires an actual confirmed transcript',
    (t) async {
      final recorder = RecordingCourseRepository();
      final mic = NearRecognition();
      await t.pumpWidget(
        MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: CourseWordScreen(
            engine: engine,
            database: recorder,
            course: course,
            word: word,
            initialPracticeSkill: Skill.speech,
            recognition: mic,
            speechService: CourseSpeech(FakeVoice()),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text(word.target.headword), findsNothing);
      expect(t.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
      expect(
        t
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Check answer'),
            )
            .onPressed,
        isNull,
      );
      await t.tap(find.text('Start microphone'));
      await t.pumpAndSettle();
      expect(recorder.events, isEmpty);
      expect(mic.selected, ['es_ES']);
      await t.tap(find.text('Check answer'));
      await t.pumpAndSettle();
      expect(recorder.events.single.skill, Skill.speech);
      expect(recorder.events.single.outcome, Outcome.correct);
    },
  );

  testWidgets(
    'Unavailable microphone fallback earns only explicitly chosen typing',
    (t) async {
      final recorder = RecordingCourseRepository();
      final mic = FakeRecognition()..enabled = false;
      await t.pumpWidget(
        MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: CourseWordScreen(
            engine: engine,
            database: recorder,
            course: course,
            word: word,
            initialPracticeSkill: Skill.speech,
            recognition: mic,
            speechService: CourseSpeech(FakeVoice()),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Start microphone'));
      await t.pumpAndSettle();
      expect(recorder.events, isEmpty);
      await t.tap(find.byKey(const ValueKey('course-speech-type-fallback')));
      await t.pumpAndSettle();
      expect(t.widget<TextField>(find.byType(TextField)).readOnly, isFalse);
      expect(find.text('Start microphone'), findsNothing);
      await t.enterText(find.byType(TextField), word.target.headword);
      await t.pumpAndSettle();
      await t.tap(find.text('Check answer'));
      await t.pumpAndSettle();
      expect(recorder.events.single.skill, Skill.production);
    },
  );

  testWidgets(
    'Speaking picker opens the exact saved sense without disclosing answers',
    (t) async {
      sqfliteFfiInit();
      late V3Database db;
      await t.runAsync(() async {
        db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
        await db.importCatalog(catalog);
        await db.createProfile(profile);
        await db.saveSense(
          profile,
          courseId,
          'bank-finance',
          true,
          timestamp: 1,
        );
      });
      addTearDown(db.close);
      String? opened;
      await t.pumpWidget(
        MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: CourseSpeechPicker(
            engine: engine,
            database: db,
            profileId: profile,
            courseId: courseId,
            onOpenWord: (_, w) async {
              opened = w.senseId;
            },
          ),
        ),
      );
      Future<void> waitFor(Finder finder) async {
        for (var i = 0; i < 80; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 40));
          if (finder.evaluate().isNotEmpty) return;
        }
        fail('Expected $finder');
      }

      final start = find.byKey(const ValueKey('reviewed-speech-start'));
      await waitFor(start);
      await t.tap(find.byKey(const ValueKey('reviewed-speech-saved')));
      await t.pump();
      await waitFor(start);
      expect(find.text(word.target.headword), findsNothing);
      await t.tap(start);
      await t.pump();
      expect(opened, 'bank-finance');
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
