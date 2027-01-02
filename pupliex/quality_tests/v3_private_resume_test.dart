import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/v3/preview/picture_study.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

import '../test/support/study_progress.dart';
import '../test/support/world_voice.dart';

/// Actual full owner-private dictionary, exact Home shortcut and word identity.
/// This test runs only in a staged, authorized private copy.
void main() {
  testWidgets(
    'Home resumes the last saved dictionary direction at its exact word',
    (t) async {
      final data = (await t.runAsync(() async {
        final repo = await Repository.load();
        final images = (await GeneratedWordImages.load(repo))!;
        await images.scenes;
        return (repo: repo, images: images);
      }))!;
      expect(data.repo.wordCount, 3347);
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      store.completeOnboarding(name: 'Reader', avatar: '🦊', goal: 60);
      store.updateSettings(autoSpeak: false);
      await store.flush();
      final speaker = WorldVoice(store);
      await t.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      for (final direction in [
        StudyDirection.englishBengali,
        StudyDirection.bengaliEnglish,
        StudyDirection.englishSpanish,
      ]) {
        const wordId = 't031_017';
        expect(await store.bookmarkReading(direction.name, wordId), isTrue);
        await t.pumpWidget(
          Pupilex(
            repo: data.repo,
            progress: store,
            speaker: speaker,
            generatedImages: data.images,
          ),
        );
        await t.pump(const Duration(seconds: 2));
        final resume = find.byKey(const ValueKey('home:reading-resume'));
        await t.scrollUntilVisible(
          resume,
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await t.ensureVisible(resume);
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('study-library')), findsOneWidget);
        await t.tap(resume);
        await t.pumpAndSettle();
        final lesson = t.widget<PictureStudy>(find.byType(PictureStudy));
        expect(lesson.fixedDirection, direction);
        expect(lesson.words.first.id, wordId);
        expect(store.readingPosition(direction.name), wordId);
        expect(store.xp, 0);
        expect(store.sessions, 0);
        expect(store.wordsSeen, 0);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox.shrink());
        await t.pump();
        await store.flush();
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
