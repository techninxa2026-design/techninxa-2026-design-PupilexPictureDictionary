import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/main.dart' show Pupilex;
import 'package:pupliex/v3/preview/private_glossary.dart';
import 'package:pupliex/v3/preview/private_scenes.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';

import '../test/support/study_progress.dart';
import '../test/support/world_voice.dart';
import '../test/v3_generated_word_images_test.dart' show PreviewBundle, folder;

/// An in-memory catalog for visual review. Only the three public word
/// pictures are needed. Never load or export anyone's private dictionary.
Future<({Repository repo, GeneratedWordImages images})> _samples() async {
  const cards = [
    ('cat', 't101_09', 'বিড়াল', 'gato'),
    ('clock', 't001_110', 'ঘড়ি', 'reloj'),
    ('guitar', 't091_011', 'গিটার', 'guitarra'),
  ];
  Uint8List encode(Object data) => Uint8List.fromList(utf8.encode(jsonEncode(data)));
  String hash(List<int> bytes) => sha256.convert(bytes).toString();
  final source = {
    'units': [
      {'id': 'u', 'title': 'Sample', 'emoji': '📚', 'color': '087C9D', 'topics': ['t028']},
    ],
    'topics': [
      {
        'id': 't028',
        'unit': 'u',
        'title': 'A Kitchen',
        'emoji': '📚',
        'pages': [
          {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
        ],
        'words': [
          for (final (i, card) in cards.indexed)
            {'id': card.$1, 'text': card.$1, 'page': 0, 'kind': 'word', 'label': '${i + 1}'},
        ],
      },
    ],
  };
  final repo = Repository.fromJson(source);
  final bytes = <String, Uint8List>{};
  final rows = <Map<String, dynamic>>[];
  final meanings = <Map<String, dynamic>>[];
  for (final (name, asset, bn, es) in cards) {
    final data = Uint8List.sublistView(await rootBundle.load('$folder$asset.png'));
    final identity = hash(encode([name, name, 'word', 't028', 0]));
    bytes['$folder$name.png'] = data;
    rows.add({
      'wordId': name,
      'identitySha256': identity,
      'file': '$name.png',
      'sha256': hash(data),
      'bytes': data.length,
    });
    meanings.add({'id': name, 'identity': identity, 'status': 'pending', 'bn': bn, 'es': es});
  }
  final bundle = PreviewBundle(rows);
  final sourceBytes = encode(source);
  final glossary = encode({
    'schemaVersion': 1,
    'sourceSha256': hash(sourceBytes),
    'status': 'pending-language-and-rights-review',
    'gradedEligibility': false,
    'releaseEligible': false,
    'entries': meanings,
  });
  bundle.files.addAll({
    ...bytes,
    'assets/data/pupilex.json': sourceBytes,
    PrivateGlossary.path: glossary,
    PrivateScenes.index: encode({
      'version': 1,
      'mode': 'development-preview',
      'gradedEligibility': false,
      'sourceSha256': hash(sourceBytes),
      'wordManifestSha256': hash(bundle.files['${folder}manifest.json']!),
      'glossarySha256': hash(glossary),
    }),
  });
  final images = (await GeneratedWordImages.load(repo, bundle: bundle))!;
  expect(images.glossary!.count, cards.length);
  return (repo: repo, images: images);
}

/// Only runs in the existing review-candidate job. Approved baselines stay separate.
void openingReview() {
  group('First run and offline Home', () {
    late ({Repository repo, GeneratedWordImages images}) data;
    setUpAll(() async {
      final bengali = FontLoader('Noto Sans Bengali')
        ..addFont(rootBundle.load('assets/fonts/NotoSansBengali-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/NotoSansBengali-Bold.ttf'));
      await bengali.load();
      data = await _samples();
    });

    for (final (language, theme, size) in [
      ('en', ThemeMode.light, const Size(390, 844)),
      ('bn', ThemeMode.dark, const Size(390, 844)),
      ('es', ThemeMode.light, const Size(360, 640)),
    ]) {
      testWidgets('illustrated opening and Home in $language', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        t.view.padding = const FakeViewPadding(top: 24, bottom: 18);
        t.view.viewPadding = const FakeViewPadding(top: 24, bottom: 18);
        addTearDown(t.view.reset);
        final store = await freshStudyProgress();
        store.updateSettings(theme: theme, haptics: false, autoSpeak: false);
        final voice = WorldVoice(store);
        const screen = ValueKey('opening-review');
        await t.pumpWidget(
          RepaintBoundary(
            key: screen,
            child: Pupilex(
              progress: store,
              repo: data.repo,
              speaker: voice,
              generatedImages: data.images,
              initialUiLocale: language,
            ),
          ),
        );
        Future<void> capture(String page) async {
          // Allow asynchronous codecs and the finite route animation to finish.
          for (var i = 0; i < 6; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 90)));
            await t.pump(const Duration(milliseconds: 120));
          }
          expect(t.takeException(), isNull);
          await expectLater(
            find.byKey(screen),
            matchesGoldenFile('goldens/opening_${language}_$page.png'),
          );
        }

        Future<void> next() async {
          await t.tap(find.byIcon(Icons.arrow_forward_rounded).last);
          await t.pump();
          await t.pump(const Duration(milliseconds: 450));
        }

        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(milliseconds: 400));
        await capture('welcome');
        expect(find.byType(GeneratedWordImage), findsNWidgets(3));
        final sample = find.byKey(const ValueKey('welcome-word-cat'));
        await t.ensureVisible(sample);
        await t.tap(sample);
        await t.pump();
        expect(voice.spoken, ['cat']);
        await next();
        await capture('profile');
        await t.enterText(find.byType(TextField), 'Nadia');
        await next();
        await capture('goal');
        await next();
        await capture('home');
        final lesson = find.byKey(const ValueKey('home:resume'));
        final dictionary = find.byKey(const ValueKey('study-library'));
        expect(find.byKey(const ValueKey('kitchen-lesson-cover')), findsOneWidget);
        expect(lesson.hitTestable(), findsOneWidget);
        expect(dictionary.hitTestable(), findsOneWidget);
        expect(t.getBottomLeft(lesson).dy, lessThan(t.getTopLeft(dictionary).dy));
        expect(store.xp, 0);
        await t.pumpWidget(const SizedBox());
        await store.flush();
        store.dispose();
      });
    }
  });
}
