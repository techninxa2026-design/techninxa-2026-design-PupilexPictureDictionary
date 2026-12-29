import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/guided/guided_learning.dart';
import 'package:pupliex/v3/guided/focused_practice_picker.dart';
import 'package:pupliex/v3/guided/guided_screen.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'package:pupliex/v3/multilingual/course_practice_hub.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_e_test.dart' show guidedFixture;
import 'v3_phase_d_speech_test.dart' show FakeVoice;

void main() {
  testWidgets(
    'Letter tiles picker opens a saved-only dedicated round and resumes it',
    (t) async {
      sqfliteFfiInit();
      const profile = 'focused-profile', course = 'en-bn';
      final catalog = Catalog.parse(guidedFixture());
      final engine = MultilingualEngine.fromCatalog(
        catalog,
        verifiedActivePacks: {'fixture-pack@1.0.0'},
      );
      final counts = reviewedPracticeCounts(engine, course);
      expect(counts[ReviewedPracticeMode.listening], greaterThan(0));
      expect(counts[ReviewedPracticeMode.typing], greaterThan(0));
      expect(counts[ReviewedPracticeMode.tiles], greaterThan(0));
      late V3Database db;
      await t.runAsync(() async {
        db = await V3Database.open(databaseFactoryFfi, inMemoryDatabasePath);
        await db.importCatalog(catalog);
        await db.createProfile(profile);
        await db.saveSense(profile, course, 'bank-finance', true, timestamp: 1);
      });
      addTearDown(db.close);
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final voice = CourseSpeech(FakeVoice());
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FocusedPracticePicker(
            engine: engine,
            database: db,
            courseId: course,
            profileId: profile,
            mode: GuidedFocusMode.tiles,
            speechService: voice,
          ),
        ),
      );
      Future<void> eventually(Finder finder) async {
        for (var i = 0; i < 100; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 40));
          if (finder.evaluate().isNotEmpty) return;
        }
        fail('Expected $finder');
      }

      Finder k(String id) => find.byKey(ValueKey(id));
      await eventually(k('focused-start'));
      await t.tap(k('focused-saved'));
      await t.pump();
      await eventually(k('focused-start'));
      await t.ensureVisible(k('focused-start'));
      await t.tap(k('focused-start'));
      await t.pump();
      await eventually(k('guided-tile:0'));
      final screen = t.widget<GuidedLearningScreen>(
        find.byType(GuidedLearningScreen),
      );
      final session = await t.runAsync(screen.learning.load);
      expect(session!.tasks.single.senseId, 'bank-finance');
      expect(k('guided-answer'), findsNothing);
      expect(k('guided-production-type'), findsNothing);
      Navigator.of(t.element(find.byType(GuidedLearningScreen))).pop();
      await t.pump(const Duration(milliseconds: 400));
      await eventually(k('focused-resume').hitTestable());
      expect(find.byType(GuidedLearningScreen), findsNothing);
      await t.ensureVisible(k('focused-resume'));
      await t.pumpAndSettle();
      await t.tap(k('focused-resume'));
      await t.pump();
      await eventually(k('guided-tile:0'));
      final reopened = t.widget<GuidedLearningScreen>(
        find.byType(GuidedLearningScreen),
      );
      expect((await t.runAsync(reopened.learning.load))!.id, session.id);
      await t.pumpWidget(const SizedBox.shrink());
      expect(t.takeException(), isNull);
    },
  );
}
