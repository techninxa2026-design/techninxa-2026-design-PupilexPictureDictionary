import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/screens/guided_lesson_screen.dart';
import 'package:pupliex/screens/session_screen.dart';

import 'phase3_engine_test.dart' show makeRepo;

class LessonVoice extends Speaker {
  LessonVoice(super.store);
  final spoken = <String>[];
  @override
  Future<void> say(String text, {bool slow = false}) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'A short plan prioritizes new words and never duplicates a term',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load(), repo = makeRepo();
      final topic = recommendedWorld(repo, store)!;
      final first = planGuidedWords(topic, store);
      expect(first.length, 5);
      expect(
        first.map((w) => normalizedText(w.text)).toSet().length,
        first.length,
      );
      store.markSeen(first.first);
      final next = planGuidedWords(topic, store);
      expect(next.map((w) => w.id), isNot(contains(first.first.id)));
      expect(store.xp, 0);
      await store.flush();
      store.dispose();
    },
  );
  testWidgets('Home starts a short guided discovery before practice', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = await ProgressStore.load(), repo = makeRepo();
    store.completeOnboarding(name: 'Student', avatar: '🦊', goal: 50);
    await store.flush();
    final voice = LessonVoice(store);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(Pupilex(repo: repo, progress: store, speaker: voice));
    await t.pumpAndSettle();
    final start = find.text('Start learning');
    await t.scrollUntilVisible(
      start,
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await t.ensureVisible(start);
    await t.pumpAndSettle();
    await t.tap(start);
    await t.pumpAndSettle();
    expect(find.byType(GuidedLessonScreen), findsOneWidget);
    final lesson = t.widget<GuidedLessonScreen>(
      find.byType(GuidedLessonScreen),
    );
    expect(lesson.words.length, 5);
    expect(voice.spoken, [lesson.words.first.speech]);
    for (var i = 1; i < lesson.words.length; i++) {
      await t.tap(find.text('Next word'));
      await t.pumpAndSettle();
      expect(voice.spoken.last, lesson.words[i].speech);
      expect(t.takeException(), isNull);
    }
    expect(store.xp, 0);
    expect(
      lesson.words.every((Word w) => (store.progressOf(w.id)?.seen ?? 0) > 0),
      isTrue,
    );
    await t.tap(find.text('Practice these words'));
    await t.pumpAndSettle();
    expect(find.byType(SessionScreen), findsOneWidget);
    expect(store.guidedDiscovery(lesson.topic.id), isNull);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
  });
  testWidgets('Home resumes the exact interrupted discovery after relaunch', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repo = makeRepo();
    var store = await ProgressStore.load();
    store.completeOnboarding(name: 'Student', avatar: '🦊', goal: 50);
    store.updateSettings(autoSpeak: false);
    await store.flush();
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);

    Future<void> launchHome() async {
      await t.pumpWidget(
        Pupilex(repo: repo, progress: store, speaker: LessonVoice(store)),
      );
      await t.pumpAndSettle();
      final button = find.byKey(const ValueKey('home:resume'));
      await t.scrollUntilVisible(
        button,
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(button);
      await t.pumpAndSettle();
      await t.tap(button);
      await t.pumpAndSettle();
    }

    await launchHome();
    final initial = t.widget<GuidedLessonScreen>(
      find.byType(GuidedLessonScreen),
    );
    final ids = initial.words.map((w) => w.id).toList();
    await t.tap(find.text('Next word'));
    await t.pumpAndSettle();
    expect(find.text('2 / 5'), findsOneWidget);
    expect(find.byKey(ValueKey(ids[1])), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();

    store = await ProgressStore.load();
    await launchHome();
    final resumed = t.widget<GuidedLessonScreen>(
      find.byType(GuidedLessonScreen),
    );
    expect(resumed.words.map((w) => w.id), ids);
    expect(find.text('2 / 5'), findsOneWidget);
    expect(find.byKey(ValueKey(ids[1])), findsOneWidget);
    expect(store.xp, 0);
    expect(store.progressOf(ids[1])!.seen, 1);
    await t.tap(find.text('Previous word'));
    await t.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.byKey(ValueKey(ids.first)), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    store.saveGuidedDiscovery(initial.topic.id, [ids.first, 'removed-word'], 1);
    await store.flush();

    await launchHome();
    final refreshed = t.widget<GuidedLessonScreen>(
      find.byType(GuidedLessonScreen),
    );
    expect(refreshed.words.map((w) => w.id), isNot(contains('removed-word')));
    expect(find.text('1 / 5'), findsOneWidget);
    expect(store.xp, 0);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
  });

  test(
    'Discovery bookmarks are isolated and invalid optional data preserves XP',
    () async {
      SharedPreferences.setMockInitialValues({});
      final original = await ProgressStore.load();
      original.addXp(17);
      original.saveGuidedDiscovery('t', ['w0', 'w1'], 1);
      original.saveGuidedDiscovery('other', ['word'], 0);
      await original.flush();
      original.dispose();

      final prefs = await SharedPreferences.getInstance();
      final data = jsonDecode(
        prefs.getString('pupilex.v1.state')!,
      ) as Map<String, dynamic>;
      final stats = data['stats'] as Map<String, dynamic>;
      final marks = stats['guidedDiscovery'] as Map<String, dynamic>;
      marks['bad'] = {
        'wordIds': ['duplicate', 'duplicate'],
        'index': 8,
      };
      await prefs.setString('pupilex.v1.state', jsonEncode(data));

      final restored = await ProgressStore.load();
      expect(restored.xp, 17);
      expect(restored.saveError, isNull);
      expect(restored.guidedDiscovery('bad'), isNull);
      expect(restored.guidedDiscovery('t')!.wordIds, ['w0', 'w1']);
      expect(restored.guidedDiscovery('t')!.index, 1);
      expect(restored.guidedDiscovery('other')!.wordIds, ['word']);
      restored.finishGuidedDiscovery('t');
      expect(restored.guidedDiscovery('t'), isNull);
      expect(restored.guidedDiscovery('other'), isNotNull);
      expect(restored.xp, 17);
      await restored.resetAll();
      expect(restored.guidedDiscovery('other'), isNull);
      restored.dispose();
    },
  );
}
