import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/screens/reference_gallery_screen.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/screens/unit_screen.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

import '../test/support/study_progress.dart';
import '../test/support/world_voice.dart';

/// Owner-only navigation acceptance: no private vocabulary is embedded in
/// this test. The full pinned dictionary must be staged before running it.
/// The separate page integrity test validates every raster and region.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Every Home rail unit and all dictionary topics open the exact route',
    (t) async {
      final data = (await t.runAsync(() async {
        final repo = await Repository.load();
        final images = (await GeneratedWordImages.load(repo))!;
        return (repo: repo, images: images);
      }))!;
      expect(data.repo.units, hasLength(12));
      expect(data.repo.topics, hasLength(128));
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      store.completeOnboarding(name: 'Reader', avatar: '🦊', goal: 60);
      store.updateSettings(autoSpeak: false, haptics: false);
      await store.flush();
      await t.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        Pupilex(
          repo: data.repo,
          progress: store,
          speaker: WorldVoice(store),
          generatedImages: data.images,
        ),
      );
      await t.pump(const Duration(seconds: 2));

      final home = find.byKey(const PageStorageKey('home'));
      final rail = find.byKey(const PageStorageKey('home-units'));
      final seenUnits = <String>{};
      final seenTopics = <String>{};
      var galleries = 0;

      Future<void> settleRoute() async {
        await t.pump();
        await t.pump(const Duration(milliseconds: 400));
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump();
        expect(t.takeException(), isNull);
      }

      Future<void> visible(
        Finder target,
        Finder scrollable, {
        double delta = 220,
      }) async {
        if (target.evaluate().isEmpty) {
          await t.scrollUntilVisible(
            target,
            delta,
            scrollable: scrollable,
            maxScrolls: 80,
          );
        }
        await t.ensureVisible(target);
        await t.pump(const Duration(milliseconds: 300));
      }

      await visible(
        rail,
        find.descendant(of: home, matching: find.byType(Scrollable)).first,
      );
      for (final unit in data.repo.units) {
        final target = find.descendant(
          of: rail,
          matching: find.text(unit.title),
        );
        await visible(
          target,
          find.descendant(of: rail, matching: find.byType(Scrollable)).first,
        );
        await t.tap(target.first);
        await settleRoute();
        final screen = find.byType(UnitScreen);
        expect(screen, findsOneWidget);
        expect(t.widget<UnitScreen>(screen).unit.id, unit.id);
        expect(seenUnits.add(unit.id), isTrue);

        final unitPage = find.byKey(PageStorageKey('unit:${unit.id}'));
        final scroll = find
            .descendant(of: unitPage, matching: find.byType(Scrollable))
            .first;
        for (final topic in data.repo.topicsOf(unit)) {
          final node = find.byKey(ValueKey('path:${topic.id}'));
          await visible(node, scroll);
          await t.tap(node);
          await settleRoute();
          final regular = find.byType(TopicScreen);
          final gallery = find.byType(ReferenceGalleryScreen);
          if (regular.evaluate().isNotEmpty) {
            expect(regular, findsOneWidget);
            expect(t.widget<TopicScreen>(regular).topic.id, topic.id);
            Navigator.of(t.element(regular)).pop();
          } else {
            expect(gallery, findsOneWidget);
            expect(
              t.widget<ReferenceGalleryScreen>(gallery).topic.id,
              topic.id,
            );
            galleries++;
            Navigator.of(t.element(gallery)).pop();
          }
          expect(seenTopics.add(topic.id), isTrue);
          await settleRoute();
          expect(screen, findsOneWidget);
        }
        Navigator.of(t.element(screen)).pop();
        await settleRoute();
        expect(rail, findsOneWidget);
      }
      expect(seenUnits, hasLength(12));
      expect(seenTopics, hasLength(128));
      expect(seenTopics, data.repo.topics.map((topic) => topic.id).toSet());
      expect(galleries, 1);
      expect(store.xp, 0);
      expect(store.sessions, 0);
      // ignore: avoid_print
      print(
        'Opened ${seenUnits.length} Home rail units, ${seenTopics.length} exact topic routes including $galleries gallery.',
      );
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump();
      await store.flush();
    },
    timeout: const Timeout(Duration(minutes: 10)),
  );
}
