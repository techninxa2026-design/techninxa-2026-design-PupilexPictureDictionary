import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/theme.dart';
import 'package:pupliex/core/ui_feedback.dart';
import 'package:pupliex/widgets/cover_art.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/screens/topic_screen.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final b in Brightness.values) {
    test('Primary, surface and readable secondary colors meet AA: $b', () {
      final t = buildTheme(b), c = t.colorScheme;
      expect(contrast(c.primary, c.onPrimary), greaterThanOrEqualTo(4.5));
      expect(contrast(c.primary, c.surface), greaterThanOrEqualTo(4.5));
      expect(t.navigationBarTheme.indicatorColor, c.primary);
      expect(
        contrast(c.primaryContainer, c.onPrimaryContainer),
        greaterThanOrEqualTo(4.5),
      );
      expect(contrast(c.surface, c.onSurface), greaterThanOrEqualTo(4.5));
      expect(
        contrast(c.surface, c.onSurfaceVariant),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(t.scaffoldBackgroundColor, c.onSurface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(t.scaffoldBackgroundColor, c.onSurfaceVariant),
        greaterThanOrEqualTo(4.5),
      );
    });
  }
  testWidgets('Every dictionary category has an original cover', (t) async {
    expect(categoryCoverIds.length, 12);
    for (final id in [
      ...categoryCoverIds,
      'daily',
      'review',
      'listen',
      'spelling',
    ]) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 180,
                height: 100,
                child: CategoryCover(category: id),
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(ValueKey('category-cover:$id')), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
  testWidgets(
    'Unillustrated topics show contextual cover without altering vocabulary',
    (t) async {
      final topic = Topic(
        id: 't999',
        unitId: 'health',
        title: 'Example',
        emoji: '',
        pages: const [TopicPage(image: 'p999.webp', w: 100, h: 100, book: 1)],
        words: const [],
      );
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: TopicCover(topic: topic)),
        ),
      );
      expect(
        find.byKey(const ValueKey('category-cover:health')),
        findsOneWidget,
      );
      expect(topic.words, isEmpty);
    },
  );
  test(
    'Curated covers distinguish all 128 source topic titles and 13 activities',
    () {
      expect(topicCoverMotifs.length, 128);
      expect(topicCoverMotifs.values.toSet().length, 128);
      expect(
        activityCoverMotifs.keys.toSet(),
        PracticeKind.values.map((k) => k.name).toSet(),
      );
      expect(activityCoverMotifs.values.toSet().length, 13);
      expect(
        topicMotifs(' A COFFEE SHOP MENU '),
        isNot(topicMotifs('A Restaurant')),
      );
    },
  );
  testWidgets('Distinct missing-art topic and activity previews are rendered', (
    t,
  ) async {
    for (final title in [
      'The Telephone',
      'A Hospital',
      'A Bank',
      'A Library',
    ]) {
      final topic = Topic(
        id: 't999',
        unitId: 'community',
        title: title,
        emoji: '',
        pages: const [TopicPage(image: 'p999.webp', w: 100, h: 100, book: 1)],
        words: const [],
      );
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 108,
                height: 88,
                child: TopicCover(topic: topic),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(TitleCover), findsOneWidget);
      expect(
        t.widget<TitleCover>(find.byType(TitleCover)).motifs,
        topicMotifs(title),
      );
      expect(t.takeException(), isNull);
    }
    for (final k in PracticeKind.values) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 68,
                height: 52,
                child: ActivityCover(activity: k.name),
              ),
            ),
          ),
        ),
      );
      expect(
        t.widget<TitleCover>(find.byType(TitleCover)).motifs,
        activityCoverMotifs[k.name],
      );
      expect(t.takeException(), isNull);
    }
  });
  test('Pronunciation defaults and previous default migrate safely', () async {
    SharedPreferences.setMockInitialValues({
      'pupilex.v1.state':
          '{"schemaVersion":1,"profile":{"rate":0.45},"stats":{"xp":23}}',
    });
    final p = await ProgressStore.load();
    expect(p.saveError, isNull);
    expect(p.ttsRate, .30);
    expect(p.xp, 23);
    expect(Speaker.learningRate(p.ttsRate, slow: true), closeTo(.195, .0001));
    expect(Speaker.learningRate(1), .50);
    p.updateSettings(rate: .45);
    await p.flush();
    p.dispose();
    final restored = await ProgressStore.load();
    expect(restored.saveError, isNull);
    expect(restored.ttsRate, .45);
    expect(restored.xp, 23);
    restored.dispose();
  });
  test(
    'Sound preference persists without changing learning progress',
    () async {
      SharedPreferences.setMockInitialValues({});
      final p = await ProgressStore.load();
      p.addXp(20);
      p.updateSettings(soundEffects: false);
      await p.flush();
      p.dispose();
      final restored = await ProgressStore.load();
      expect(restored.soundEffects, isFalse);
      expect(restored.xp, 20);
      restored.dispose();
    },
  );
  test('Sound cues use native channel only when enabled', () async {
    final calls = <String>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(UiFeedback.channel, (call) async {
      expect(call.method, 'play');
      calls.add(call.arguments as String);
      return true;
    });
    try {
      await UiFeedback.play(UiCue.tap, enabled: false);
      expect(calls, isEmpty);
      for (final cue in UiCue.values) {
        await UiFeedback.play(cue, enabled: true);
      }
      expect(calls, ['tap', 'correct', 'retry']);
    } finally {
      messenger.setMockMethodCallHandler(UiFeedback.channel, null);
    }
  });
}
