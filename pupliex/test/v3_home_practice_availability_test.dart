import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/home_screen.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/v3/transition/reviewed_bindings.dart';
import 'package:pupliex/widgets/px_tile.dart';

Repository limitedRepo() => Repository.fromJson({
  'units': [
    {
      'id': 'u',
      'title': 'Demo',
      'emoji': '📘',
      'color': '6755D8',
      'topics': ['t'],
    },
  ],
  'topics': [
    {
      'id': 't',
      'unit': 'u',
      'title': 'Demo',
      'emoji': '📘',
      'pages': [
        {'image': 'p001.webp', 'w': 1000, 'h': 1000, 'book': 1},
      ],
      'words': [
        {
          'id': 'apple',
          'label': '1',
          'text': 'apple',
          'kind': 'word',
          'page': 0,
        },
        {
          'id': 'apple2',
          'label': '2',
          'text': 'APPLE',
          'kind': 'word',
          'page': 0,
        },
        {'id': 'pear', 'label': '3', 'text': 'pear', 'kind': 'word', 'page': 0},
        {
          'id': 'phrase',
          'label': '4',
          'text': 'take a walk',
          'kind': 'phrase',
          'page': 0,
        },
      ],
    },
  ],
});

class LocalSpeaker extends Speaker {
  LocalSpeaker(super.store);
  @override
  Future<void> stop() async {}
  @override
  Future<void> init() async {}
}

void main() {
  testWidgets(
    'home counts distinct playable questions and updates when voice is unavailable',
    (t) async {
      t.view.physicalSize = const Size(412, 915);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      var now = DateTime(2026, 12, 10, 9);
      final store = await ProgressStore.load(clock: () => now);
      final repo = limitedRepo();
      store.completeOnboarding(name: 'Student', avatar: '🦊', goal: 60);
      store.updateSettings(haptics: false, autoSpeak: false);
      final speaker = LocalSpeaker(store);
      for (final id in ['apple', 'apple2', 'phrase']) {
        store.recordAnswer(repo.word(id)!, false);
      }
      now = now.add(const Duration(minutes: 11));
      expect(store.dueWords(repo).length, 3);
      Future<void> mount(Widget screen) => t.pumpWidget(
        MultiProvider(
          providers: [
            Provider<Repository>.value(value: repo),
            ChangeNotifierProvider<ProgressStore>.value(value: store),
            Provider<Speaker>.value(value: speaker),
            Provider<PictureApprovals>.value(
              value: const PictureApprovals.empty(),
            ),
            Provider<Reviewed2DTransition?>.value(value: null),
          ],
          child: MaterialApp(
            theme: pupilexTheme(Brightness.light),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            home: Scaffold(body: screen),
          ),
        ),
      );
      await mount(HomeScreen(onLibrary: () {}));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('Review vocabulary'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await t.pumpAndSettle();
      PxTile tile(String name) => t.widget<PxTile>(
        find.byWidgetPredicate(
          (w) =>
              w is PxTile && (w.semanticLabel?.startsWith('$name,') ?? false),
        ),
      );
      expect(
        tile('Review vocabulary').semanticLabel,
        'Review vocabulary, 1, Words due, 2 entries excluded (duplicate or unavailable cues)',
      );
      expect(
        tile('Daily challenge').semanticLabel,
        'Daily challenge, 2, Questions',
      );
      expect(
        find.text('2 entries excluded (duplicate or unavailable cues)'),
        findsOneWidget,
      );
      speaker.available = false;
      await t.pumpAndSettle();
      expect(
        tile('Review vocabulary').semanticLabel,
        'Review vocabulary, 0, No questions available, 3 entries excluded (duplicate or unavailable cues)',
      );
      expect(
        tile('Daily challenge').semanticLabel,
        'Daily challenge, 0, No questions available',
      );
      expect(
        find.text('3 entries excluded (duplicate or unavailable cues)'),
        findsOneWidget,
      );
      await mount(const PracticeHubScreen());
      await t.pumpAndSettle();
      expect(find.text('No questions available'), findsWidgets);
      expect(find.text('3 words due today'), findsNothing);
      expect(
        find.text('3 entries excluded (duplicate or unavailable cues)'),
        findsOneWidget,
      );
      speaker.available = true;
      await t.pumpAndSettle();
      expect(find.text('1 words due today'), findsOneWidget);
      expect(find.text('2 Questions'), findsOneWidget);
      expect(
        find.text('2 entries excluded (duplicate or unavailable cues)'),
        findsOneWidget,
      );
      expect(store.dueWords(repo).length, 3);
      expect(store.xp, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await store.flush();
      store.dispose();
    },
  );
}
