import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/widgets/motion.dart';

void main() {
  testWidgets('Arrival preserves child state across inactive tabs', (t) async {
    final active = ValueNotifier<bool>(true);
    addTearDown(active.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: active,
            builder: (context, value, _) => TickerMode(
              enabled: value,
              child: PageArrival(
                active: value,
                child: const TextField(key: ValueKey('input')),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('input')), 'kept');
    active.value = false;
    await t.pump();
    active.value = true;
    await t.pumpAndSettle();
    expect(find.text('kept'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('Progress animates to target and settles', (t) async {
    final v = ValueNotifier<double>(.2);
    addTearDown(v.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<double>(
            valueListenable: v,
            builder: (context, value, _) => MotionProgress(value: value),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(
      t
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      .2,
    );
    v.value = .8;
    await t.pump();
    await t.pump(const Duration(milliseconds: 120));
    final middle = t
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;
    expect(middle, greaterThan(.2));
    expect(middle, lessThan(.8));
    await t.pumpAndSettle();
    expect(
      t
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      .8,
    );
  });
  testWidgets('Reduced motion has immediate progress and finite art', (
    t,
  ) async {
    await t.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: Column(
              children: [
                MotionProgress(value: .7),
                SizedBox(height: 80, child: ArtReveal(child: Text('art'))),
              ],
            ),
          ),
        ),
      ),
    );
    expect(
      t
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      .7,
    );
    await t.pumpAndSettle();
    expect(find.text('art'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'Artwork fades in over 200ms and is immediately visible with reduced motion',
    (t) async {
      final key = find.byKey(const ValueKey('art:opacity'));
      Future<void> mount(bool reduced, Key identity) async {
        await t.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Scaffold(
                body: ArtReveal(
                  key: identity,
                  child: const Text('original art'),
                ),
              ),
            ),
          ),
        );
      }

      await mount(false, const ValueKey('normal'));
      expect(t.widget<Opacity>(key).opacity, 0);
      await t.pump(const Duration(milliseconds: 100));
      expect(t.widget<Opacity>(key).opacity, inExclusiveRange(0, 1));
      await t.pump(const Duration(milliseconds: 100));
      expect(t.widget<Opacity>(key).opacity, 1);
      await mount(true, const ValueKey('reduced'));
      expect(t.widget<Opacity>(key).opacity, 1);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Staggered entries are capped at eight and settle without continuous ticks',
    (t) async {
      final first = const ValueKey('entry-first'),
          eighth = const ValueKey('entry-eighth'),
          ninth = const ValueKey('entry-ninth');
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                StaggeredArrival(index: 0, child: Text('First', key: first)),
                StaggeredArrival(index: 7, child: Text('Eighth', key: eighth)),
                StaggeredArrival(index: 8, child: Text('Ninth', key: ninth)),
              ],
            ),
          ),
        ),
      );
      final firstOpacity = find
          .ancestor(of: find.byKey(first), matching: find.byType(Opacity))
          .first;
      final eighthOpacity = find
          .ancestor(of: find.byKey(eighth), matching: find.byType(Opacity))
          .first;
      double opacity(Finder f) => t.widget<Opacity>(f).opacity;
      expect(opacity(firstOpacity), 0);
      expect(opacity(eighthOpacity), 0);
      expect(
        find.ancestor(
          of: find.byKey(ninth),
          matching: find.byType(StaggeredArrival),
        ),
        findsOneWidget,
      );
      await t.pump(const Duration(milliseconds: 160));
      expect(opacity(firstOpacity), greaterThan(0));
      expect(opacity(eighthOpacity), 0);
      await t.pump(const Duration(milliseconds: 440));
      expect(opacity(firstOpacity), 1);
      expect(opacity(eighthOpacity), 1);
      await t.pumpAndSettle();
      expect(t.binding.hasScheduledFrame, isFalse);
      await t.pumpWidget(const SizedBox());
      expect(t.takeException(), isNull);
    },
  );
}
