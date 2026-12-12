import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/core/theme.dart';
import 'package:pupliex/screens/question_views.dart';
import 'package:pupliex/widgets/picture_crop.dart';

import 'phase3_engine_test.dart' show makeRepo;

class FakeSpeaker extends Speaker {
  bool fail = false;
  int plays = 0;
  FakeSpeaker(super.store);
  @override
  Future<void> say(String text, {bool slow = false}) async {
    plays++;
    available = !fail;
  }

  @override
  void good() {}
  @override
  void bad() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProgressStore store;
  late Repository repo;
  late SessionBuilder builder;
  late FakeSpeaker speaker;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = await ProgressStore.load();
    store.updateSettings(autoSpeak: false);
    await store.flush();
    repo = makeRepo();
    builder = SessionBuilder(repo, store, rnd: Random(4));
    speaker = FakeSpeaker(store);
  });
  tearDown(() async {
    await store.flush();
    store.dispose();
  });
  Widget host(
    Question q,
    ValueChanged<bool> onDone,
    VoidCallback onUnavailable, {
    Object key = 0,
    SessionBuilder? engine,
    Brightness brightness = Brightness.light,
  }) => Provider<Speaker>.value(
    value: speaker,
    child: MaterialApp(
      theme: buildTheme(brightness),
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: buildQuestionView(
              q,
              onDone,
              builder: engine ?? builder,
              onUnavailable: onUnavailable,
              attemptKey: key,
            ),
          ),
        ),
      ),
    ),
  );
  Future<void> tapText(WidgetTester tester, String value) async {
    final finder = find.text(value);
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  test(
    'Crop bounds preserve aspect and remain inside source at all corners',
    () {
      const page = TopicPage(image: 'p001.webp', w: 1000, h: 1500, book: 1);
      for (final x in [0.0, .5, 1.0]) {
        for (final y in [0.0, .5, 1.0]) {
          final word = Word(
            id: 'w',
            label: '1',
            text: 'apple',
            kind: 'word',
            page: 0,
            topicId: 't',
            hx: x,
            hy: y,
          );
          final rect = cropBounds(page, word, aspect: 1.5);
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(1.000001));
          expect(rect.bottom, lessThanOrEqualTo(1.000001));
          expect(
            rect.width * page.w / (rect.height * page.h),
            closeTo(1.5, .000001),
          );
        }
      }
    },
  );
  testWidgets(
    'Listening uses text choices, requires audio and submits only once',
    (tester) async {
      final q = builder.make(QType.listenPick, repo.word('w0')!)!;
      final answers = <bool>[];
      var skipped = 0;
      await tester.pumpWidget(host(q, answers.add, () => skipped++));
      await tester.pumpAndSettle();
      expect(find.byType(PictureCrop), findsNothing);
      await tapText(tester, q.word.display);
      expect(answers, isEmpty);
      await tester.tap(find.byTooltip('Play pronunciation'));
      await tester.pumpAndSettle();
      await tapText(tester, q.word.display);
      expect(answers, [true]);
      await tapText(tester, q.word.display);
      expect(answers, [true]);
      expect(skipped, 0);
    },
  );
  testWidgets('Audio failure skips without a graded result', (tester) async {
    speaker.fail = true;
    final q = builder.make(QType.listenPick, repo.word('w0')!)!;
    final answers = <bool>[];
    var skipped = 0;
    await tester.pumpWidget(host(q, answers.add, () => skipped++));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Play pronunciation'));
    await tester.pumpAndSettle();
    expect(find.text('Voice unavailable. Tap to retry.'), findsOneWidget);
    await tapText(tester, 'Skip without penalty');
    expect(skipped, 1);
    expect(answers, isEmpty);
  });
  testWidgets(
    'Typing rejects blank input and accepts case-insensitive exact spelling',
    (tester) async {
      final q = builder.make(QType.typeIt, repo.word('w0')!)!;
      final answers = <bool>[];
      await tester.pumpWidget(host(q, answers.add, () {}));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Play pronunciation'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Check answer');
      expect(answers, isEmpty);
      await tester.enterText(find.byType(TextField), ' APPLE ');
      await tester.pumpAndSettle();
      await tapText(tester, 'Check answer');
      expect(answers, [true]);
    },
  );
  testWidgets('Letter tiles use individual indexes for duplicate letters', (
    tester,
  ) async {
    final q = builder.make(QType.spell, repo.word('w0')!)!;
    final answers = <bool>[];
    await tester.pumpWidget(host(q, answers.add, () {}));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Play pronunciation'));
    await tester.pumpAndSettle();
    final tiles = find.byWidgetPredicate(
      (w) => w is OptionTile && w.key is ValueKey<String>,
    );
    final list = tester.widgetList<OptionTile>(tiles).toList();
    final letters = list.map((w) {
      final c = w.child as Center;
      return (c.child as Text).data!;
    }).toList();
    final used = <int>{};
    for (final letter in 'APPLE'.split('')) {
      final i = List.generate(
        letters.length,
        (i) => i,
      ).firstWhere((i) => !used.contains(i) && letters[i] == letter);
      used.add(i);
      final f = find.byKey(ValueKey('letter:$i'));
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }
    await tapText(tester, 'Check spelling');
    expect(answers, [true]);
  });
  testWidgets(
    'Unapproved picture questions are ungraded and reset on a fresh attempt',
    (tester) async {
      final q = Question(QType.sceneHunt, repo.word('w0')!);
      final answers = <bool>[];
      var skips = 0;
      await tester.pumpWidget(host(q, answers.add, () => skips++));
      await tester.pumpAndSettle();
      expect(find.text('Reviewed scene unavailable.'), findsOneWidget);
      await tapText(tester, 'Skip without penalty');
      expect(skips, 1);
      await tester.pumpWidget(host(q, answers.add, () => skips++, key: 1));
      await tester.pumpAndSettle();
      await tapText(tester, 'Skip without penalty');
      expect(skips, 2);
      expect(answers, isEmpty);
    },
  );
  testWidgets('Small dark screen scrolls without layout exceptions', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final q = builder.make(QType.spell, repo.word('w0')!)!;
    await tester.pumpWidget(
      host(q, (_) {}, () {}, brightness: Brightness.dark),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Check spelling'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
