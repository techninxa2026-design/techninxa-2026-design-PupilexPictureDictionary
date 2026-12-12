import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/illustrations/vector_art.dart';

Map<String, dynamic> fixture() => {
  'units': [
    {
      'id': 'u',
      'title': 'Demo',
      'emoji': '📚',
      'color': '6755D8',
      'topics': ['t'],
    },
  ],
  'topics': [
    {
      'id': 't',
      'unit': 'u',
      'title': 'Demo topic',
      'emoji': '📚',
      'pages': [
        {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
      ],
      'words': <Map<String, dynamic>>[
        {
          'id': 'a',
          'label': '1',
          'text': 'apple',
          'kind': 'word',
          'page': 0,
          'hx': .2,
          'hy': .3,
        },
        {'id': 'b', 'label': '2', 'text': ' Apple ', 'kind': 'word', 'page': 0},
        {'id': 'c', 'label': '3', 'text': 'banana', 'kind': 'word', 'page': 0},
        {
          'id': 'd',
          'label': '4',
          'text': 'pencil case',
          'kind': 'word',
          'page': 0,
        },
        {'id': 'e', 'label': '5', 'text': 'orange', 'kind': 'word', 'page': 0},
      ],
    },
  ],
};
List<dynamic> words(Map<String, dynamic> j) =>
    ((j['topics'] as List).first as Map)['words'] as List;
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Repository enforces relationships, immutability and normalized choices',
    () {
      final repo = Repository.fromJson(fixture());
      final w = repo.word('a')!;
      expect(repo.topicOfWord(w).id, 't');
      expect(repo.wordCount, 5);
      expect(repo.search(' APPLE ').length, 2);
      expect(
        repo
            .distractors(w, 3, Random(1))
            .map((w) => normalizedText(w.text))
            .toSet(),
        {'banana', 'pencil case', 'orange'},
      );
      expect(() => repo.allWords.clear(), throwsUnsupportedError);
      expect(repo.word('d')!.spellable, isFalse);
      expect(repo.word('a')!.spellable, isTrue);
    },
  );
  test(
    'Reject duplicate IDs, invalid coordinates and invalid page references',
    () {
      final a = fixture();
      words(a).add(Map<String, dynamic>.from(words(a).first as Map));
      expect(() => Repository.fromJson(a), throwsFormatException);
      final b = fixture();
      (words(b).first as Map)['hx'] = 1.1;
      expect(() => Repository.fromJson(b), throwsFormatException);
      final c = fixture();
      (words(c).first as Map)['page'] = 4;
      expect(() => Repository.fromJson(c), throwsFormatException);
      final d = fixture();
      (words(d).first as Map).remove('hy');
      expect(() => Repository.fromJson(d), throwsFormatException);
    },
  );
  test(
    'Local authorized vocabulary has valid IDs and native coverage',
    () async {
      final repo = await Repository.load();
      expect(repo.units.length, 12);
      expect(repo.topics.length, 128);
      expect(repo.wordCount, 2786);
      expect(repo.imageAssets.length, 168);
      expect(repo.allWords.map((w) => w.id).toSet().length, repo.wordCount);
      expect(repo.allWords.where((w) => w.hasPic).length, 2023);
      expect(repo.learnableTopics.length, 126);
      for (final topic in repo.topics) {
        for (final w in topic.words) {
          expect(w.page, inInclusiveRange(0, topic.pages.length - 1));
          if (w.hasPic) {
            expect(w.hx, inInclusiveRange(0, 1));
            expect(w.hy, inInclusiveRange(0, 1));
          }
        }
      }
      final ids = {
        ...schoolArt.keys,
        ...colorArt.keys,
        ...fruitArt.keys,
        ...weatherArt.keys,
        ...relationArt.keys,
        ...countArt.keys,
        ...measureArt.keys,
        ...kitchenArt.keys,
        ...livingArt.keys,
        ...bathArt.keys,
        ...bedroomArt.keys,
        ...diningArt.keys,
        ...childrenArt.keys,
        ...cleaningArt.keys,
        ...choresArt.keys,
        ...houseArt.keys,
        ...gardenArt.keys,
        ...vegetableArt.keys,
        ...cookingArt.keys,
        ...utensilArt.keys,
        ...meatArt.keys,
        ...deliArt.keys,
        ...packageArt.keys,
        ...marketArt.keys,
        ...marketMeasureArt.keys,
      };
      expect(ids.every((id) => repo.word(id) != null), isTrue);
      expect(repo.allWords.where(hasVectorArt).length, 580);
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      expect(
        manifest.listAssets().any((p) => p.startsWith('assets/art/')),
        isFalse,
      );
    },
    skip: !File('assets/data/pupilex.json').existsSync()
        ? 'Authorized local resource pack is not in this checkout.'
        : false,
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
