import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/main.dart' as app;
import 'package:pupliex/screens/onboarding_screen.dart';
import 'package:pupliex/v3/preview/edition.dart';
import 'package:pupliex/v3/preview/study_path.dart';
import 'package:pupliex/v3/preview/study_start.dart';

import '../test/support/study_progress.dart';
import 'v3_portable_study_test.dart' show verifyStudyHome;

/// Run only in a staged copy with the dictionary index pinned at build time.
void main() {
  testWidgets(
    'Fresh offline install goes from onboarding straight to the full dictionary',
    (t) async {
      expect(bundledStudy, isTrue);
      resetStudyPreferences();
      await t.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.runAsync(app.main);
      await t.pump();
      // Enter onboarding while the three real picture files decode.
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const ValueKey('welcome-art')), findsOneWidget);
      for (final name in ['Cat', 'Clock', 'Guitar']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.byType(StudyStart), findsNothing);
      expect(find.byType(OnboardingScreen), findsOneWidget);
      final root = t.widget<app.Pupilex>(find.byType(app.Pupilex));
      final store = root.progress;
      addTearDown(store.dispose);
      final data = (repo: root.repo, images: root.generatedImages!);
      expect(data.repo.wordCount, 3347);
      expect(data.images.count, 3347);
      expect(data.images.glossary!.count, 3347);
      // The scene future was created in the real async zone by main().
      final scenes = await t.runAsync(() => data.images.scenes);
      expect(scenes!.pages, hasLength(168));
      final sets = dictionarySets(data.repo);
      expect(sets, hasLength(390));
      expect(sets.expand((s) => s.words), data.repo.allWords);
      // main() created the persistence queue outside the fake test clock.
      await t.runAsync(() async {
        store.completeOnboarding(name: 'Reader', avatar: '🦊', goal: 50);
        await store.flush();
      });
      // The home screen can keep animating while an image is loading.
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      final lesson = find.byKey(const ValueKey('home:resume'));
      final dictionary = find.byKey(const ValueKey('study-library'));
      expect(lesson.hitTestable(), findsOneWidget);
      expect(dictionary.hitTestable(), findsOneWidget);
      expect(t.getBottomLeft(lesson).dy, lessThan(t.getTopLeft(dictionary).dy));
      expect(find.byType(StudyStart), findsNothing);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await verifyStudyHome(t, data);
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
