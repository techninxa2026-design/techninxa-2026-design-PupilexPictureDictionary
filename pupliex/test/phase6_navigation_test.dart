import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/screens/session_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/screens/home_screen.dart';
import 'package:pupliex/screens/library_screen.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/screens/search_screen.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';

import 'phase3_engine_test.dart' show makeRepo;

class TestVoice extends Speaker {
  TestVoice(super.store);
  final spoken = <String>[];
  @override
  Future<void> say(String text, {bool slow = false}) async {
    spoken.add(text);
    available = true;
  }

  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProgressStore store;
  late Repository repo;
  late TestVoice voice;
  Future<void> setup() async {
    SharedPreferences.setMockInitialValues({});
    store = await ProgressStore.load();
    store.completeOnboarding(name: 'Student', avatar: '🦊', goal: 50);
    await store.flush();
    repo = makeRepo();
    voice = TestVoice(store);
  }

  Future<void> cleanup() async {
    await store.flush();
    store.dispose();
  }

  test('Word of the day is stable on the local calendar date', () async {
    await setup();
    addTearDown(cleanup);
    final a = wordOfDay(repo, DateTime(2026, 12, 10, 0));
    final b = wordOfDay(repo, DateTime(2026, 12, 10, 23, 59));
    final c = wordOfDay(repo, DateTime(2026, 12, 11));
    expect(a!.id, b!.id);
    expect(c!.id, isNot(a.id));
  });
  test(
    'Picture approval is explicit and rejects unknown or unlocated IDs',
    () async {
      await setup();
      addTearDown(cleanup);
      expect(const PictureApprovals.empty().ids, isEmpty);
      final a = PictureApprovals.fromJson({
        'version': 1,
        'approvedWordIds': ['w0', 'w0'],
      }, repo);
      expect(a.ids, {'w0'});
      expect(
        () => PictureApprovals.fromJson({
          'version': 1,
          'approvedWordIds': ['unknown'],
        }, repo),
        throwsFormatException,
      );
      expect(
        () => PictureApprovals.fromJson({
          'version': 1,
          'approvedWordIds': ['w4'],
        }, repo),
        throwsFormatException,
      );
    },
  );
  test('Scene focus transform scales and clamps both edges', () {
    const size = Size(300, 400), rect = Rect.fromLTWH(20, 10, 260, 380);
    final center = sceneFocusTransform(size, rect, .5, .5);
    expect(center.entry(0, 0), 2.5);
    expect(center.entry(1, 1), 2.5);
    expect(center.entry(0, 3), -225);
    expect(center.entry(1, 3), -300);
    for (final x in [0.0, 1.0]) {
      for (final y in [0.0, 1.0]) {
        final m = sceneFocusTransform(size, rect, x, y);
        expect(m.entry(0, 3), inInclusiveRange(-450, 0));
        expect(m.entry(1, 3), inInclusiveRange(-600, 0));
      }
    }
  });
  Future<void> mount(WidgetTester t) async {
    await t.pumpWidget(Pupilex(repo: repo, progress: store, speaker: voice));
    await t.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 12),
    );
  }

  Future<void> unmount(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await cleanup();
  }

  for(final limited in [true,false]) {
    testWidgets('Mixed quiz discloses only shorter eligible decks: $limited',(t) async {
      await setup();
      await t.binding.setSurfaceSize(const Size(360,640));
      addTearDown(()=>t.binding.setSurfaceSize(null));
      // A duplicate English label must not fill the requested 10 slots.
      final pool=limited?[repo.word('w0')!,repo.word('dup')!,repo.word('w1')!]:repo.allWords;
      await t.pumpWidget(MultiProvider(
        providers:[
          Provider<Repository>.value(value:repo),
          Provider<Speaker>.value(value:voice),
          Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
          ChangeNotifierProvider<ProgressStore>.value(value:store),
        ],
        child:MaterialApp(
          supportedLocales:AppLocalizations.supportedLocales,
          localizationsDelegates:AppLocalizations.localizationsDelegates,
          builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(disableAnimations:true,textScaler:const TextScaler.linear(2)),child:child!),
          home:Builder(builder:(context)=>Scaffold(body:FilledButton(
            onPressed:()=>launchPractice(context,PracticeKind.mixed,words:pool),
            child:const Text('Open mixed quiz'),
          ))),
        ),
      ));
      await t.tap(find.text('Open mixed quiz'));
      await t.pumpAndSettle();
      expect(find.byType(SessionScreen),findsOneWidget);
      final notice=find.byKey(const ValueKey('short-mixed-quiz'));
      expect(notice,limited?findsOneWidget:findsNothing);
      if(limited) {
        expect(find.text('2 of 10 questions: not enough distinct eligible words or learning resources.'),findsOneWidget);
      }
      expect(store.xp,0);
      expect(t.takeException(),isNull);
      await unmount(t);
    });
  }

  testWidgets('Tablet rail keeps all destinations and learning available', (t) async {
    t.view.physicalSize = const Size(1024, 768);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await setup();
    await mount(t);
    expect(find.byKey(const ValueKey('adaptive-navigation-rail')), findsOneWidget);
    expect(find.byType(BottomAppBar), findsNothing);
    for (final label in ['Home', 'Library', 'Practice', 'Progress']) {
      expect(find.byKey(ValueKey('nav:$label')), findsOneWidget);
    }
    await t.tap(find.byKey(const ValueKey('nav:Library')));
    await t.pumpAndSettle();
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(t.takeException(), isNull);
    await unmount(t);
  });

  testWidgets('Four tabs and visual approval notice', (t) async {
    t.view.physicalSize = const Size(412, 915);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await setup();
    await mount(t);
    for (final label in ['Home', 'Library', 'Practice', 'Progress']) {
      expect(find.byKey(ValueKey('nav:$label')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('nav:Learn')), findsOneWidget);
    expect(find.byType(BottomAppBar), findsOneWidget);
    final indicator = find.byKey(const ValueKey('nav:indicator'));
    expect(indicator, findsOneWidget);
    final initialX = t.getCenter(indicator).dx;
    await t.tap(find.byKey(const ValueKey('nav:Practice')));
    await t.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 12),
    );
    expect(find.text('Practice studio'), findsOneWidget);
    expect(t.getCenter(indicator).dx, greaterThan(initialX));
    expect(
      t.getCenter(indicator).dx,
      closeTo(t.getCenter(find.byKey(const ValueKey('nav:Practice'))).dx, 1),
    );
    expect(
      find.textContaining('Visual games require reviewed artwork'),
      findsOneWidget,
    );
    await t.tap(find.byKey(const ValueKey('nav:Progress')));
    await t.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 12),
    );
    expect(find.text('Your learning journey'), findsOneWidget);
    await unmount(t);
  });
  testWidgets(
    'Search finds vocabulary and opens the word card; save and self-rate',
    (t) async {
      await setup();
      await mount(t);
      await t.tap(find.byKey(const ValueKey('nav:Library')));
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
      await t.enterText(find.byType(TextField), 'kitten');
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
      final row = find.text('Kitten');
      expect(row, findsOneWidget);
      await t.tap(row);
      await t.pump();
      // Asset-free CI must allow asynchronous missing-image resolution without waiting for a spinner to settle.
      await t.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(TopicScreen), findsOneWidget);
      expect(store.lastTopicId, 't');
      expect(voice.spoken, ['kitten']);
      await t.scrollUntilVisible(
        find.text('Kitten'),
        120,
        scrollable: find
            .descendant(
              of: find.byType(TopicScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Kitten'), findsOneWidget);
      await t.scrollUntilVisible(
        find.text('Save'),
        120,
        scrollable: find
            .descendant(
              of: find.byType(TopicScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.ensureVisible(find.text('Save'));
      await t.pump();
      await t.tap(find.text('Save'));
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
      expect(store.isStarred('w10'), isTrue);
      await t.scrollUntilVisible(
        find.text('I know it'),
        120,
        scrollable: find
            .descendant(
              of: find.byType(TopicScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.ensureVisible(find.text('I know it'));
      await t.pump();
      await t.tap(find.text('I know it'));
      await t.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 12),
      );
      expect(store.boxOf('w10'), 1);
      expect(store.xp, 0);
      await unmount(t);
    },
  );
  testWidgets(
    'Library unit opens unlocked path and list mode, then enters topic',
    (t) async {
      await setup();
      await mount(t);
      await t.tap(find.byKey(const ValueKey('nav:Library')));
      await t.pumpAndSettle();
      expect(find.text('Picture library'), findsOneWidget);
      final unit = find.byType(UnitTile);
      await t.ensureVisible(unit);
      await t.pumpAndSettle();
      await t.tap(unit);
      await t.pumpAndSettle();
      expect(find.byType(UnitScreen), findsOneWidget);
      expect(find.text('Your learning path'), findsOneWidget);
      expect(find.text('Up next'), findsOneWidget);
      await t.tap(find.byTooltip('Switch to list'));
      await t.pumpAndSettle();
      expect(find.text('All topics'), findsOneWidget);
      expect(find.byType(TopicTile), findsOneWidget);
      await t.tap(find.byTooltip('Switch to learning path'));
      await t.pumpAndSettle();
      final node = find.byKey(const ValueKey('path:t'));
      await t.ensureVisible(node);
      await t.pumpAndSettle();
      await t.tap(node);
      await t.pumpAndSettle();
      expect(find.byType(TopicScreen), findsOneWidget);
      expect(store.lastTopicId, 't');
      expect(store.xp, 0);
      expect(t.takeException(), isNull);
      await unmount(t);
    },
  );
  testWidgets('Small-screen dark home and library navigation', (t) async {
    await setup();
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    store.updateSettings(theme: ThemeMode.dark);
    await mount(t);
    expect(t.takeException(), isNull);
    await t.tap(find.byKey(const ValueKey('nav:Library')));
    await t.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 12),
    );
    expect(t.takeException(), isNull);
    await unmount(t);
  });
  testWidgets(
    'Every practice mode remains visible in bento layout; listening opens original scope picker',
    (t) async {
      await setup();
      await mount(t);
      await t.tap(find.byKey(const ValueKey('nav:Practice')));
      await t.pumpAndSettle();
      final scroll = find
          .descendant(
            of: find.byType(PracticeHubScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      for (final k in PracticeKind.values.where(
        (k) => k != PracticeKind.daily && k != PracticeKind.review,
      )) {
        final tile = find.byKey(ValueKey('practice:mode:${k.name}'));
        await t.scrollUntilVisible(tile, 200, scrollable: scroll);
        expect(tile, findsOneWidget);
        expect(t.getSize(tile).height, greaterThanOrEqualTo(48));
      }
      final listen = find.byKey(const ValueKey('practice:mode:listen'));
      await t.scrollUntilVisible(listen, -200, scrollable: scroll);
      await t.ensureVisible(listen);
      await t.pumpAndSettle();
      await t.tap(listen);
      await t.pumpAndSettle();
      expect(find.text('My words (smart mix)'), findsOneWidget);
      expect(find.text('Pick a topic'), findsOneWidget);
      expect(find.text('Starred'), findsOneWidget);
      expect(find.text('Weak words'), findsOneWidget);
      expect(t.takeException(), isNull);
      await unmount(t);
    },
  );
  testWidgets(
    'Progress gives access to all saved words beyond the first twenty',
    (t) async {
      await setup();
      for (final word in repo.allWords) {
        store.toggleStar(word);
      }
      await mount(t);
      await t.tap(find.byKey(const ValueKey('nav:Progress')));
      await t.pumpAndSettle();
      final all = find.text('View all ${repo.wordCount} saved words');
      await t.scrollUntilVisible(
        all,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(all);
      await t.pumpAndSettle();
      await t.tap(all);
      await t.pumpAndSettle();
      expect(find.byType(SearchScreen), findsOneWidget);
      expect(find.text('${repo.wordCount} matches'), findsOneWidget);
      expect(find.text('Saved vocabulary'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'take a walk');
      await t.pumpAndSettle();
      expect(find.text('1 matches'), findsOneWidget);
      expect(store.starredWords(repo).length, repo.wordCount);
      expect(t.takeException(), isNull);
      await unmount(t);
    },
  );
}
