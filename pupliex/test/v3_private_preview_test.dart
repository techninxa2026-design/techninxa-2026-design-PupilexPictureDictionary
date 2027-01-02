import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/preview/private_glossary.dart';
import 'package:pupliex/v3/preview/study_path.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/screens/guided_lesson_screen.dart';
import 'package:pupliex/v3/preview/study_course_picker.dart';
import 'package:pupliex/v3/preview/study_round_screen.dart';
import 'package:pupliex/screens/progress_screen.dart';
import 'package:pupliex/v3/preview/picture_study.dart';
import 'package:pupliex/v3/preview/study_production.dart';
import 'package:pupliex/v3/preview/study_review_schedule.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/screens/speak_screen.dart' show SpeechRecognition;
import 'v3_phase_d_recognition_test.dart' show FakeRecognition;
import 'package:pupliex/v3/preview/private_scenes.dart';
import 'package:pupliex/v3/preview/preview_explorer.dart';
import 'package:pupliex/v3/transition/generated_word_images.dart';
import 'package:pupliex/widgets/picture_crop.dart';

import 'support/world_voice.dart';
import 'support/study_progress.dart';
import 'v3_generated_word_images_test.dart' show PreviewBundle, folder, picture;

Uint8List encode(Object value) =>
    Uint8List.fromList(utf8.encode(jsonEncode(value)));
String digest(List<int> bytes) => sha256.convert(bytes).toString();

class _StudyVoice extends WorldVoice {
  _StudyVoice(super.store);
  @override
  Future<bool> sayTranslation(
    String text,
    String language, {
    bool slow = false,
  }) async {
    spoken.add('$language:$text:$slow');
    return true;
  }
}

class _NoStudyVoice extends _StudyVoice {
  _NoStudyVoice(super.store) { available=false; }
  @override Future<void> init() async {available=false;}
  @override
  Future<bool> hasStudyVoice(String language) async => false;
}

class _ListeningVoice extends _StudyVoice {
  _ListeningVoice(super.store);
  bool translationAvailable = true;
  Completer<bool>? nextTranslation;
  @override
  Future<bool> sayTranslation(
    String text,
    String language, {
    bool slow = false,
  }) async {
    await super.sayTranslation(text, language, slow: slow);
    final pending = nextTranslation;
    nextTranslation = null;
    return pending == null ? translationAvailable : await pending.future;
  }
}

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

  const groups = [
    {
      'label': 'Wear it',
      'wordIds': [wordId],
    },
    {
      'label': 'Store it',
      'wordIds': ['box'],
    },
  ];

  void mapFixture() {
    final source = jsonDecode(
      utf8.decode(bundle.files['assets/data/pupilex.json']!),
    );
    source['topics'][0]['words'].add({
      'id': 'box',
      'text': 'box',
      'page': 0,
      'kind': 'word',
      'label': '2',
    });
    repo = Repository.fromJson(source);
    final entries = jsonDecode(
      utf8.decode(bundle.files['${folder}manifest.json']!),
    )['entries'];
    bundle = PreviewBundle([
      Map<String, dynamic>.from(entries[0]),
      {
        'wordId': 'box',
        'file': 'box.png',
        'identitySha256': digest(encode(['box', 'box', 'word', 't', 0])),
        'sha256': digest(picture),
        'bytes': picture.length,
      },
    ]);
    bundle.files['assets/data/pupilex.json'] = encode(source);
    bundle.files[path] = picture;
    page.addAll({
      'kind': 'topic-map',
      'width': 2,
      'height': 2,
      'groups': groups,
      'regions': [
        for (final (i, id) in [wordId, 'box'].indexed)
          {
            'wordId': id,
            'accessibleLabel': 'Picture $i',
            'polygon': [
              [.1 + i * .5, .35],
              [.4 + i * .5, .35],
              [.4 + i * .5, .65],
              [.1 + i * .5, .65],
            ],
          },
      ],
    });
    index['sourceSha256'] = digest(encode(source));
    index['wordManifestSha256'] = digest(
      bundle.files['${folder}manifest.json']!,
    );
    bundle.files[PrivateScenes.index] = encode(index);
  }

  test('A malformed topic map cannot change picture numbering', () async {
    mapFixture();
    for (final invalid in [
      [],
      groups.reversed.toList(),
      [groups.first, groups.first],
      [
        groups.first,
        {...groups.last, 'label': 'WEAR IT'},
      ],
      [
        groups.first,
        {
          ...groups.last,
          'wordIds': ['other'],
        },
      ],
      [
        groups.first,
        {...groups.last, 'wordIds': []},
      ],
    ]) {
      page['groups'] = invalid;
      bundle.files[PrivateScenes.index] = encode(index);
      final images = (await GeneratedWordImages.load(repo, bundle: bundle))!;
      expect(await images.scenes, isNull);
      expect(await images.read(wordId), picture);
    }
  });

  testWidgets(
    'Choose one group, zoom to its picture, open the word and reset',
    (t) async {
      mapFixture();
      final images = (await GeneratedWordImages.load(repo, bundle: bundle))!;
      final scene = (await images.scenes)!.page('t', 0)!;
      expect(scene.groups.map((g) => g.label), ['Wear it', 'Store it']);
      String? opened;
      await t.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 640),
                textScaler: TextScaler.linear(2),
              ),
              child: SingleChildScrollView(
                child: PreviewExplorer(
                  images: images,
                  topic: repo.topics.single,
                  page: 0,
                  onOpenWord: (w) => opened = w.id,
                ),
              ),
            ),
          ),
        ),
      );
      Finder keyed(String value) => find.byKey(ValueKey(value));
      final menu = keyed('map-menu');
      for (var i = 0; i < 60 && menu.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(menu, findsOneWidget);
      Future<void> tap(Finder finder) async {
        await t.ensureVisible(finder);
        await t.pumpAndSettle();
        await t.tap(finder);
        await t.pumpAndSettle();
      }

      double scale() => t
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!
          .value
          .entry(0, 0);
      await tap(menu);
      await tap(keyed('map-group:1'));
      expect(scale(), greaterThan(1));
      expect(keyed('draft-list:$wordId'), findsNothing);
      expect(keyed('draft-list:box'), findsOneWidget);
      expect(opened, isNull);
      await tap(keyed('draft-list:box'));
      await tap(keyed('open-draft-word'));
      expect(opened, 'box');
      await tap(find.byTooltip('Reset scene zoom'));
      expect(scale(), 1.0);
      expect(keyed('draft-list:$wordId'), findsOneWidget);
      expect(keyed('open-draft-word'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  void glossaryFixture({bool ambiguousSpanish = false}) {
    mapFixture();
    final entries =
        jsonDecode(
              utf8.decode(bundle.files['${folder}manifest.json']!),
            )['entries']
            as List;
    final glossary = encode({
      'schemaVersion': 1,
      'sourceSha256': index['sourceSha256'],
      'status': 'pending-language-and-rights-review',
      'gradedEligibility': false,
      'releaseEligible': false,
      'entries': [
        for (final entry in entries)
          {
            'id': entry['wordId'],
            'identity': entry['identitySha256'],
            'status': 'pending',
            'bn': entry['wordId'] == 'box' ? 'বাক্স' : 'বো টাই',
            'es': entry['wordId'] == 'box' || ambiguousSpanish ? 'caja' : 'pajarita',
          },
      ],
    });
    bundle.files[PrivateGlossary.path] = glossary;
    index['glossarySha256'] = digest(glossary);
    bundle.files[PrivateScenes.index] = encode(index);
  }

  for (final reduced in [false, true]) {
    testWidgets(
      'Private preview focuses and reveals a word in place (reduced motion: $reduced)',
      (t) async {
        glossaryFixture();
        final images = (await t.runAsync(
          () => GeneratedWordImages.load(repo, bundle: bundle),
        ))!;
        final store = await freshStudyProgress();
        store.updateSettings(haptics: false, autoSpeak: false);
        addTearDown(store.dispose);
        final voice = _StudyVoice(store);
        await t.binding.setSurfaceSize(
          reduced ? const Size(360, 640) : const Size(412, 915),
        );
        addTearDown(() => t.binding.setSurfaceSize(null));
        var opened = false;
        await t.pumpWidget(
          Provider<Speaker>.value(
            value: voice,
            child: MaterialApp(
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: reduced),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: PreviewExplorer(
                    images: images,
                    topic: repo.topics.single,
                    page: 0,
                    onOpenWord: (_) => opened = true,
                  ),
                ),
              ),
            ),
          ),
        );
        final image = find.byKey(const ValueKey('draft-image:t:0'));
        for (var i = 0; i < 60 && image.evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 50));
        }
        expect(image, findsOneWidget);
        await t.ensureVisible(image);
        await t.pumpAndSettle();
        final viewer = t.widget<InteractiveViewer>(
          find.byType(InteractiveViewer),
        );
        final controller = viewer.transformationController!;
        double scale() => controller.value.getMaxScaleOnAxis();
        expect(scale(), closeTo(1, .001));
        final rect = t.getRect(image);
        await t.tapAt(Offset(rect.left + .25 * rect.width, rect.center.dy));
        await t.pump();
        if (reduced) {
          expect(scale(), closeTo(.68 / .3, .002));
        } else {
          expect(scale(), closeTo(1, .002));
          await t.pump(const Duration(milliseconds: 120));
          expect(scale(), greaterThan(1));
          expect(scale(), lessThan(.68 / .3));
        }
        await t.pumpAndSettle();
        expect(scale(), closeTo(.68 / .3, .002));
        final card = find.byKey(const ValueKey('draft-reveal:$wordId'));
        expect(card, findsOneWidget);
        expect(
          find.descendant(of: card, matching: find.text('Bow tie')),
          findsWidgets,
        );
        expect(
          find.descendant(of: card, matching: find.text('বো টাই')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: card, matching: find.text('pajarita')),
          findsOneWidget,
        );
        final listen = find.byKey(
          const ValueKey('translation-listen:es:false'),
        );
        await t.ensureVisible(listen);
        await t.pumpAndSettle();
        await t.tap(listen);
        await t.pumpAndSettle();
        expect(voice.spoken, contains('es:pajarita:false'));
        expect(opened, isFalse);
        expect(store.progressOf(wordId), isNull);
        expect(store.xp, 0);
        final reset = find.byTooltip('Reset scene zoom');
        await t.ensureVisible(reset);
        await t.pumpAndSettle();
        await t.tap(reset);
        await t.pumpAndSettle();
        expect(scale(), closeTo(1, .002));
        expect(card, findsNothing);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await store.flush();
      },
    );
  }

  testWidgets(
    'A mapped vocabulary row centers its picture instead of leaving the page',
    (t) async {
      glossaryFixture();
      final images = (await t.runAsync(
        () => GeneratedWordImages.load(repo, bundle: bundle),
      ))!;
      final store = await freshStudyProgress();
      store.updateSettings(haptics: false, autoSpeak: false);
      addTearDown(store.dispose);
      await t.binding.setSurfaceSize(const Size(412, 915));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Repository>.value(value: repo),
            Provider<GeneratedWordImages?>.value(value: images),
            Provider<PictureApprovals>.value(
              value: const PictureApprovals.empty(),
            ),
            Provider<Speaker>.value(value: _StudyVoice(store)),
            ChangeNotifierProvider<ProgressStore>.value(value: store),
          ],
          child: MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: TopicScreen(topic: repo.topics.single),
          ),
        ),
      );
      final firstImage = find.byKey(const ValueKey('draft-image:t:0'));
      for (var i = 0; i < 60 && firstImage.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(firstImage, findsOneWidget);
      await t.pumpAndSettle();
      final words = find.text('Words');
      await t.ensureVisible(words);
      await t.tap(words);
      await t.pumpAndSettle();
      final row = find.byWidgetPredicate(
        (w) => w is VocabularyRow && w.word.id == 'box',
      );
      await t.ensureVisible(row);
      await t.tap(row);
      final card = find.byKey(const ValueKey('draft-reveal:box'));
      for (var i = 0; i < 60 && card.evaluate().isEmpty; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.pumpAndSettle();
      expect(card, findsOneWidget);
      expect(find.byKey(const ValueKey('draft-image:t:0')), findsOneWidget);
      final viewer = t.widget<InteractiveViewer>(
        find.byType(InteractiveViewer),
      );
      expect(
        viewer.transformationController!.value.getMaxScaleOnAxis(),
        greaterThan(1),
      );
      expect(
        find.descendant(of: card, matching: find.text('caja')),
        findsOneWidget,
      );
      expect(store.progressOf('box'), isNull);
      expect(store.xp, 0);
      await t.pumpWidget(const SizedBox());
      await store.flush();
    },
  );

  testWidgets(
    'Search and save filters keep each language bookmark separate from XP',
    (t) async {
      glossaryFixture();
      final images = (await t.runAsync(
        () => GeneratedWordImages.load(repo, bundle: bundle),
      ))!;
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      store.toggleStar(repo.word('box')!);
      await store.flush();
      await t.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Repository>.value(value: repo),
            Provider<Speaker>.value(value: _StudyVoice(store)),
            Provider<GeneratedWordImages?>.value(value: images),
            ChangeNotifierProvider<ProgressStore>.value(value: store),
          ],
          child: const MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(body: StudyPathButton()),
          ),
        ),
      );
      Finder k(String key) => find.byKey(ValueKey(key));
      Future<void> tap(String key) async {
        await t.ensureVisible(k(key));
        await t.pumpAndSettle();
        await t.tap(k(key));
        await t.pumpAndSettle();
      }

      await t.pumpAndSettle();
      await tap('study-library');
      for (final search in ['caja', 'বাক্স', 'Box']) {
        await t.enterText(k('study-filter'), search);
        await t.pumpAndSettle();
        expect(k('study-deck:box'), findsOneWidget);
      }
      await t.enterText(k('study-filter'), '');
      await t.pumpAndSettle();
      await tap('study-saved-only');
      await tap('study-deck:box');
      await tap('study-reveal');
      expect(find.text('বাক্স'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(store.readingPosition('englishBengali'), isNull);
      await tap('study-saved-only');
      await tap('path:englishSpanish');
      await tap('study-deck:$wordId');
      expect(store.readingPosition('englishSpanish'), wordId);
      await tap('study-reveal');
      await tap('study-next');
      expect(store.readingPosition('englishSpanish'), 'box');
      expect(find.text('Box'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
      expect(k('home:reading-resume'), findsOneWidget);
      await tap('home:reading-resume');
      expect(find.text('Box'), findsOneWidget);
      expect(k('study-reveal'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(t.widget<ChoiceChip>(k('path:englishSpanish')).selected, isTrue);
      expect(k('study-resume'), findsOneWidget);
      await tap('path:bengaliEnglish');
      expect(k('study-resume'), findsNothing);
      await tap('path:englishSpanish');
      await tap('study-resume');
      expect(find.text('Box'), findsOneWidget);
      await tap('study-reveal');
      expect(find.text('caja'), findsOneWidget);
      final restored = await ProgressStore.load();
      addTearDown(restored.dispose);
      expect(restored.readingPosition('englishSpanish'), 'box');
      expect(restored.readingDirection, 'englishSpanish');
      await tap('study-next');
      await tap('study-close');
      expect(store.readingPosition('englishSpanish'), isNull);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(k('home:reading-resume'), findsNothing);
      expect(k('study-library'), findsOneWidget);
      expect(store.sessions, 0);
      expect(store.xp, 0);
      expect(store.progressOf(wordId), isNull);
      expect(store.isStarred('box'), isTrue);
      await store.bookmarkReading('picture', wordId);
      await store.resetAll();
      expect(store.readingPosition('picture'), isNull);
      expect(store.readingDirection, isNull);
      await t.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'All private visual activities open from practice without XP or learning history',
    (t) async {
      glossaryFixture();
      final images = (await t.runAsync(
        () => GeneratedWordImages.load(repo, bundle: bundle),
      ))!;
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      await store.bookmarkReading('englishSpanish', 'box');
      final voice = _StudyVoice(store);
      await t.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Repository>.value(value: repo),
            Provider<Speaker>.value(value: voice),
            Provider<GeneratedWordImages?>.value(value: images),
            Provider<PictureApprovals>.value(
              value: const PictureApprovals.empty(),
            ),
            ChangeNotifierProvider<ProgressStore>.value(value: store),
          ],
          child: MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: ListView(
                  children: [
                    for (final kind in PracticeKind.values.where(
                      (k) => k.needsPictures,
                    ))
                      TextButton(
                        key: ValueKey(kind.name),
                        child: Text(kind.title),
                        onPressed: () => launchPractice(
                          context,
                          kind,
                          words: [repo.word('box')!],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      Finder k(String key) => find.byKey(ValueKey(key));
      Future<void> tap(String key) async {
        await t.ensureVisible(k(key));
        await t.pumpAndSettle();
        await t.tap(k(key));
        await t.pumpAndSettle();
      }

      await t.pumpAndSettle();
      for (final kind in [
        PracticeKind.picture,
        PracticeKind.find,
        PracticeKind.lightning,
        PracticeKind.memory,
        PracticeKind.scene,
      ]) {
        if (kind == PracticeKind.scene) {
          await t.tap(k(kind.name));
          for (
            var i = 0;
            i < 60 && k('practice-region:0').evaluate().isEmpty;
            i++
          ) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await t.pump(const Duration(milliseconds: 50));
          }
          await t.pumpAndSettle();
        } else {
          await tap(kind.name);
        }
        expect(find.text('Draft pictures and translations. Practice here does not change your scores.'), findsOneWidget);
        expect(t.widget<ChoiceChip>(k('practice-direction:englishSpanish')).selected, isTrue);
        if (kind == PracticeKind.picture) {
          expect(find.text('caja'), findsOneWidget);
          expect(find.text('pajarita'), findsOneWidget);
        }
        if (kind == PracticeKind.find || kind == PracticeKind.scene) {
          expect(find.text('caja'), findsOneWidget);
        }
        if (kind == PracticeKind.lightning) {
          expect(find.text('caja').evaluate().isNotEmpty ||
              find.text('pajarita').evaluate().isNotEmpty, isTrue);
        }
        if (kind == PracticeKind.memory) {
          await tap('practice-card:0');
          await tap('practice-card:1');
          expect(t.widget<Text>(k('pair-moves')).data, endsWith('1'));
          expect(find.text('caja'), findsOneWidget);
          await tap('practice-end-pairs');
        } else {
          if (kind == PracticeKind.find) {
            await tap('practice-listen');
            expect(voice.spoken, ['es:caja:false']);
          }
          if (kind == PracticeKind.lightning) {
            await tap('practice-clock');
            await t.pump(const Duration(seconds: 65));
            expect(find.text('Resume timer'), findsOneWidget);
            await tap('practice-clock');
          }
          await tap(
            kind == PracticeKind.scene
                ? 'practice-region:0'
                : 'practice-option:0',
          );
          expect(k('practice-comparison'), findsOneWidget);
          expect(find.text('caja'), findsWidgets);
          expect(find.text('${repo.word('box')!.display} · বাক্স'), findsOneWidget);
          await tap('practice-advance');
        }
        expect(find.text('Practice complete'), findsOneWidget);
        await t.pageBack();
        await t.pumpAndSettle();
      }
      expect(store.xp, 0);
      expect(store.sessions, 0);
      expect(store.progressOf('box'), isNull);
      expect(store.progressOf(wordId), isNull);
      expect(store.memoryWins, 0);
      expect(store.lightningWins, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );



  testWidgets('Private visual choices exclude ambiguous target labels and switch to a usable language', (t) async {
    glossaryFixture(ambiguousSpanish: true);
    final images=(await t.runAsync(()=>GeneratedWordImages.load(repo,bundle:bundle)))!;
    final store=await freshStudyProgress(); addTearDown(store.dispose);
    await store.bookmarkReading('englishSpanish','box');
    final voice=_StudyVoice(store);
    await t.binding.setSurfaceSize(const Size(360,640));
    addTearDown(()=>t.binding.setSurfaceSize(null));
    await t.pumpWidget(MultiProvider(providers:[
      Provider<Repository>.value(value:repo),
      Provider<Speaker>.value(value:voice),
      Provider<GeneratedWordImages?>.value(value:images),
      Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
      ChangeNotifierProvider<ProgressStore>.value(value:store),
    ],child:MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:AppLocalizations.localizationsDelegates,
      builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(textScaler:const TextScaler.linear(2)),child:child!),
      home:Builder(builder:(context)=>Scaffold(body:TextButton(
        key:const ValueKey('open-visual'),
        onPressed:()=>launchPractice(context,PracticeKind.picture,words:[repo.word('box')!]),
        child:const Text('Open visual practice'),
      ))),
    )));
    Finder k(String x)=>find.byKey(ValueKey(x));
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f); await t.pumpAndSettle(); await t.tap(f); await t.pumpAndSettle();
    }
    await tap(k('open-visual'));
    expect(t.widget<ChoiceChip>(k('practice-direction:englishSpanish')).selected,isTrue);
    expect(find.text('No questions available'),findsOneWidget);
    expect(k('practice-option:0'),findsNothing);
    await tap(k('practice-direction:englishBengali'));
    expect(find.text('বাক্স'),findsOneWidget); expect(find.text('বো টাই'),findsOneWidget);
    await tap(find.text('বাক্স'));
    expect(k('practice-comparison'),findsOneWidget);
    await tap(k('practice-listen'));
    expect(voice.spoken.last,'bn:বাক্স:false');
    await tap(k('practice-advance'));
    expect(find.text('Practice complete'),findsOneWidget);
    expect(store.xp,0); expect(store.sessions,0); expect(store.progressOf('box'),isNull);
    expect(store.readingDirection,'englishSpanish');
    expect(t.takeException(),isNull);
    await t.pumpWidget(const SizedBox());
  });

  for (final ambiguous in [false, true]) {
    testWidgets(
      'Full-dictionary listen uses selected target voice and stays unscored (ambiguous: $ambiguous)',
      (t) async {
        glossaryFixture(ambiguousSpanish: ambiguous);
        final images = (await t.runAsync(
          () => GeneratedWordImages.load(repo, bundle: bundle),
        ))!;
        final store = await freshStudyProgress();
        addTearDown(store.dispose);
        await store.bookmarkReading('englishSpanish', 'box');
        final voice = _ListeningVoice(store);
        await t.binding.setSurfaceSize(const Size(360, 640));
        addTearDown(() => t.binding.setSurfaceSize(null));
        await t.pumpWidget(
          MultiProvider(
            providers: [
              Provider<Repository>.value(value: repo),
              Provider<Speaker>.value(value: voice),
              Provider<GeneratedWordImages?>.value(value: images),
              Provider<PictureApprovals>.value(value: const PictureApprovals.empty()),
              ChangeNotifierProvider<ProgressStore>.value(value: store),
            ],
            child: MaterialApp(
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(ambiguous ? 2 : 1),
                ),
                child: child!,
              ),
              home: Builder(builder: (context) => Scaffold(body: TextButton(
                key: const ValueKey('open-listening'),
                onPressed: () => launchPractice(
                  context, PracticeKind.listen, words: [repo.word('box')!],
                ),
                child: const Text('Open listening'),
              ))),
            ),
          ),
        );
        Finder k(String key) => find.byKey(ValueKey(key));
        Future<void> tap(String key) async {
          expect(k(key), findsOneWidget);
          await t.ensureVisible(k(key));
          await t.pumpAndSettle();
          await t.tap(k(key));
          await t.pumpAndSettle();
        }
        bool enabled(String word) =>
            t.widget<OutlinedButton>(k('listen-option:$word')).onPressed != null;

        await t.pumpAndSettle();
        await tap('open-listening');
        expect(k('listen-direction:englishSpanish'), findsOneWidget);
        expect(t.widget<ChoiceChip>(k('listen-direction:englishSpanish')).selected, isTrue);
        expect(find.text('Draft pictures and translations. Practice here does not change your scores.'), findsOneWidget);
        if (ambiguous) {
          expect(find.text('No questions available'), findsOneWidget);
          expect(voice.spoken, isEmpty);
          expect(k('listen-option:box'), findsNothing);
          await tap('listen-direction:englishBengali');
        } else {
          expect(voice.spoken, ['es:caja:false']);
          expect(find.text('caja'), findsNothing);
          expect(enabled('box'), isTrue);
          expect(k('listen-option:$wordId'), findsOneWidget);
          await tap('listen-replay');
          expect(voice.spoken, ['es:caja:false', 'es:caja:false']);
          // A delayed Spanish success must never unlock the new Bengali cue.
          final pending = Completer<bool>();
          voice.nextTranslation = pending;
          await t.ensureVisible(k('listen-replay'));
          await t.tap(k('listen-replay'));
          await t.pump();
          expect(enabled('box'), isFalse);
          voice.translationAvailable = false;
          await t.ensureVisible(k('listen-direction:englishBengali'));
          await t.tap(k('listen-direction:englishBengali'));
          await t.pumpAndSettle();
          expect(enabled('box'), isFalse);
          pending.complete(true);
          await t.pumpAndSettle();
          expect(enabled('box'), isFalse);
          voice.translationAvailable = true;
          await tap('listen-replay');
        }
        expect(voice.spoken.last, 'bn:বাক্স:false');
        expect(enabled('box'), isTrue);
        await tap('listen-direction:bengaliEnglish');
        expect(voice.spoken.last, 'box');
        expect(find.descendant(of: k('listen-option:box'), matching: find.text('বাক্স')), findsOneWidget);
        await tap('listen-option:box');
        expect(k('listen-comparison'), findsOneWidget);
        await tap('listen-next');
        expect(find.text('Practice complete'), findsOneWidget);
        await t.pageBack();
        await t.pumpAndSettle();

        if (!ambiguous) {
          store.updateSettings(autoSpeak: false);
          voice.spoken.clear();
          voice.translationAvailable = false;
          await tap('open-listening');
          expect(voice.spoken, isEmpty);
          expect(enabled('box'), isFalse);
          await tap('listen-replay');
          expect(voice.spoken, ['es:caja:false']);
          expect(enabled('box'), isFalse);
          expect(find.text('Voice unavailable for this language.'), findsOneWidget);
          voice.translationAvailable = true;
          await tap('listen-replay');
          expect(enabled('box'), isTrue);
          await tap('listen-skip');
          expect(find.text('Practice complete'), findsOneWidget);
        }
        expect(store.xp, 0);
        expect(store.sessions, 0);
        expect(store.progressOf('box'), isNull);
        expect(store.progressOf(wordId), isNull);
        expect(store.readingPosition('englishSpanish'), 'box');
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await store.flush();
      },
    );
  }
  for (final kind in [PracticeKind.tiles, PracticeKind.typing]) {
    testWidgets('Private multilingual production is ungraded: ${kind.name}', (t) async {
      glossaryFixture();
      final images = (await t.runAsync(
        () => GeneratedWordImages.load(repo, bundle: bundle),
      ))!;
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      await store.bookmarkReading('englishSpanish', 'box');
      final voice = _StudyVoice(store);
      await t.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(MultiProvider(
        providers: [
          Provider<Repository>.value(value: repo),
          Provider<Speaker>.value(value: voice),
          Provider<GeneratedWordImages?>.value(value: images),
          Provider<PictureApprovals>.value(value: const PictureApprovals.empty()),
          ChangeNotifierProvider<ProgressStore>.value(value: store),
        ],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Builder(builder: (context) => Scaffold(body: TextButton(
            key: const ValueKey('open-production'),
            onPressed: () => launchPractice(context, kind, words: [repo.word('box')!]),
            child: const Text('Open production'),
          ))),
        ),
      ));
      Finder k(String key) => find.byKey(ValueKey(key));
      Future<void> tap(String key) async {
        expect(k(key), findsOneWidget);
        await t.ensureVisible(k(key));
        await t.pumpAndSettle();
        await t.tap(k(key));
        await t.pumpAndSettle();
      }
      await tap('open-production');
      expect(t.widget<ChoiceChip>(k('production-direction:englishSpanish')).selected, isTrue);
      expect(find.text('caja'), findsNothing);
      if (kind == PracticeKind.tiles) {
        await tap('production-tile:1');
        await tap('production-tile:3');
        expect(find.text('aa'), findsOneWidget);
        await tap('production-undo');
        expect(find.text('aa'), findsNothing);
        await tap('production-clear');
        await tap('production-tile:0');
        await tap('production-tile:1');
        await tap('production-tile:2');
        await tap('production-tile:3');
      } else {
        await t.ensureVisible(k('production-input'));
        expect(t.widget<TextField>(k('production-input')).hintLocales, [const Locale('es')]);
        await t.enterText(k('production-input'), 'caja');
        await t.pumpAndSettle();
        final controller = t.widget<TextField>(k('production-input')).controller!;
        controller.value = const TextEditingValue(text: 'caja', selection: TextSelection.collapsed(offset: 4), composing: TextRange(start: 0, end: 4));
        await t.pumpAndSettle();
        expect(t.widget<FilledButton>(k('production-reveal')).onPressed, isNull);
        controller.value = const TextEditingValue(text: 'caja', selection: TextSelection.collapsed(offset: 4));
        await t.pumpAndSettle();
      }
      await tap('production-reveal');
      expect(k('production-comparison'), findsOneWidget);
      expect(find.descendant(of: k('production-comparison'), matching: find.text('caja')), findsWidgets);
      await tap('production-direction:englishBengali');
      expect(k('production-comparison'), findsNothing);
      await tap('production-hint');
      expect(k('production-hint-text'), findsOneWidget);
      if (kind == PracticeKind.tiles) {
        // 'বাক্স' is two grapheme clusters, not five UTF-16 units.
        final tiles = find.byWidgetPredicate((w) => w is OutlinedButton && w.key.toString().contains('production-tile:'));
        expect(tiles, findsNWidgets(2));
        await tap('production-tile:0');
        await tap('production-tile:1');
      } else {
        await t.ensureVisible(k('production-input'));
        expect(t.widget<TextField>(k('production-input')).hintLocales, [const Locale('bn')]);
        await t.enterText(k('production-input'), 'বাক্স');
        await t.pumpAndSettle();
      }
      await tap('production-reveal');
      expect(find.descendant(of: k('production-comparison'), matching: find.text('বাক্স')), findsWidgets);
      await tap('production-direction:bengaliEnglish');
      expect(find.text('বাক্স'), findsOneWidget);
      await tap('production-reveal');
      expect(find.descendant(of: k('production-comparison'), matching: find.text('box')), findsWidgets);
      await tap('production-next');
      expect(find.text('Practice complete'), findsOneWidget);
      expect(store.xp, 0);
      expect(store.sessions, 0);
      expect(store.progressOf('box'), isNull);
      expect(store.readingPosition('englishSpanish'), 'box');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await store.flush();
    });
  }

  testWidgets('Private speaking chooses target language, shows final transcript and never scores', (t) async {
    glossaryFixture();
    final images=(await t.runAsync(()=>GeneratedWordImages.load(repo,bundle:bundle)))!;
    final store=await freshStudyProgress();
    addTearDown(store.dispose);
    await store.bookmarkReading('englishSpanish','box');
    final voice=_StudyVoice(store);
    final mic=FakeRecognition();
    await t.binding.setSurfaceSize(const Size(360,640));
    addTearDown(()=>t.binding.setSurfaceSize(null));
    await t.pumpWidget(MultiProvider(
      providers:[
        Provider<Repository>.value(value:repo),
        Provider<Speaker>.value(value:voice),
        Provider<SpeechRecognition?>.value(value:mic),
        Provider<GeneratedWordImages?>.value(value:images),
        Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
        ChangeNotifierProvider<ProgressStore>.value(value:store),
      ],
      child:MaterialApp(
        supportedLocales:AppLocalizations.supportedLocales,
        localizationsDelegates:AppLocalizations.localizationsDelegates,
        builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(textScaler:const TextScaler.linear(2)),child:child!),
        home:Builder(builder:(context)=>Scaffold(body:TextButton(
          key:const ValueKey('open-speaking'),
          onPressed:()=>launchPractice(context,PracticeKind.speak,words:[repo.word('box')!]),
          child:const Text('Open speaking'),
        ))),
      ),
    ));
    Finder k(String key)=>find.byKey(ValueKey(key));
    Future<void> tap(String key,{bool settle=true}) async {
      expect(k(key),findsOneWidget);
      await t.ensureVisible(k(key));
      await t.pump();
      await t.tap(k(key));
      if(settle) {await t.pumpAndSettle();} else {await t.pump();}
    }
    await tap('open-speaking');
    expect(t.widget<ChoiceChip>(k('speak-direction:englishSpanish')).selected,isTrue);
    expect(find.text('caja'),findsOneWidget);
    expect(voice.spoken,isEmpty);
    await tap('speak-listen');
    expect(voice.spoken.last,'es:caja:false');
    await tap('speak-start');
    expect(mic.selected,['es_ES']);
    expect(find.text('manzana'),findsOneWidget);
    expect(find.text('partial'),findsNothing);
    await tap('speak-direction:englishBengali');
    expect(find.text('manzana'),findsNothing);
    mic.available=['en_US','es_ES'];
    await tap('speak-start');
    expect(find.text('Recognition unavailable. Try again or type the answer.'),findsOneWidget);
    expect(mic.selected,['es_ES']);
    await t.ensureVisible(k('speak-input'));
    await t.enterText(k('speak-input'),'বাক্স');
    await t.pumpAndSettle();
    await tap('speak-compare');
    expect(find.descendant(of:k('speak-transcript'),matching:find.text('বাক্স')),findsOneWidget);
    // Late Spanish result must not enter the reverse-English exercise.
    await tap('speak-direction:englishSpanish');
    mic.available=['en_US','bn_BD','es_ES'];
    mic.finish=false;
    await tap('speak-start',settle:false);
    final old=mic.callback!;
    await tap('speak-direction:bengaliEnglish');
    old('stale result',true);
    await t.pumpAndSettle();
    expect(find.text('stale result'),findsNothing);
    mic.finish=true;
    await tap('speak-slow');
    expect(voice.spoken.last,'box');
    await tap('speak-start');
    expect(mic.selected.last,'en_US');
    await tap('speak-next');
    expect(find.text('Practice complete'),findsOneWidget);
    expect(store.xp,0);
    expect(store.sessions,0);
    expect(store.progressOf('box'),isNull);
    expect(store.readingPosition('englishSpanish'),'box');
    expect(t.takeException(),isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Private review persists separate direction and skill self-ratings without mastery',(t) async {
    glossaryFixture();
    final images=(await t.runAsync(()=>GeneratedWordImages.load(repo,bundle:bundle)))!;
    final store=await freshStudyProgress();
    addTearDown(store.dispose);
    await store.bookmarkReading('englishSpanish','box');
    final voice=_ListeningVoice(store);
    await t.binding.setSurfaceSize(const Size(360,640));
    addTearDown(()=>t.binding.setSurfaceSize(null));
    await t.pumpWidget(MultiProvider(
      providers:[
        Provider<Repository>.value(value:repo),
        Provider<Speaker>.value(value:voice),
        Provider<GeneratedWordImages?>.value(value:images),
        Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
        ChangeNotifierProvider<ProgressStore>.value(value:store),
      ],
      child:MaterialApp(
        supportedLocales:AppLocalizations.supportedLocales,
        localizationsDelegates:AppLocalizations.localizationsDelegates,
        builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(textScaler:const TextScaler.linear(2)),child:child!),
        home:Builder(builder:(context)=>Scaffold(body:TextButton(
          key:const ValueKey('open-review'),
          onPressed:()=>launchPractice(context,PracticeKind.review,words:[repo.word('box')!]),
          child:const Text('Open review'),
        ))),
      ),
    ));
    Finder k(String key)=>find.byKey(ValueKey(key));
    Future<void> tap(String key) async {
      expect(k(key),findsOneWidget);
      await t.ensureVisible(k(key));
      await t.pumpAndSettle();
      await t.tap(k(key));
      await t.pumpAndSettle();
    }
    await tap('open-review');
    expect(t.widget<ChoiceChip>(k('review-direction:englishSpanish')).selected,isTrue);
    expect(find.text('0 due · 1 new · 0 scheduled'),findsOneWidget);
    await tap('review-skill:production');
    await tap('review-new');
    expect(find.text('caja'),findsNothing);
    await t.ensureVisible(k('review-input'));
    await t.enterText(k('review-input'),'caja');
    await t.pumpAndSettle();
    await tap('review-reveal');
    expect(k('review-reference'),findsOneWidget);
    await tap('review-remembered');
    expect(find.text('0 due · 0 new · 1 scheduled'),findsOneWidget);
    await tap('review-direction:englishBengali');
    expect(find.text('0 due · 1 new · 0 scheduled'),findsOneWidget);
    await tap('review-skill:listening');
    voice.translationAvailable=false;
    await tap('review-new');
    expect(find.text('বাক্স'),findsNothing);
    await tap('review-listen');
    await tap('review-reveal');
    expect(t.widget<FilledButton>(k('review-remembered')).onPressed,isNull);
    expect(t.widget<OutlinedButton>(k('review-again')).onPressed,isNull);
    await tap('review-skip');
    expect(find.text('0 due · 1 new · 0 scheduled'),findsOneWidget);
    voice.translationAvailable=true;
    await tap('review-new');
    await tap('review-listen');
    expect(voice.spoken.last,'bn:বাক্স:false');
    await tap('review-reveal');
    await tap('review-again');
    expect(find.text('0 due · 0 new · 1 scheduled'),findsOneWidget);
    await tap('review-skill:production');
    expect(find.text('0 due · 1 new · 0 scheduled'),findsOneWidget);
    await tap('review-direction:englishSpanish');
    expect(find.text('0 due · 0 new · 1 scheduled'),findsOneWidget);
    expect(store.xp,0);expect(store.sessions,0);expect(store.progressOf('box'),isNull);
    await t.pageBack();await t.pumpAndSettle();
    await tap('open-review');
    await tap('review-skill:production');
    expect(find.text('0 due · 0 new · 1 scheduled'),findsOneWidget);
    expect(store.readingPosition('englishSpanish'),'box');
    expect(t.takeException(),isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Activity view follows the selected course, date and reset', (t) async {
    glossaryFixture();
    final images = (await t.runAsync(() => GeneratedWordImages.load(repo,bundle:bundle)))!;
    final store = await freshStudyProgress();
    addTearDown(store.dispose);
    await store.selectStudyCourse('englishSpanish');
    await store.studyHistory().save(word:'box',day:'2027-01-01');
    await store.studyHistory().save(word:'box',day:'2027-01-02');
    await t.binding.setSurfaceSize(const Size(320,640));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MultiProvider(providers:[
      Provider<Repository>.value(value:repo),
      Provider<Speaker>.value(value:_StudyVoice(store)),
      Provider<GeneratedWordImages?>.value(value:images),
      ChangeNotifierProvider<ProgressStore>.value(value:store),
    ],child:MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:AppLocalizations.localizationsDelegates,
      home:Scaffold(body:ProgressScreen(asOf:DateTime(2027,1,2))),
    )));
    await t.pumpAndSettle();
    String text(String key) => t.widget<Text>(find.byKey(ValueKey(key))).data!;
    expect(text('course-coverage'), '1 / 2 words practised');
    expect(text('course-activity-streak'), '2 day activity streak');
    expect(find.byKey(const ValueKey('course-day:2026-12-20')),findsOneWidget);
    expect(find.byKey(const ValueKey('course-day:2026-12-19')),findsNothing);
    await t.ensureVisible(find.text('Unit progress'));
    await t.pumpAndSettle();
    await t.tap(find.text('Unit progress'));
    await t.pumpAndSettle();
    expect(find.descendant(of:find.byKey(const ValueKey('course-unit:u')),
        matching:find.text('1 / 2 words practised')),findsOneWidget);
    await store.selectStudyCourse('bengaliEnglish');
    await t.pumpAndSettle();
    expect(text('course-coverage'), '0 / 2 words practised');
    expect(text('course-activity-streak'), '0 day activity streak');
    await store.selectStudyCourse('englishSpanish');
    await t.pumpAndSettle();
    expect(text('course-coverage'), '1 / 2 words practised');
    await store.studyHistory().clear();
    await t.pumpAndSettle();
    expect(text('course-coverage'), '0 / 2 words practised');
    expect(t.takeException(),isNull);
    expect(store.wordsMastered,0);
    expect(store.xp,0);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Private word rows and progress show course reminders without claiming mastery', (t) async {
    glossaryFixture();
    final images=(await t.runAsync(()=>GeneratedWordImages.load(repo,bundle:bundle)))!;
    final store=await freshStudyProgress(); addTearDown(store.dispose);
    await store.bookmarkReading('englishSpanish','box');
    final prefs=await SharedPreferences.getInstance();
    final prompts=StudyProductionCatalog.build(repo.allWords,images.glossary!,
      StudyDirection.englishSpanish,tiles:false);
    for(final skill in [StudyReviewSkill.recognition,StudyReviewSkill.production]) {
      final schedule=await StudyReviewSchedule.open(prefs,direction:StudyDirection.englishSpanish,
        skill:skill,prompts:prompts);
      expect(await schedule.rate(prompts.singleWhere((p)=>p.word.id=='box'),remembered:true),isTrue);
    }
    await t.binding.setSurfaceSize(const Size(412,915));
    addTearDown(()=>t.binding.setSurfaceSize(null));
    await t.pumpWidget(MultiProvider(providers:[
      Provider<Repository>.value(value:repo),
      Provider<Speaker>.value(value:_StudyVoice(store)),
      Provider<GeneratedWordImages?>.value(value:images),
      Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
      ChangeNotifierProvider<ProgressStore>.value(value:store),
    ], child:MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:AppLocalizations.localizationsDelegates,
      builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(disableAnimations:true),child:child!),
      home:Builder(builder:(context)=>Scaffold(body:Column(children:[
        TextButton(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>TopicScreen(topic:repo.topics.single))),child:const Text('Open topic')),
        TextButton(onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const Scaffold(body:ProgressScreen()))),child:const Text('Open progress')),
      ]))),
    )));
    Future<void> eventually(Finder finder) async {
      for(var i=0;i<100&&finder.evaluate().isEmpty;i++) {
        await t.runAsync(()=>Future<void>.delayed(const Duration(milliseconds:20)));
        await t.pump(const Duration(milliseconds:40));
      }
      expect(finder, findsWidgets);
    }
    Future<void> tap(Finder finder) async {
      await eventually(finder); await t.ensureVisible(finder); await t.tap(finder); await t.pump(); await t.pump(const Duration(milliseconds:350));
    }
    await tap(find.text('Open topic'));
    await tap(find.text('Words'));
    final row=find.byWidgetPredicate((w)=>w is VocabularyRow && w.word.id=='box');
    final reminders=find.descendant(of:row,matching:find.text('Self-check reminders: 2/4'));
    await eventually(reminders);
    await t.pageBack(); await t.pumpAndSettle();
    await tap(find.text('Open progress'));
    await tap(find.byKey(const ValueKey('draft-course-stats')));
    final counts=find.byKey(const ValueKey('draft-stats:production'));
    await eventually(counts);
    expect(find.descendant(of:counts,matching:find.text('0 due · 1 new · 1 scheduled')),findsOneWidget);
    await tap(find.byKey(const ValueKey('draft-stats-direction:englishBengali')));
    await eventually(counts);
    expect(find.descendant(of:counts,matching:find.text('0 due · 2 new · 0 scheduled')),findsOneWidget);
    expect(store.xp,0); expect(store.progressOf('box'),isNull);
    expect(t.takeException(),isNull); await t.pumpWidget(const SizedBox());
  });

  testWidgets('Selected course reaches guided discovery, exact resume, daily and flashcards', (t) async {
    glossaryFixture();
    final images = (await t.runAsync(() => GeneratedWordImages.load(repo,bundle:bundle)))!;
    final store = await freshStudyProgress();
    addTearDown(store.dispose);
    store.updateSettings(autoSpeak:false);
    final voice = _StudyVoice(store);
    await t.binding.setSurfaceSize(const Size(320,568));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MultiProvider(providers:[
      Provider<Repository>.value(value:repo),
      Provider<Speaker>.value(value:voice),
      Provider<GeneratedWordImages?>.value(value:images),
      Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
      ChangeNotifierProvider<ProgressStore>.value(value:store),
    ],child:MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:AppLocalizations.localizationsDelegates,
      home:Builder(builder:(context)=>Scaffold(body:SafeArea(child:Column(children:[
        const StudyCoursePicker(),
        FilledButton(key:const ValueKey('learn'),onPressed:()=>openGuidedLesson(context,repo.topics.first),child:const Text('Learn')),
        for (final k in [PracticeKind.daily,PracticeKind.flashcards,PracticeKind.mixed])
          FilledButton(key:ValueKey(k.name),onPressed:()=>launchPractice(context,k),
              child:Text(k.name)),
      ])))),
    )));
    Future<void> tap(String name) async {
      final target = find.byKey(ValueKey(name));
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
      expect(t.takeException(),isNull);
    }
    await tap('study-course-picker');
    await tap('study-course:englishSpanish');
    expect(store.studyCourse,'englishSpanish');
    expect(store.readingDirection,isNull);
    await tap('learn');
    expect(find.byType(StudyRoundScreen),findsOneWidget);
    await tap('course-round-voice');
    expect(voice.spoken.single,startsWith('es:'));
    await tap('course-round-next');
    await tap('course-round-next');
    expect(find.byKey(const ValueKey('course-round-target')),findsNothing);
    await tap('course-round-reveal');
    await tap('course-round-remembered');
    await t.pageBack();
    await t.pumpAndSettle();
    await tap('learn');
    expect(find.byKey(const ValueKey('course-round-input')),findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    for (final key in ['daily','flashcards','mixed']) {
      await tap(key);
      expect(find.byType(StudyRoundScreen),findsOneWidget);
      expect(find.text('English to Español'),findsOneWidget);
      expect(find.byKey(const ValueKey('course-round-target')),findsNothing);
      await tap('course-round-reveal');
      expect(find.byKey(const ValueKey('course-round-target')),findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
    }
    expect(store.studyHistory().count,1);
    expect(recommendedStudyWorld(repo,store)?.id,repo.topics.first.id);
    expect(store.xp,0);
    expect(store.wordsSeen,0);
    expect(store.sessions,0);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Private mixed quiz with no graded cues offers multilingual ungraded text study',(t) async {
    glossaryFixture();
    final images=(await t.runAsync(()=>GeneratedWordImages.load(repo,bundle:bundle)))!;
    final store=await freshStudyProgress();addTearDown(store.dispose);
    await store.bookmarkReading('englishSpanish','box');
    final voice=_NoStudyVoice(store);
    await t.pumpWidget(MultiProvider(providers:[
      Provider<Repository>.value(value:repo),
      Provider<Speaker>.value(value:voice),
      Provider<GeneratedWordImages?>.value(value:images),
      Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
      ChangeNotifierProvider<ProgressStore>.value(value:store),
    ],child:MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:AppLocalizations.localizationsDelegates,
      home:Builder(builder:(context)=>Scaffold(body:FilledButton(
        onPressed:()=>launchPractice(context,PracticeKind.mixed,words:[repo.word('box')!]),
        child:const Text('Open no-cue mixed'),
      ))),
    )));
    await t.tap(find.text('Open no-cue mixed'));await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('study-fallback-note')),findsOneWidget);
    expect(t.widget<ChoiceChip>(find.byKey(const ValueKey('production-direction:englishSpanish'))).selected,isTrue);
    expect(find.text('caja'),findsNothing);
    final reveal=find.byKey(const ValueKey('production-reveal'));
    await t.ensureVisible(reveal);await t.tap(reveal);await t.pumpAndSettle();
    expect(find.descendant(of:find.byKey(const ValueKey('production-comparison')),matching:find.text('caja')),findsOneWidget);
    expect(store.xp,0);expect(store.sessions,0);expect(store.progressOf('box'),isNull);
    expect(t.takeException(),isNull);await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'Study one picture group in Bengali and repeat without recording progress',
    (t) async {
      glossaryFixture();
      final images = (await t.runAsync(
        () => GeneratedWordImages.load(repo, bundle: bundle),
      ))!;
      expect(images.glossary!.count, 2);
      final store = await freshStudyProgress();
      addTearDown(store.dispose);
      final voice = _StudyVoice(store);
      await t.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        Provider<Speaker>.value(
          value: voice,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('bn'),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: PreviewExplorer(
                  images: images,
                  topic: repo.topics.single,
                  page: 0,
                ),
              ),
            ),
          ),
        ),
      );
      Finder keyed(String value) => find.byKey(ValueKey(value));
      Future<void> waitFor(String key) async {
        for (var i = 0; i < 60 && keyed(key).evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await t.pump(const Duration(milliseconds: 50));
        }
        expect(keyed(key), findsOneWidget);
      }

      Future<void> tap(String key) async {
        await waitFor(key);
        await t.ensureVisible(keyed(key));
        await t.pumpAndSettle();
        await t.tap(keyed(key));
        await t.pumpAndSettle();
      }

      await tap('map-menu');
      await tap('map-group:1');
      await tap('study-launch');
      expect(find.text('ছবি দেখে অনুশীলন'), findsOneWidget);
      expect(find.text('বাক্স'), findsNothing);
      expect(find.text('Box'), findsNothing);
      await tap('study-listen');
      expect(voice.spoken, ['box']);
      for (final (name, prompt, answer, before, after) in const [
        ('englishBengali', 'Box', 'বাক্স', 'box', 'bn:বাক্স:true'),
        ('bengaliEnglish', 'বাক্স', 'Box', 'bn:বাক্স:false', 'box'),
        ('englishSpanish', 'Box', 'caja', 'box', 'es:caja:true'),
      ]) {
        await tap('study-direction');
        await tap('study-mode:$name');
        expect(find.text(prompt), findsOneWidget);
        expect(find.text(answer), findsNothing);
        expect(
          t.widget<TextField>(keyed('study-attempt')).controller!.text,
          isEmpty,
        );
        await tap('study-listen');
        expect(voice.spoken.last, before);
        await t.enterText(keyed('study-attempt'), 'My guess');
        await t.testTextInput.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
        expect(find.text(answer), findsOneWidget);
        expect(find.text('My guess'), findsOneWidget);
        await tap('study-slow');
        expect(voice.spoken.last, after);
      }
      await tap('study-direction');
      await tap('study-mode:picture');
      expect(find.text('My guess'), findsNothing);
      expect(find.text('caja'), findsNothing);
      await tap('study-reveal');
      expect(find.text('Box'), findsOneWidget);
      expect(find.text('বাক্স'), findsOneWidget);
      expect(find.text('caja'), findsOneWidget);
      await tap('study-repeat');
      expect(find.text('caja'), findsNothing);
      await tap('study-reveal');
      expect(find.text('caja'), findsOneWidget);
      expect(keyed('study-repeat'), findsNothing);
      await tap('study-next');
      await tap('study-again');
      await tap('study-reveal');
      await tap('study-next');
      await tap('study-close');
      expect(keyed('draft-list:$wordId'), findsNothing);
      expect(keyed('draft-list:box'), findsOneWidget);
      expect(store.xp, 0);
      expect(store.progressOf('box'), isNull);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
  );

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
        {'kind': 'topic-map'},
        {'groups': groups},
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
      final store = await freshStudyProgress();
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
      final numbers = find.byKey(const ValueKey('scene-numbers'));
      await t.ensureVisible(numbers);
      await t.pumpAndSettle();
      // A host without Pupilex localization delegates uses readable defaults.
      expect(t.widget<IconButton>(numbers).tooltip, 'Hide picture numbers');
      await t.tap(numbers);
      await t.pumpAndSettle();
      expect(t.widget<IconButton>(numbers).isSelected, isFalse);
      expect(t.widget<IconButton>(numbers).tooltip, 'Show picture numbers');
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
