import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/progress_screen.dart';
import 'package:pupliex/screens/search_screen.dart';
import 'package:pupliex/screens/settings_screen.dart';
import 'package:pupliex/screens/word_card.dart';
import 'package:pupliex/theme/app_theme.dart';

import 'phase3_engine_test.dart' show makeRepo;
import 'phase5_session_test.dart' show TestSpeaker;

class PreviewVoice extends TestSpeaker {
  PreviewVoice(super.store);
  final heard = <String>[];
  @override
  Future<void> say(String text, {bool slow = false}) async {
    heard.add(text);
    available = true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProgressStore store;
  late Repository repo;
  late PreviewVoice voice;
  Future<void> setup() async {
    SharedPreferences.setMockInitialValues({});
    store = await ProgressStore.load(clock: () => DateTime(2026, 12, 12, 12));
    store.updateSettings(haptics: false, autoSpeak: false, soundEffects: false);
    repo = makeRepo();
    voice = PreviewVoice(store);
  }

  Widget host(Widget page, {double scale = 1}) => MultiProvider(
    providers: [
      ChangeNotifierProvider<ProgressStore>.value(value: store),
      Provider<Repository>.value(value: repo),
      Provider<Speaker>.value(value: voice),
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
      home: Scaffold(body: page),
    ),
  );
  void phone(WidgetTester t) {
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    if (f.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        f,
        180,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 50,
      );
    }
    await t.ensureVisible(f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> clear(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
  }

  testWidgets(
    'Progress shows exact stats, today, unit and thirteen badges; all weak entries reachable',
    (t) async {
      await setup();
      phone(t);
      for (final w in repo.allWords.take(12)) {
        store.recordAnswer(w, false);
      }
      store.recordAnswer(repo.word('w0')!, true, earnedXp: 10);
      store.toggleStar(repo.word('w0')!);
      await t.pumpWidget(
        host(ProgressScreen(asOf: DateTime(2026, 12, 12)), scale: 2),
      );
      await t.pumpAndSettle();
      for (final label in ['Met', 'Learned', 'Mastered']) {
        final tile = find.byKey(ValueKey('progress:stat:$label'));
        if (tile.evaluate().isEmpty) {
          await t.scrollUntilVisible(
            tile,
            180,
            scrollable: find.byType(Scrollable).first,
          );
        }
        expect(tile, findsOneWidget);
      }
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('heat:2026-12-12')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('heat:2026-12-12')), findsOneWidget);
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('progress:unit:u')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const ValueKey('progress:unit:u')), findsOneWidget);
      expect(badgeDefs.length, 13);
      await tap(t, find.text('View all 12 weak words'));
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.text('12 matches'), findsOneWidget);
      expect(t.takeException(), isNull);
      await clear(t);
    },
  );
  testWidgets(
    'Sticky search highlights matches and opens shared word card; clear resets results',
    (t) async {
      await setup();
      phone(t);
      await t.pumpWidget(host(const SearchScreen(), scale: 2));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'kitten');
      await t.pumpAndSettle();
      expect(find.text('1 matches'), findsOneWidget);
      await tap(t, find.text('Kitten', findRichText: true));
      expect(find.byType(WordCard), findsOneWidget);
      Navigator.of(t.element(find.byType(WordCard))).pop();
      await t.pumpAndSettle();
      await tap(t, find.byTooltip('Clear search'));
      expect(find.text('Find a word'), findsOneWidget);
      expect(t.takeException(), isNull);
      await clear(t);
    },
  );
  testWidgets(
    'Settings five groups, voice preview and destructive reset cancel',
    (t) async {
      await setup();
      phone(t);
      store.addXp(50);
      await t.pumpWidget(host(const SettingsScreen(), scale: 2));
      await t.pumpAndSettle();
      for (final label in [
        'Profile',
        'Learning',
        'Voice',
        'Appearance',
        'Data',
      ]) {
        final group = find.byKey(ValueKey('settings:group:$label'));
        if (group.evaluate().isEmpty) {
          await t.scrollUntilVisible(
            group,
            200,
            scrollable: find.byType(Scrollable).first,
            maxScrolls: 50,
          );
        }
        expect(group, findsOneWidget);
      }
      await tap(t, find.text('Preview English voice'));
      expect(voice.heard, ['Hello, this is Pupilex']);
      await tap(t, find.text('Reset English dictionary progress'));
      await tap(t, find.text('Cancel'));
      expect(store.xp, 50);
      expect(t.takeException(), isNull);
      await clear(t);
    },
  );
}
