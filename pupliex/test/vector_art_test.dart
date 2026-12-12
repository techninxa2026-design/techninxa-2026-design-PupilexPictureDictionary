import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/widgets/picture_crop.dart';

Word makeWord(String id, {String? text}) => Word(
  id: id,
  label: id.split('_').last,
  text: text ?? id,
  kind: 'word',
  page: 0,
  topicId: id.split('_').first,
);
Topic makeClassroom() => Topic(
  id: 't001',
  unitId: 'u',
  title: 'Classroom',
  emoji: '',
  pages: const [TopicPage(image: 'p001.webp', w: 100, h: 100, book: 1)],
  words: [for (final n in classroomNodes) makeWord(n.id)],
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Original artwork covers the first three topic registries', () {
    expect(schoolArt.length, 36);
    expect(colorArt.length, 15);
    expect(fruitArt.length, 27);
    expect({...schoolArt.keys, ...colorArt.keys, ...fruitArt.keys}.length, 78);
    expect(weatherArt.length, 20);
    expect(relationArt.length, 9);
    expect(countArt.length, 28);
    expect(measureArt.length, 10);
    expect(
      {
        ...schoolArt.keys,
        ...colorArt.keys,
        ...fruitArt.keys,
        ...weatherArt.keys,
        ...relationArt.keys,
        ...countArt.keys,
        ...measureArt.keys,
        ...kitchenArt.keys,
        ...livingArt.keys,
        ...bathArt.keys,
        ...bedroomArt.keys,
        ...diningArt.keys,
        ...childrenArt.keys,
        ...cleaningArt.keys,
        ...choresArt.keys,
        ...houseArt.keys,
        ...gardenArt.keys,
        ...vegetableArt.keys,
        ...cookingArt.keys,
        ...utensilArt.keys,
        ...meatArt.keys,
        ...deliArt.keys,
        ...packageArt.keys,
        ...marketArt.keys,
        ...marketMeasureArt.keys,
      }.length,
      580,
    );
    expect(marketArt.length, 39);
    expect(marketMeasureArt.length, 12);
    expect(hasVectorArt(makeWord('t043_02')), isFalse);
    expect(hasVectorArt(makeWord('t043_030')), isFalse);
    expect(vectorQuizEligible(makeWord('t041_03')), isFalse);
    expect(deliArt.length, 30);
    expect(packageArt.length, 24);
    expect(vectorQuizEligible(makeWord('t040_01')), isFalse);
    expect(utensilArt.length, 30);
    expect(meatArt.length, 25);
    expect(hasVectorArt(makeWord('t045_03')), isFalse);
    expect(vectorQuizEligible(makeWord('t039_01')), isFalse);
    expect(vegetableArt.length, 29);
    expect(cookingArt.length, 10);
    expect(hasVectorArt(makeWord('t044_045')), isFalse);
    expect(hasVectorArt(makeWord('t044_0D')), isFalse);
    expect(vectorQuizEligible(makeWord('t038_01')), isFalse);
    expect(cleaningArt.length, 24);
    expect(choresArt.length, 12);
    expect(houseArt.length, 22);
    expect(gardenArt.length, 27);
    expect(diningArt.length, 27);
    expect(childrenArt.length, 24);
    expect(bathArt.length, 23);
    expect(bedroomArt.length, 26);
    expect(hasVectorArt(makeWord('t031_017')), isFalse);
    expect(hasVectorArt(makeWord('t031_018')), isFalse);
    expect(kitchenArt.length, 26);
    expect(livingArt.length, 25);
    expect(hasVectorArt(makeWord('t007_04')), isFalse);
    expect(hasVectorArt(makeWord('t010_010')), isFalse);
    expect(vectorQuizEligible(makeWord('t011_0100')), isTrue);
    expect(vectorQuizEligible(makeWord('t010_01')), isFalse);
    expect(hasVectorArt(makeWord('t001_01')), isTrue);
    expect(hasVectorArt(makeWord('t001_unknown')), isFalse);
    expect(vectorQuizEligible(makeWord('t001_130')), isFalse);
    expect(vectorQuizEligible(makeWord('t009_02')), isFalse);
  });
  test(
    'Every scene target is reachable and uses its own authored coordinates',
    () {
      for (final n in classroomNodes) {
        expect(
          classroomHit(n.rect.center.dx / 800, n.rect.center.dy / 500),
          n.id,
        );
        for (final other in classroomNodes.where((x) => x.id != n.id)) {
          expect(n.rect.overlaps(other.rect), isFalse);
        }
      }
      expect(classroomHit(0, 0), isNull);
      expect(classroomHit(double.nan, 0), isNull);
    },
  );
  test('Room layouts have reachable non-overlapping native nodes', () {
    for (final id in [
      't028',
      't030',
      't031',
      't032',
      't029',
      't033',
      't026',
      't027',
      't045',
      't041',
    ]) {
      final nodes = sceneNodes(id);
      for (final n in nodes) {
        expect(
          vectorSceneHit(id, n.rect.center.dx / 800, n.rect.center.dy / 500),
          n.id,
        );
        expect(hasVectorArt(makeWord(n.id)), isTrue);
        for (final other in nodes.where((x) => x.id != n.id)) {
          expect(n.rect.overlaps(other.rect), isFalse);
        }
      }
    }
  });
  testWidgets('Kitchen sink control changes state and can be reset', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 340,
              child: SingleChildScrollView(
                child: HousingLab(word: makeWord('t028_06')),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Resting state'), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('housing-action')));
    await t.tap(find.byKey(const ValueKey('housing-action')));
    await t.pumpAndSettle();
    expect(find.text('Active state'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('housing-action')));
    await t.pumpAndSettle();
    expect(find.text('Resting state'), findsOneWidget);
  });
  testWidgets('Bedroom and bathroom controls toggle and reset', (t) async {
    final action = find.byKey(const ValueKey('bedbath-action'));
    for (final id in ['t031_06', 't032_017']) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: BedBathLab(key: ValueKey(id), word: makeWord(id)),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Resting state'), findsOneWidget);
      await t.ensureVisible(action);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Active state'), findsOneWidget);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Resting state'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('Dining and toy study controls toggle and reset', (t) async {
    final action = find.byKey(const ValueKey('family-action'));
    for (final id in ['t029_04', 't033_024']) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: FamilyLab(key: ValueKey(id), word: makeWord(id)),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Resting state'), findsOneWidget);
      await t.ensureVisible(action);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Active state'), findsOneWidget);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Resting state'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('Maintenance controls toggle and reset', (t) async {
    final action = find.byKey(const ValueKey('maintenance-action'));
    for (final id in ['t034_0E', 't026_07', 't027_08']) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: MaintenanceLab(key: ValueKey(id), word: makeWord(id)),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Resting state'), findsOneWidget);
      await t.ensureVisible(action);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Active state'), findsOneWidget);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Resting state'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('Produce and cooking study controls toggle and reset', (t) async {
    final action = find.byKey(const ValueKey('produce-action'));
    for (final id in ['t038_012', 't044_0A']) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: ProduceLab(key: ValueKey(id), word: makeWord(id)),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Resting state'), findsOneWidget);
      await t.ensureVisible(action);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Active state'), findsOneWidget);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Resting state'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('Utensil and cooking state controls toggle and reset', (t) async {
    final action = find.byKey(const ValueKey('kitchen-tools-action'));
    for (final id in ['t045_01', 't045_018', 't045_023', 't039_025']) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: KitchenToolsLab(key: ValueKey(id), word: makeWord(id)),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Resting state'), findsOneWidget);
      await t.ensureVisible(action);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Active state'), findsOneWidget);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Resting state'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('New package and deli controls demonstrate meaningful states', (
    t,
  ) async {
    final action = find.byKey(const ValueKey('deli-pack-action'));
    for (final id in ['t042_013', 't042_020', 't040_01']) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: DeliPackLab(key: ValueKey(id), word: makeWord(id)),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Resting state'), findsOneWidget);
      await t.ensureVisible(action);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Active state'), findsOneWidget);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Resting state'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('Market controls open and reset and measurement fills change', (
    t,
  ) async {
    final action = find.byKey(const ValueKey('market-action'));
    for (final id in ['t041_03', 't041_118', 't041_123', 't043_0A']) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 340,
                child: SingleChildScrollView(
                  child: MarketLab(key: ValueKey(id), word: makeWord(id)),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Resting state'), findsOneWidget);
      await t.ensureVisible(action);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Active state'), findsOneWidget);
      await t.tap(action);
      await t.pumpAndSettle();
      expect(find.text('Resting state'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('Tap native classroom object without a raster image', (t) async {
    String? selected;
    final topic = makeClassroom();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 340,
              child: VectorClassroom(
                topic: topic,
                onSelect: (w) => selected = w.id,
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const ValueKey('scene:t001_06')));
    expect(selected, 't001_06');
    expect(find.byType(Image), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets('Every authored illustration paints without a source asset', (
    t,
  ) async {
    final ids = [
      ...schoolArt.keys,
      ...colorArt.keys,
      ...fruitArt.keys,
      ...weatherArt.keys,
      ...relationArt.keys,
      ...countArt.keys,
      ...measureArt.keys,
      ...kitchenArt.keys,
      ...livingArt.keys,
      ...bathArt.keys,
      ...bedroomArt.keys,
      ...diningArt.keys,
      ...childrenArt.keys,
      ...cleaningArt.keys,
      ...choresArt.keys,
      ...houseArt.keys,
      ...gardenArt.keys,
      ...vegetableArt.keys,
      ...cookingArt.keys,
      ...utensilArt.keys,
      ...meatArt.keys,
      ...deliArt.keys,
      ...packageArt.keys,
      ...marketArt.keys,
      ...marketMeasureArt.keys,
    ];
    for (final id in ids) {
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 220,
                height: 180,
                child: VectorWordArt(word: makeWord(id), animate: true),
              ),
            ),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: id);
      await t.pumpAndSettle();
      expect(find.byType(Image), findsNothing, reason: id);
    }
  });
  testWidgets('Native art reports readiness without extracted coordinates', (
    t,
  ) async {
    final topic = makeClassroom(), word = topic.words.first;
    bool? ready;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 200,
              child: PictureCrop(
                topic: topic,
                word: word,
                onReady: (v) => ready = v,
              ),
            ),
          ),
        ),
      ),
    );
    await t.pump();
    expect(ready, isTrue);
    expect(word.hasPic, isFalse);
    expect(find.byType(Image), findsNothing);
  });
  testWidgets('Count lab does not count the same counter twice', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ConceptLab(word: makeWord('t011_03')),
          ),
        ),
      ),
    );
    final first = find.byKey(const ValueKey('counter:0'));
    await t.tap(first);
    await t.pumpAndSettle();
    await t.tap(first);
    await t.pumpAndSettle();
    expect(find.text('Counted 1 of 3'), findsOneWidget);
    for (final i in [1, 2]) {
      await t.tap(find.byKey(ValueKey('counter:$i')));
      await t.pumpAndSettle();
    }
    expect(find.text('You counted all 3!'), findsOneWidget);
    await t.tap(find.text('Count again'));
    await t.pumpAndSettle();
    expect(find.text('Counted 0 of 3'), findsOneWidget);
  });
  test('Native quiz uses stable word IDs, not legacy PDF hotspots', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await ProgressStore.load();
    final t = makeClassroom();
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t001'],
        },
      ],
      'topics': [
        {
          'id': 't001',
          'unit': 'u',
          'title': 'Classroom',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (final w in t.words)
              {
                'id': w.id,
                'label': w.label,
                'text': w.text,
                'kind': w.kind,
                'page': 0,
              },
          ],
        },
      ],
    });
    final b = SessionBuilder(
      repo,
      store,
      nativeArt: true,
      approvedPictures: t.words.map((w) => w.id).toSet(),
      audioAvailable: false,
      rnd: Random(1),
    );
    final w = repo.word('t001_06')!;
    expect(w.hasPic, isFalse);
    expect(b.visual(w), isTrue);
    expect(b.make(QType.pictureQuiz, w), isNotNull);
    expect(b.make(QType.sceneHunt, w), isNotNull);
    expect(b.sceneHit(w, 174.5 / 800, 415 / 500), isTrue);
    await store.flush();
    store.dispose();
  });
}
