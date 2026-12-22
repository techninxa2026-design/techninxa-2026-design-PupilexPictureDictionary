import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/screens/guided_lesson_screen.dart';
import 'package:pupliex/core/repository.dart';

import 'phase3_engine_test.dart' show makeRepo;
import 'support/world_voice.dart';
import 'support/reviewed_fixture.dart';
import 'package:pupliex/v3/transition/reviewed_bindings.dart';
import 'package:pupliex/v3/pilot/pilot_widgets.dart';

void main() {
  testWidgets('Reviewed explorer restores page selection and does not award scores', (t) async {
    t.view.physicalSize = const Size(412, 915);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final store = await ProgressStore.load();
    store.updateSettings(haptics:false,autoSpeak:false);
    final fixture = (await t.runAsync(makeReviewedFixture))!;
    final repo = fixture.repository;
    final voice = WorldVoice(store);
    await t.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ProgressStore>.value(value:store),
        Provider<Repository>.value(value:repo),
        Provider<Speaker>.value(value:voice),
        Provider<Reviewed2DTransition?>.value(value:fixture.transition),
        Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
      ],
      child: MaterialApp(theme:pupilexTheme(Brightness.dark),home:TopicScreen(topic:repo.topics.first)),
    ));
    await t.pump();
    expect(find.byType(PilotSceneExplorer),findsOneWidget);
    // Scene list is independent of image decoding and accessible to all learners.
    final first = fixture.transition.pageScene('t',0)!.regions.first;
    final row = find.byKey(ValueKey('pilot-object:${first.senseId}'));
    await t.ensureVisible(row);
    await t.pump();
    await t.tap(row);
    await t.pump();
    expect(find.text('Selected: ${first.label}'),findsOneWidget);
    final firstPage = find.byKey(const ValueKey('pilot-page:0'));
    final secondPage = find.byKey(const ValueKey('pilot-page:1'));
    await t.ensureVisible(secondPage);
    await t.pump();
    await t.tap(secondPage);
    await t.pump();
    await t.ensureVisible(firstPage);
    await t.pump();
    await t.tap(firstPage);
    await t.pump();
    expect(find.text('Selected: ${first.label}'),findsOneWidget);
    expect(store.xp,0);
    expect(t.takeException(),isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
    await t.runAsync(fixture.dispose);
  });

  testWidgets(
    'Topic practice exposes six primary modes and Learn opens actual topic lesson',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load(), repo = makeRepo();
      store.updateSettings(haptics: false, autoSpeak: false);
      final voice = WorldVoice(store), topic = repo.topics.first;
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ProgressStore>.value(value: store),
            Provider<Repository>.value(value: repo),
            Provider<Speaker>.value(value: voice),
            Provider<PictureApprovals>.value(
              value: const PictureApprovals.empty(),
            ),
          ],
          child: MaterialApp(
            theme: pupilexTheme(Brightness.dark),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations: true,
                textScaler: const TextScaler.linear(2),
              ),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: TopicPracticePanel(topic: topic),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final label in [
        'Learn',
        'Quiz',
        'Spell',
        'Scene hunt',
        'Memory',
        'Speak',
      ]) {
        final tile = find.byKey(ValueKey('topic:practice:$label'));
        expect(tile, findsOneWidget);
        expect(
          t.widget<ListTile>(tile).enabled,
          !['Scene hunt', 'Memory'].contains(label),
        );
      }
      final learn = find.byKey(const ValueKey('topic:practice:Learn'));
      await t.ensureVisible(learn);
      await t.pumpAndSettle();
      await t.tap(learn);
      await t.pumpAndSettle();
      expect(find.byType(GuidedLessonScreen), findsOneWidget);
      expect(
        t.widget<GuidedLessonScreen>(find.byType(GuidedLessonScreen)).topic.id,
        topic.id,
      );
      expect(store.xp, 0);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump();
      await store.flush();
      store.dispose();
    },
  );
}
