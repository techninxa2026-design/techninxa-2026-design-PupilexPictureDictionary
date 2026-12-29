import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';
import 'package:pupliex/v3/multilingual/course_memory_screen.dart';

import 'v3_course_memory_test.dart' show memoryFixture;

void main() {
  late Directory dir;
  late CourseMemoryDeck deck;
  late Map<String, CoursePicture> pictures;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('memory-widget');
    final images = [
      'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ0f/+ByKi/wEA',
      'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ/Y/+ByKi/wEA',
      'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAdQwIj+ByKi/wEA',
      'UklGRhwAAABXRUJQVlA4TBAAAAAvC8ABAAfQ//5H/wMR0f8A',
      'UklGRhwAAABXRUJQVlA4TBAAAAAvC8ABAAcQBSxg/wMR0f8A',
      'UklGRhwAAABXRUJQVlA4TBAAAAAvC8ABAAfQ0v5H/wMR0f8A',
    ];
    pictures = {};
    final catalog = memoryFixture();
    var i = 0;
    for (final id in catalog.senses.keys) {
      final bytes = base64Decode(images[i++]);
      final f = File('${dir.path}/$id.webp');
      await f.writeAsBytes(bytes);
      pictures[id] = CoursePicture(
        f.path,
        sha256.convert(bytes).toString(),
        bytes.length,
      );
    }
    final engine = MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
      verifiedPictures: {'en-bn': pictures},
    );
    final planner = CourseVisualPlanner(engine, 'en-bn');
    deck = planner.memoryDeck(
      planner.reviewQuestions(
        ReviewedVisualMode.wordToPicture,
        progress: const [],
        now: 1,
        seed: 1,
      ),
      Random(1),
    )!;
  });
  tearDown(() async {
    await dir.delete(recursive: true);
  });
  Widget app(
    Future<bool> Function(int, int, bool) match, {
    Future<void> Function(int)? completed,
  }) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: CourseMemoryScreen(
      deck: deck,
      pictures: pictures,
      onMatch: match,
      onCompleted: completed,
    ),
  );
  Future<void> settle(WidgetTester t, Finder marker) async {
    for (var i = 0; i < 180 && marker.evaluate().isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 40));
    }
  }

  Finder card(int i) => find.byKey(ValueKey('course-memory-card:$i'));
  Future<void> pick(WidgetTester t, int i) async {
    await t.ensureVisible(card(i));
    await t.tap(card(i));
    await t.pump();
  }

  testWidgets(
    'Six-pair game hides labels, counts mismatches, locks pairs and records each once',
    (t) async {
      var calls = 0, completions = 0;
      await t.runAsync(
        () => t.pumpWidget(
          app(
            (a, b, ready) async {
              expect(ready, isTrue);
              expect(deck.tiles[a].matches(deck.tiles[b]), isTrue);
              calls++;
              return true;
            },
            completed: (moves) async {
              expect(moves, 7);
              completions++;
            },
          ),
        ),
      );
      await settle(t, find.byKey(const ValueKey('course-memory-ready')));
      expect(find.byKey(const ValueKey('course-memory-ready')), findsOneWidget);
      expect(find.text('ব্যাংক'), findsNothing);
      final a = 0,
          b = deck.tiles.indexWhere((tile) => deck.tiles[a].matches(tile));
      final wrong = deck.tiles.indexWhere(
        (tile) => tile.word.senseId != deck.tiles[a].word.senseId,
      );
      await pick(t, a);
      await pick(t, wrong);
      await t.pump(const Duration(milliseconds: 800));
      expect(calls, 0);
      await pick(t, a);
      await pick(t, b);
      await t.pumpAndSettle();
      expect(calls, 1);
      expect(t.widget<OutlinedButton>(card(a)).onPressed, isNull);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Keep going?'), findsOneWidget);
      await t.tap(find.text('Keep learning'));
      await t.pumpAndSettle();
      expect(t.widget<OutlinedButton>(card(a)).onPressed, isNull);
      final done = {a, b};
      for (var i = 0; i < 12; i++) {
        if (done.contains(i)) continue;
        final j = deck.tiles.indexWhere((tile) => deck.tiles[i].matches(tile));
        await pick(t, i);
        await pick(t, j);
        await t.pumpAndSettle();
        done.addAll([i, j]);
      }
      expect(calls, 6);
      expect(completions, 1);
      expect(find.text('All six pairs matched!'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'Confirmed game exit preserves a recorded match and returns to its picker',
    (t) async {
      var matches = 0, completions = 0;
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CourseMemoryScreen(
                      deck: deck,
                      pictures: pictures,
                      onMatch: (a, b, ready) async {
                        matches++;
                        return true;
                      },
                      onCompleted: (moves) async {
                        completions++;
                      },
                    ),
                  ),
                ),
                child: const Text('Start game'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Start game'));
      await t.pump();
      await settle(t, find.byKey(const ValueKey('course-memory-ready')));
      expect(find.byKey(const ValueKey('course-memory-ready')), findsOneWidget);
      final partner = deck.tiles.indexWhere(
        (tile) => deck.tiles[0].matches(tile),
      );
      await pick(t, 0);
      await pick(t, partner);
      await t.pumpAndSettle();
      expect(matches, 1);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Keep going?'), findsOneWidget);
      await t.tap(find.text('Leave'));
      await t.pumpAndSettle();
      expect(find.text('Start game'), findsOneWidget);
      expect(matches, 1);
      expect(completions, 0);
    },
  );

  testWidgets('Corrupt reviewed memory picture prevents any match credit', (
    t,
  ) async {
    await t.runAsync(() => File(pictures.values.first.path).writeAsBytes([0]));
    var calls = 0;
    await t.runAsync(
      () => t.pumpWidget(
        app((_, __, ___) async {
          calls++;
          return true;
        }),
      ),
    );
    await settle(t, find.byKey(const ValueKey('course-memory-unavailable')));
    expect(
      find.byKey(const ValueKey('course-memory-unavailable')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('course-memory-ready')), findsNothing);
    expect(calls, 0);
  });
}
