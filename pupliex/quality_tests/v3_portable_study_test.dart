import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/main.dart' show Pupilex;

import '../test/support/world_voice.dart';
import '../test/support/study_progress.dart';

import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/preview/study_file.dart';
import 'package:pupliex/v3/preview/study_path.dart';

import 'v3_private_pages_test.dart' show verifyPrivatePages;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Clean checkout imports every page, keeps the last good file and restarts offline', () async {
    final source = File(Platform.environment['PUPILEX_STUDY_FILE']!);
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(manifest.listAssets(), isNot(contains('assets/data/pupilex.json')));
    final dir = await Directory.systemTemp.createTemp('study-qa-');
    addTearDown(() => dir.delete(recursive: true));
    final store = StudyStore(dir);
    expect(await store.installed(), isNull);
    var bytes = 0;
    final data = await store.install(
      source.openRead(),
      size: await source.length(),
      cancelled: () => false,
      onBytes: (n) => bytes = n,
    );
    expect(bytes, await source.length());
    expect(data.repo.units, hasLength(12));
    expect(data.repo.topics, hasLength(128));
    expect(data.repo.wordCount, 3347);
    expect(data.repo.imageAssets.length, 168);
    expect(data.repo.learnableTopics.length, 127);
    expect(data.repo.allWords.map((w) => w.id).toSet(), hasLength(3347));
    final sets = dictionarySets(data.repo);
    expect(sets, hasLength(390));
    expect(
      sets.expand((s) => s.words).map((w) => w.id),
      data.repo.allWords.map((w) => w.id),
    );
    expect(
      sets.every(
        (s) =>
            s.words.length <= 10 &&
            s.words.isNotEmpty &&
            s.words.every((w) => w.topicId == s.topic.id),
      ),
      isTrue,
    );
    final translations = data.images.glossary!;
    expect(translations.count, 3347);
    for (final word in data.repo.allWords) {
      final pair = translations.meaning(word.id)!;
      expect(pair.bn.trim(), isNotEmpty);
      expect(pair.es.trim(), isNotEmpty);
    }
    await verifyPrivatePages(data.repo, data.images);
    await expectLater(
      store.install(
        Stream.value(List.filled(30, 0)),
        size: 30,
        cancelled: () => false,
      ),
      throwsA(isA<DataViolation>()),
    );
    final restart = (await StudyStore(Directory(dir.path)).installed())!;
    expect(restart.repo.wordCount, 3347);
    expect(restart.images.glossary!.count, 3347);
    final pages = (await restart.images.scenes)!.pages;
    expect(pages, hasLength(168));
    expect(
      await restart.images.read(restart.repo.allWords.last.id),
      isNotEmpty,
    );
    expect(dir.listSync(), hasLength(1));
  }, timeout: const Timeout(Duration(minutes: 6)));

  testWidgets(
    'Actual home opens a translated set and all five visual modes on a compact phone',
    (t) async {
      final source = File(Platform.environment['PUPILEX_STUDY_FILE']!);
      final data = (await t.runAsync(
        () async => (await StudyFile.open(source)).content(),
      ))!;
      final store = await freshStudyProgress();
      store.completeOnboarding(name: 'Reader', avatar: '🦊', goal: 50);
      await store.flush();
      addTearDown(store.dispose);
      await t.binding.setSurfaceSize(const Size(360, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        Pupilex(
          repo: data.repo,
          progress: store,
          speaker: WorldVoice(store),
          generatedImages: data.images,
        ),
      );
      await t.pumpAndSettle();
      Finder k(String key) => find.byKey(ValueKey(key));
      Future<void> tap(String key) async {
        final target = find.byKey(ValueKey(key), skipOffstage: false);
        if (target.evaluate().isEmpty) {
          await t.scrollUntilVisible(
            k(key),
            210,
            scrollable: find.byType(Scrollable).last,
            maxScrolls: 18,
          );
        }
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(k(key));
        await t.pumpAndSettle();
      }

      await tap('study-library');
      await tap('path:englishSpanish');
      final first = dictionarySets(data.repo).first.words.first;
      await tap('study-deck:${first.id}');
      await tap('study-reveal');
      expect(
        find.text(data.images.glossary!.meaning(first.id)!.es),
        findsWidgets,
      );
      await t.pageBack();
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      await tap('nav:Practice');
      for (final mode in ['picture', 'find', 'memory', 'scene', 'lightning']) {
        await tap('practice:mode:$mode');
        await t.ensureVisible(find.text('All topics'));
        await t.pumpAndSettle();
        await t.tap(find.text('All topics'));
        if (mode == 'scene') {
          for (
            var i = 0;
            i < 100 && k('practice-region:0').evaluate().isEmpty;
            i++
          ) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 30)),
            );
            await t.pump(const Duration(milliseconds: 50));
          }
        }
        await t.pumpAndSettle();
        expect(find.text('Unreviewed artwork. No scores.'), findsOneWidget);
        if (mode == 'memory') {
          expect(k('practice-card:11'), findsOneWidget);
        } else {
          if (mode == 'scene') expect(k('practice-region:0'), findsOneWidget);
          await tap('practice-reveal');
          expect(k('practice-comparison'), findsOneWidget);
        }
        await t.pageBack();
        await t.pumpAndSettle();
      }
      expect(store.xp, 0);
      expect(store.sessions, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
