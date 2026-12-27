import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

/// Owner-only. Run after staging the authorized local dictionary and scenes.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every private page decodes and its regions select the exact dictionary words', () async {
    final repo = await Repository.load();
    final previews = (await GeneratedWordImages.load(repo))!;
    expect(previews.count, 3347);
    final scenes = (await previews.scenes)!;
    expect(scenes.pages, hasLength(168));
    final seen = <String>{};
    final counts = <String, int>{};
    for (final topic in repo.topics) {
      for (var i = 0; i < topic.pages.length; i++) {
        final page = scenes.page(topic.id, i)!;
        counts[page.kind] = (counts[page.kind] ?? 0) + 1;
        final codec = await ui.instantiateImageCodec(
          await page.read(),
          targetWidth: 640,
        );
        try {
          expect(codec.frameCount, 1);
          final frame = await codec.getNextFrame();
          frame.image.dispose();
        } finally {
          codec.dispose();
        }
        for (final region in page.geometry.regions) {
          final word = repo.word(region.senseId)!;
          expect(word.topicId, topic.id);
          expect(word.page, i);
          expect(seen.add(word.id), isTrue);
          expect(page.geometry.hit(region.bounds.center), same(region));
          expect((await previews.read(word.id)).isNotEmpty, isTrue);
        }
      }
    }
    expect(seen, hasLength(repo.wordCount));
    expect(counts['reference-gallery'], 2);
    expect(counts['context-scene'], greaterThanOrEqualTo(10));
    // ignore: avoid_print
    print('Verified page kinds: $counts, exact regions: ${seen.length}');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
