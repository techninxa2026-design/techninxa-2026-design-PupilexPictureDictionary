import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/flashcards_screen.dart';
import 'package:pupliex/screens/memory_match_screen.dart';
import 'package:pupliex/screens/speak_screen.dart';
import 'package:pupliex/screens/result_screen.dart';
import 'package:pupliex/widgets/picture_crop.dart';
import 'package:pupliex/worlds/utensil_meshes.dart';
import 'package:pupliex/theme/app_theme.dart';

import 'phase3_engine_test.dart' show makeRepo;
import 'phase5_session_test.dart' show TestSpeaker;

class FakeRecognition implements SpeechRecognition {
  final bool available;
  FakeRecognition(this.available);
  void Function(double)? level;
  void Function(String, bool)? result;
  String? locale;
  int cancelled = 0;
  @override
  Future<bool> initialize(void Function(String) onError) async => available;
  @override
  Future<List<String>> locales() async => ['fr_FR', 'en_US'];
  @override
  Future<void> listen(
    String locale, {
    required void Function(double) onLevel,
    required void Function(String, bool) onResult,
  }) async {
    this.locale = locale;
    level = onLevel;
    result = onResult;
  }

  @override
  Future<void> cancel() async {
    cancelled++;
  }
}

void main() {
  late ProgressStore store;
  Future<void> setup() async {
    SharedPreferences.setMockInitialValues({});
    store = await ProgressStore.load();
    store.updateSettings(haptics: false, autoSpeak: false);
  }

  Widget host(Repository repo, Widget screen, {double scale = 1}) =>
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ProgressStore>.value(value: store),
          Provider<Repository>.value(value: repo),
          Provider<Speaker>.value(value: TestSpeaker(store)),
        ],
        child: MaterialApp(
          theme: pupilexTheme(Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: screen,
        ),
      );
  void phone(WidgetTester t) {
    t.view.physicalSize = const Size(412, 915);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        finder,
        180,
        maxScrolls: 20,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await t.ensureVisible(finder);
    await t.pumpAndSettle();
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  Future<void> clear(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
  }

  testWidgets(
    'Flashcards stack two scaled cards and use accessible rating and swipe without double scoring',
    (t) async {
      await setup();
      phone(t);
      final repo = makeRepo();
      await t.pumpWidget(
        host(
          repo,
          FlashcardsScreen(
            words: repo.allWords.take(3).toList(),
            approved: const {},
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('flashcard:depth:1')), findsOneWidget);
      expect(find.byKey(const ValueKey('flashcard:depth:2')), findsOneWidget);
      await tap(t, find.text('Hear pronunciation'));
      await tap(t, find.text('Tap to reveal'));
      expect(find.text('Got it'), findsOneWidget);
      final card = find.byKey(const ValueKey('flashcard:swipe'));
      await t.ensureVisible(card);
      await t.pumpAndSettle();
      await t.drag(card, const Offset(130, 0));
      await t.pumpAndSettle();
      expect(store.xp, 10);
      await tap(t, find.text('Hear pronunciation'));
      await tap(t, find.text('Tap to reveal'));
      await tap(t, find.text('Still learning'));
      expect(store.xp, 10);
      expect(t.takeException(), isNull);
      await clear(t);
    },
  );
  testWidgets(
    'Memory grid locks six pairs and shared results award exactly 60 XP',
    (t) async {
      await setup();
      phone(t);
      final ids = utensilMeshIds.take(6).toList();
      final repo = Repository.fromJson({
        'units': [
          {
            'id': 'u',
            'title': 'Unit',
            'emoji': '',
            'color': 'abcdef',
            'topics': ['t045'],
          },
        ],
        'topics': [
          {
            'id': 't045',
            'unit': 'u',
            'title': 'Utensils',
            'emoji': '',
            'pages': [
              {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
            ],
            'words': [
              for (var i = 0; i < ids.length; i++)
                {
                  'id': ids[i],
                  'label': '$i',
                  'text': 'Utensil $i',
                  'kind': 'word',
                  'page': 0,
                },
            ],
          },
        ],
      });
      await t.pumpWidget(
        host(
          repo,
          MemoryMatchScreen(
            words: repo.allWords,
            approved: ids.toSet(),
            meshOnly: true,
          ),
          scale: 2,
        ),
      );
      await t.pumpAndSettle();
      final grid = t.widget<GridView>(find.byType(GridView));
      expect(
        (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
            .crossAxisCount,
        3,
      );
      final pictures = <String, int>{}, words = <String, int>{};
      for (var i = 0; i < 12; i++) {
        final tile = find.byKey(ValueKey('memory:tile:$i'));
        await t.ensureVisible(tile);
        await t.pumpAndSettle();
        final image = find.descendant(
          of: tile,
          matching: find.byType(PictureCrop),
        );
        if (image.evaluate().isNotEmpty) {
          pictures[t.widget<PictureCrop>(image).word.id] = i;
        } else {
          for (final w in repo.allWords) {
            if (find
                .descendant(of: tile, matching: find.text(w.display))
                .evaluate()
                .isNotEmpty) {
              words[w.id] = i;
            }
          }
        }
      }
      expect(pictures.length, 6);
      expect(words.length, 6);
      // A mismatch consumes one move but never earns XP or locks either card.
      final wrongA = find.byKey(ValueKey('memory:tile:${pictures[ids.first]}'));
      final wrongB = find.byKey(ValueKey('memory:tile:${words[ids.last]}'));
      await tap(t, wrongA);
      await tap(t, wrongB);
      expect(store.xp, 0);
      await t.pump(const Duration(milliseconds: 800));
      await t.pumpAndSettle();
      for (final id in ids) {
        final a = find.byKey(ValueKey('memory:tile:${pictures[id]}')),
            b = find.byKey(ValueKey('memory:tile:${words[id]}'));
        await tap(t, a);
        await tap(t, b);
      }
      expect(store.xp, 60);
      expect(store.sessions, 1);
      final result = t.widget<ResultScreen>(find.byType(ResultScreen)).summary;
      expect(result.memoryMoves, 7);
      expect(result.perfect, isFalse);
      expect(find.text('All six pairs matched!'), findsOneWidget);
      expect(t.takeException(), isNull);
      await clear(t);
    },
  );
  testWidgets(
    'Speak recognition accepts 0.8 and ignores stale duplicate callback',
    (t) async {
      await setup();
      phone(t);
      final repo = makeRepo(), fake = FakeRecognition(true);
      await t.pumpWidget(
        host(repo, SpeakScreen(words: [repo.word('w0')!], recognition: fake)),
      );
      await t.pumpAndSettle();
      expect(
        t.getSize(find.byKey(const ValueKey('speak:mic'))),
        const Size(96, 96),
      );
      await tap(t, find.byTooltip('Start microphone'));
      expect(fake.locale, 'en_US');
      expect(find.text('Listening on device…'), findsOneWidget);
      fake.level!(7);
      fake.result!('appl', true);
      fake.result!('appl', true);
      await t.pumpAndSettle();
      expect(find.text('Text match accepted'), findsOneWidget);
      expect(store.xp, 10);
      await tap(t, find.text('Continue'));
      expect(find.byType(ResultScreen), findsOneWidget);
      expect(store.sessions, 1);
      expect(store.xp, 10);
      expect(t.takeException(), isNull);
      await clear(t);
    },
  );
  testWidgets(
    'Unavailable speech fallback permits self-check with no XP at 200% text',
    (t) async {
      await setup();
      phone(t);
      final repo = makeRepo(), fake = FakeRecognition(false);
      await t.pumpWidget(
        host(
          repo,
          SpeakScreen(words: [repo.word('w0')!], recognition: fake),
          scale: 2,
        ),
      );
      await t.pumpAndSettle();
      await tap(t, find.byTooltip('Start microphone'));
      final fallback = find.text('Listen and repeat');
      if (fallback.evaluate().isEmpty) {
        await t.scrollUntilVisible(
          fallback,
          180,
          scrollable: find.byType(Scrollable).first,
        );
      }
      expect(fallback, findsOneWidget);
      await tap(t, find.text('I repeated it'));
      expect(store.xp, 0);
      expect(store.boxOf('w0'), 0);
      final result = t.widget<ResultScreen>(find.byType(ResultScreen)).summary;
      expect(result.skipped, 1);
      expect(result.attempted, 0);
      expect(t.takeException(), isNull);
      await clear(t);
    },
  );
}
