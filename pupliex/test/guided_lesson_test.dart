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
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
  });
}
