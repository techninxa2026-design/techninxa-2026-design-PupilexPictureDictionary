import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/screens/reference_gallery_screen.dart';
import 'package:pupliex/theme/app_theme.dart';

Topic topic(String id, {List<Word> words = const []}) => Topic(
  id: id,
  unitId: 'study',
  title: id == 't086' ? 'U.S. History' : 'North America and Central America',
  emoji: 'x',
  pages: const [
    TopicPage(image: 'p001.webp', w: 100, h: 100, book: 1),
    TopicPage(image: 'p002.webp', w: 100, h: 100, book: 2),
  ],
  words: words,
);
void main() {
  testWidgets('Expanded geography keeps independent gallery with vocabulary present', (t) async {
    final expanded = topic('t093', words: List.generate(19,(i)=>Word(id:'synthetic-$i',label:'$i',text:'Synthetic place $i',kind:'word',page:i%2,topicId:'t093')));
    expect(hasReferenceGallery(expanded), isFalse);
    expect(hasSupplementaryGallery(expanded), isTrue);
    expect(expanded.words.length,19);
    await t.pumpWidget(MaterialApp(home:ReferenceGalleryScreen(topic:expanded)));
    await t.pumpAndSettle();
    expect(find.text('Page 1 of 2'),findsOneWidget);
    expect(find.text('Supplementary reference illustrations, separate from the vocabulary list. This gallery does not award learning progress.'),findsOneWidget);
    await t.tap(find.byTooltip('Next reference page'));
    await t.pumpAndSettle();
    expect(find.text('Page 2 of 2'),findsOneWidget);
    expect(t.takeException(),isNull);
  });

  test(
    'Both reference topics have two original pages and finite authored faces',
    () {
      for (final id in ['t086', 't093']) {
        final t = topic(id);
        expect(hasReferenceGallery(t), isTrue);
        expect(t.words, isEmpty);
        final pages = referencePagesFor(id);
        expect(pages.length, 2);
        for (final page in pages) {
          expect(page.figures, isNotEmpty);
          for (final f in page.figures) {
            expect(f.faces, isNotEmpty);
            expect(f.description, isNotEmpty);
            expect(
              f.faces.every(
                (p) =>
                    p.vertices.length >= 3 &&
                    p.vertices.every(
                      (v) => v.x.isFinite && v.y.isFinite && v.z.isFinite,
                    ),
              ),
              isTrue,
            );
          }
        }
      }
      expect(referencePagesFor('unknown'), isEmpty);
    },
  );
  testWidgets(
    'Reference pages remain navigable at compact 200% text and dark theme',
    (t) async {
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (final id in ['t086', 't093']) {
        await t.pumpWidget(
          MaterialApp(
            theme: pupilexTheme(Brightness.dark),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: ReferenceGalleryScreen(key: ValueKey(id), topic: topic(id)),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('Page 1 of 2'), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.tap(find.byTooltip('Next reference page'));
        await t.pumpAndSettle();
        expect(find.text('Page 2 of 2'), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.tap(find.byTooltip('Previous reference page'));
        await t.pumpAndSettle();
        expect(find.text('Page 1 of 2'), findsOneWidget);
        expect(t.takeException(), isNull);
      }
    },
  );
}
