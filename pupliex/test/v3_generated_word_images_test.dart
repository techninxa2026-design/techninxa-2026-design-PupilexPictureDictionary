import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';
import 'package:pupliex/widgets/picture_crop.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'phase3_engine_test.dart' show makeRepo;
import 'support/world_voice.dart';

const folder = 'assets/generated_words/bundled/';
final picture = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAFklEQVR4nGNcnKPGwMDAxMDAwMDAAAAPIwE5meF4egAAAABJRU5ErkJggg==',
);

Map<String, dynamic> row(Word word) => {
  'wordId': word.id,
  'file': '${word.id}.png',
  'identitySha256': sha256.convert(utf8.encode(jsonEncode([
    word.id, word.text, word.kind, word.topicId, word.page,
  ]))).toString(),
  'sha256': sha256.convert(picture).toString(),
  'bytes': picture.length,
};

class PreviewBundle extends CachingAssetBundle {
  PreviewBundle(List<Map<String, dynamic>> rows, {bool corrupt = false}) {
    files['${folder}manifest.json'] = Uint8List.fromList(utf8.encode(jsonEncode({
      'schemaVersion': 1,
      'status': 'development-preview',
      'entries': rows,
    })));
    for (final item in rows) {
      files['$folder${item['file']}'] = Uint8List.fromList(
        corrupt ? [...picture, 0] : picture,
      );
    }
  }

  final files = <String, Uint8List>{};

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage({
        for (final file in files.keys) file: [
          {'asset': file},
        ],
      })!;
    }
    final data = files[key];
    if (data == null) throw StateError('Missing fixture asset: $key');
    return ByteData.sublistView(data);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Generated previews require matching identity and verified bytes', () async {
    final repo = makeRepo();
    final apple = row(repo.word('w0')!);
    final banana = row(repo.word('w1')!);
    final catalog = (await GeneratedWordImages.load(repo,
      bundle: PreviewBundle([apple, banana])))!;
    expect(catalog.count, 2);
    expect(catalog.contains('w0'), isTrue);
    expect(catalog.contains('w2'), isFalse);
    expect(await catalog.read('w0'), picture);
    final wrong = {...banana, 'identitySha256': List.filled(64, '0').join()};
    expect(await GeneratedWordImages.load(repo,
      bundle: PreviewBundle([apple, wrong])), isNull);
    expect(await GeneratedWordImages.load(repo,
      bundle: PreviewBundle([apple, apple])), isNull);
    final altered = (await GeneratedWordImages.load(repo,
      bundle: PreviewBundle([apple], corrupt: true)))!;
    await expectLater(altered.read('w0'), throwsFormatException);
  });

  testWidgets('Topic picture gallery opens the matching vocabulary card without grading', (t) async {
    final repo = makeRepo();
    final catalog = (await GeneratedWordImages.load(repo,
      bundle: PreviewBundle([row(repo.word('w0')!), row(repo.word('w1')!)])))!;
    SharedPreferences.setMockInitialValues({});
    final store = await ProgressStore.load();
    store.updateSettings(haptics: false, autoSpeak: false);
    final voice = WorldVoice(store);
    await t.pumpWidget(MultiProvider(
      providers: [
        Provider<Repository>.value(value: repo),
        ChangeNotifierProvider<ProgressStore>.value(value: store),
        Provider<Speaker>.value(value: voice),
        Provider<PictureApprovals>.value(value: const PictureApprovals.empty()),
        Provider<GeneratedWordImages?>.value(value: catalog),
      ],
      child: MaterialApp(
        theme: pupilexTheme(Brightness.dark),
        home: TopicScreen(topic: repo.topics.first),
      ),
    ));
    await t.pump();
    expect(find.byKey(const ValueKey('topic:generated-pictures:0')), findsOneWidget);
    expect(find.byKey(const ValueKey('generated-picture:w0')), findsOneWidget);
    expect(find.byKey(const ValueKey('generated-picture:w1')), findsNothing);
    await t.tap(find.byKey(const ValueKey('generated-picture:w0')));
    await t.pump();
    expect(find.byType(PictureCrop), findsOneWidget);
    expect(store.progressOf('w0')?.seen, 1);
    expect(store.xp, 0);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
  });
}
