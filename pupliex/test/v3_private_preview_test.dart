import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/v3/preview/private_scenes.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';
import 'package:pupliex/widgets/picture_crop.dart';

import 'support/world_voice.dart';
import 'v3_generated_word_images_test.dart' show PreviewBundle, folder, picture;

Uint8List encode(Object value) =>
    Uint8List.fromList(utf8.encode(jsonEncode(value)));
String digest(List<int> bytes) => sha256.convert(bytes).toString();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Repository repo;
  late PreviewBundle bundle;
  late Map<String, dynamic> index;
  late Map<String, dynamic> page;
  const wordId = 't052_140';
  final path = '${PrivateScenes.directory}private-${digest(picture)}.png';

  setUp(() {
    final source = {
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': 'U',
          'color': '335566',
          'topics': ['t'],
        },
      ],
      'topics': [
        {
          'id': 't',
          'unit': 'u',
          'title': 'Topic',
          'emoji': 'T',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            {
              'id': wordId,
              'text': 'dow tie',
              'page': 0,
              'kind': 'word',
              'label': '1',
            },
          ],
        },
      ],
    };
    repo = Repository.fromJson(source);
    bundle = PreviewBundle([
      {
        'wordId': wordId,
        'file': '$wordId.png',
        'identitySha256': digest(encode([wordId, 'dow tie', 'word', 't', 0])),
        'sha256': digest(picture),
        'bytes': picture.length,
      },
    ]);
    bundle.files['assets/data/pupilex.json'] = encode(source);
    bundle.files[path] = picture;
    page = {
      'topic': 't',
      'page': 0,
      'kind': 'context-scene',
      'alt': 'A formal accessory',
      'format': 'png',
      'bytes': picture.length,
      'width': 2,
      'height': 2,
      'sha256': digest(picture),
      'regions': [
        {
          'wordId': wordId,
          'accessibleLabel': 'dow tie',
          'polygon': [
            [.35, .35],
            [.65, .35],
            [.65, .65],
            [.35, .65],
          ],
        },
      ],
    };
    index = {
      'version': 1,
      'mode': 'development-preview',
      'gradedEligibility': false,
      'sourceSha256': digest(encode(source)),
      'wordManifestSha256': digest(bundle.files['${folder}manifest.json']!),
      'pages': [page],
    };
    bundle.files[PrivateScenes.index] = encode(index);
  });

  test('Exact original identity survives editorial correction without accepting other text', () async {
    final catalog = (await GeneratedWordImages.load(repo, bundle: bundle))!;
    expect(repo.word(wordId)!.text, 'bow tie');
    expect(await catalog.read(wordId), picture);
    final draft = (await catalog.scenes)!.page('t', 0)!;
    expect(draft.geometry.hit(const Offset(.5, .5))?.label, 'bow tie');
    expect(draft.geometry.hit(const Offset(.1, .5)), isNull);
    expect(await draft.read(), picture);
    bundle.files[path] = Uint8List(picture.length);
    await expectLater(draft.read(), throwsA(anything));
    final source = jsonDecode(
      utf8.decode(bundle.files['assets/data/pupilex.json']!),
    );
    source['topics'][0]['words'][0]['text'] = 'another meaning';
    expect(
      await GeneratedWordImages.load(
        Repository.fromJson(source),
        bundle: bundle,
      ),
      isNull,
    );
  });

  test('Changing preview revisions, source, scope or geometry cannot promote a draft', () async {
    for (final invalid in [
      {...index, 'gradedEligibility': true},
      {...index, 'sourceSha256': 'changed'},
      {...index, 'wordManifestSha256': 'changed'},
      {...index, 'pages': []},
      {
        ...index,
        'pages': [page, page],
      },
      for (final change in [
        {'kind': 'reference-gallery'},
        {'regions': []},
        {'page': 1},
        {'topic': 'other'},
        {
          'regions': [
            {...page['regions'][0] as Map, 'wordId': 'other'},
          ],
        },
        {
          'regions': [
            {
              ...page['regions'][0] as Map,
              'polygon': [
                [0, 0],
                [1, 0],
                [2, 1],
              ],
            },
          ],
        },
      ])
        {
          ...index,
          'pages': [
            {...page, ...change},
          ],
        },
    ]) {
      bundle.files[PrivateScenes.index] = encode(invalid);
      final catalog = (await GeneratedWordImages.load(repo, bundle: bundle))!;
      expect(await catalog.scenes, isNull);
      expect(await catalog.read(wordId), picture);
    }
  });

  testWidgets(
    'A preview tap focuses the object and opens its card without scoring',
    (t) async {
      final catalog = (await GeneratedWordImages.load(repo, bundle: bundle))!;
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      store.updateSettings(haptics: false, autoSpeak: false);
      await t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Repository>.value(value: repo),
            Provider<GeneratedWordImages?>.value(value: catalog),
            Provider<PictureApprovals>.value(
              value: const PictureApprovals.empty(),
            ),
            Provider<Speaker>.value(value: WorldVoice(store)),
            ChangeNotifierProvider<ProgressStore>.value(value: store),
          ],
          child: MaterialApp(home: TopicScreen(topic: repo.topics.first)),
        ),
      );
      final image = find.byKey(const ValueKey('draft-image:t:0'));
      for (var i = 0; i < 30 && image.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(image, findsOneWidget);
      await t.ensureVisible(image);
      await t.pumpAndSettle();
      await t.tap(image);
      await t.pumpAndSettle();
      final open = find.byKey(const ValueKey('open-draft-word'));
      expect(open, findsOneWidget);
      expect(store.progressOf(wordId), isNull);
      await t.ensureVisible(open);
      await t.pumpAndSettle();
      await t.tap(open);
      await t.pump();
      expect(find.byType(PictureCrop), findsOneWidget);
      expect(store.xp, 0);
      expect(store.progressOf(wordId)?.seen, 1);
      await t.pumpWidget(const SizedBox());
      await store.flush();
      store.dispose();
    },
  );
}
