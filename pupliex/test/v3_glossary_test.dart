import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/l10n/ui_locale.dart';
import 'package:pupliex/screens/search_screen.dart';
import 'package:pupliex/screens/word_card.dart';
import 'package:pupliex/v3/data/models.dart' show DataViolation;
import 'package:pupliex/v3/preview/private_glossary.dart';
import 'package:pupliex/v3/preview/private_scenes.dart';

import 'phase3_engine_test.dart' show makeRepo;
import 'v3_generated_word_images_test.dart' show PreviewBundle, row;
import 'support/world_voice.dart';

class _RecordingSpeaker extends WorldVoice {
  _RecordingSpeaker(super.store);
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final repo = makeRepo();
  final bundle = PreviewBundle([]);
  final source = Uint8List.fromList(utf8.encode('synthetic fixture'));
  final sourceHash = sha256.convert(source).toString();
  void stage({
    String? id,
    bool stale = false,
    bool release = false,
    bool omit = false,
  }) {
    final entries = [
      for (final word in repo.allWords)
        {
          'id': id ?? word.id,
          'identity': row(word)['identitySha256'],
          'status': word.id == 'w1' ? 'source-unclear' : 'pending',
          if (word.id != 'w1') ...{
            'bn': word.id == 'w0'
                ? 'আপেল'
                : word.id == 'w2'
                ? 'চেরি'
                : 'নমুনা',
            'es': word.id == 'w0'
                ? 'manzana'
                : word.id == 'w2'
                ? 'árbol'
                : word.id == 'w3'
                ? 'año'
                : 'manzana verde',
          },
        },
    ];
    if (omit) entries.removeLast();
    final raw = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'schemaVersion': 1,
          'sourceSha256': sourceHash,
          'gradedEligibility': false,
          'releaseEligible': release,
          'status': 'pending-language-and-rights-review',
          'entries': entries,
        }),
      ),
    );
    bundle.files['assets/data/pupilex.json'] = source;
    bundle.files[PrivateGlossary.path] = raw;
    bundle.files[PrivateScenes.index] = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'mode': 'development-preview',
          'gradedEligibility': false,
          'sourceSha256': sourceHash,
          'glossarySha256': stale ? 'changed' : sha256.convert(raw).toString(),
        }),
      ),
    );
  }

  setUp(stage);
  test(
    'Both scripts, accents, exact rank, filtered pool and unknown source',
    () async {
      final data = await PrivateGlossary.open(repo, bundle);
      expect(data.count, repo.wordCount - 1);
      expect(data.unclearCount, 1);
      expect(data.meaning('w1'), isNull);
      expect(data.search(repo.allWords, 'manzana').first.id, 'w0');
      expect(data.search(repo.allWords, 'apple'), hasLength(2));
      expect(data.search(repo.allWords, 'আপেল').single.id, 'w0');
      expect(data.search(repo.allWords, 'arbol').single.id, 'w2');
      expect(data.search(repo.allWords, 'ano'), isEmpty);
      expect(data.search(repo.allWords, 'año').single.id, 'w3');
      expect(data.search([repo.word('w2')!], 'আপেল'), isEmpty);
    },
  );
  test(
    'Rejects stale, remapped, incomplete or release-marked drafts',
    () async {
      for (final bad in [
        () => stage(stale: true),
        () => stage(id: 'w0'),
        () => stage(omit: true),
        () => stage(release: true),
      ]) {
        bad();
        await expectLater(
          PrivateGlossary.open(repo, bundle),
          throwsA(isA<DataViolation>()),
        );
      }
    },
  );
  test('Platform voice selection restores English and never substitutes another language', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = await ProgressStore.load();
    addTearDown(settings.dispose);
    final events = <String>[];
    const channel = MethodChannel('flutter_tts');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getLanguages') return ['es_ES', 'en-US'];
      if (call.method == 'setLanguage' || call.method == 'speak') {
        events.add('${call.method}:${call.arguments}');
      }
      return 1;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final speaker = Speaker(settings);
    expect(await speaker.sayTranslation('আপেল', 'bn'), isFalse);
    expect(await speaker.sayTranslation('manzana', 'es', slow: true), isTrue);
    await speaker.say('apple');
    expect(events, [
      'setLanguage:es-ES',
      'speak:manzana',
      'setLanguage:en-US',
      'speak:apple',
    ]);
  });
  Future<(ProgressStore, _RecordingSpeaker)> mountSearch(
    WidgetTester t,
    String language,
    Size size,
  ) async {
    final data = (await t.runAsync(() => PrivateGlossary.open(repo, bundle)))!;
    SharedPreferences.setMockInitialValues({});
    final settings = await ProgressStore.load();
    settings.updateSettings(haptics: false, autoSpeak: false);
    final voice = _RecordingSpeaker(settings);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MultiProvider(
        providers: [
          Provider<Repository>.value(value: repo),
          Provider<PrivateGlossary?>.value(value: data),
          Provider<Speaker>.value(value: voice),
          ChangeNotifierProvider<ProgressStore>.value(value: settings),
        ],
        child: MaterialApp(
          localizationsDelegates: pupilexLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(language),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const SearchScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    return (settings, voice);
  }

  testWidgets(
    'Spanish search keeps results reachable with large type and a keyboard',
    (t) async {
      final (settings, _) = await mountSearch(t, 'es', const Size(360, 640));
      expect(t.takeException(), isNull);
      await t.enterText(find.byType(TextField), 'manzana');
      t.view.viewInsets = const FakeViewPadding(bottom: 312);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final editable = find.byType(EditableText);
      expect(t.widget<EditableText>(editable).focusNode.hasFocus, isTrue);
      final title = find.text('Apple');
      await t.ensureVisible(title);
      await t.pumpAndSettle();
      expect(title.hitTestable(), findsOneWidget);
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      t.view.viewInsets = const FakeViewPadding(bottom: 150);
      t.view.physicalSize = const Size(640, 320);
      await t.pumpAndSettle();
      await t.ensureVisible(title);
      await t.pumpAndSettle();
      expect(title.hitTestable(), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await settings.flush();
      settings.dispose();
    },
  );
  testWidgets(
    'Bengali search, detail card, slow Spanish playback and no extra XP at 200% text',
    (t) async {
      final (settings, voice) = await mountSearch(
        t,
        'bn',
        const Size(360, 780),
      );
      await t.enterText(find.byType(TextField), 'আপেল');
      await t.pumpAndSettle();
      expect(find.text('Apple'), findsOneWidget);
      await t.tap(find.text('Apple'));
      await t.pumpAndSettle();
      expect(find.byType(WordCard), findsOneWidget);
      final listen = find.byKey(const ValueKey('translation-listen:es:true'));
      await t.ensureVisible(listen);
      await t.pumpAndSettle();
      await t.tap(listen);
      await t.pumpAndSettle();
      expect(voice.spoken, contains('es:manzana:true'));
      expect(settings.xp, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await settings.flush();
      settings.dispose();
    },
  );
}
