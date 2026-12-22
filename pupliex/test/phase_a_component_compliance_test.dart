import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/theme/tokens.dart';
import 'package:pupliex/widgets/px_button.dart';
import 'package:pupliex/widgets/px_progress.dart';
import 'package:pupliex/widgets/px_sheet.dart';
import 'package:pupliex/screens/dev_gallery.dart';
import 'package:pupliex/widgets/glass_bar.dart';
import 'package:pupliex/widgets/px_tile.dart';
import 'package:pupliex/widgets/pip_mascot.dart';
import 'package:pupliex/widgets/skeleton.dart';

Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  bool reduced = false,
  double scale = 1,
}) => MaterialApp(
  theme: pupilexTheme(brightness),
  builder: (context, body) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      disableAnimations: reduced,
      textScaler: TextScaler.linear(scale),
    ),
    child: body!,
  ),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets(
    'progress bumps on combo increase only, and not in reduced motion',
    (t) async {
      Future<void> mount(int combo, {bool reduced = false}) => t.pumpWidget(
        host(
          SizedBox(width: 200, child: PxProgressBar(value: .5, combo: combo)),
          reduced: reduced,
        ),
      );
      double scaleY() => t
          .widget<Transform>(
            find
                .descendant(
                  of: find.byType(PxProgressBar),
                  matching: find.byType(Transform),
                )
                .first,
          )
          .transform
          .storage[5];
      await mount(0);
      await t.pumpAndSettle();
      expect(scaleY(), 1);
      await mount(1);
      await t.pump(const Duration(milliseconds: 100));
      expect(scaleY(), greaterThan(1));
      await t.pumpAndSettle();
      expect(scaleY(), 1);
      await mount(0);
      await t.pump(const Duration(milliseconds: 100));
      expect(scaleY(), 1);
      await mount(3, reduced: true);
      await t.pump(const Duration(milliseconds: 100));
      expect(scaleY(), 1);
    },
  );

  for (final brightness in Brightness.values) {
    for (final size in [const Size(360, 640), const Size(412, 915)]) {
      testWidgets(
        'keycaps fit at 200 percent: ${brightness.name} ${size.width}',
        (t) async {
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
          var calls = 0;
          await t.pumpWidget(
            host(
              Padding(
                padding: const EdgeInsets.all(PxTokens.s20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PxButton(
                      label: 'Continue learning vocabulary',
                      icon: Icons.play_arrow_rounded,
                      onTap: () => calls++,
                    ),
                    const PxButton(label: 'Unavailable'),
                  ],
                ),
              ),
              brightness: brightness,
              reduced: true,
              scale: 2,
            ),
          );
          await t.pumpAndSettle();
          for (final e in find.byType(PxButton).evaluate()) {
            final bounds = t.getSize(find.byWidget(e.widget));
            expect(bounds.width, greaterThanOrEqualTo(PxTokens.target));
            expect(bounds.height, greaterThanOrEqualTo(PxTokens.target));
          }
          await t.tap(find.text('Continue learning vocabulary'));
          await t.pumpAndSettle();
          await t.tap(find.text('Unavailable'));
          await t.pumpAndSettle();
          expect(calls, 1);
          expect(t.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('toast replacement, timeout and dismissal remain safe', (
    t,
  ) async {
    await t.pumpWidget(
      host(
        Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton(
                onPressed: () => PxToast.show(context, 'First'),
                child: const Text('Show first'),
              ),
              TextButton(
                onPressed: () => PxToast.show(context, 'Second'),
                child: const Text('Show second'),
              ),
            ],
          ),
        ),
        reduced: true,
      ),
    );
    await t.tap(find.text('Show first'));
    await t.pump(const Duration(milliseconds: 80));
    expect(find.text('First'), findsOneWidget);
    await t.tap(find.text('Show second'));
    await t.pump(const Duration(milliseconds: 80));
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    await t.pump();
    expect(find.text('Second'), findsNothing);
    await t.tap(find.text('Show first'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Dismiss notification'));
    await t.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'all gallery components remain reachable at large text in light and dark',
    (t) async {
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: const DevGallery(),
        ),
      );
      await t.pumpAndSettle();
      for (final brightness in [Brightness.light, Brightness.dark]) {
        final scroll = find.byType(Scrollable).first;
        Future<void> reveal(Finder target) async {
          await t.scrollUntilVisible(
            target,
            180,
            scrollable: scroll,
            maxScrolls: 80,
          );
          await t.ensureVisible(target);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }

        if (brightness == Brightness.dark) {
          await t.tap(find.byTooltip('Switch light and dark theme'));
          await t.pumpAndSettle();
          // Scroll to the beginning of the same gallery after the theme toggle.
          final state = t.state<ScrollableState>(scroll);
          state.position.jumpTo(0);
          await t.pumpAndSettle();
        }
        await reveal(find.text('Primary keycap'));
        await t.tap(find.text('Primary keycap'));
        await t.pumpAndSettle();
        expect(find.text('Ready to learn!'), findsOneWidget);
        expect(
          Theme.of(t.element(find.text('Ready to learn!'))).brightness,
          brightness,
        );
        await t.tap(find.byTooltip('Dismiss notification'));
        await t.pumpAndSettle();
        await reveal(find.text('Example chip'));
        await t.tap(find.text('Example chip'));
        await t.pumpAndSettle();
        await reveal(find.byType(PxRing));
        await reveal(find.text('Pip moods'));
        await reveal(find.text('sleepy'));
        expect(find.byType(PipMascot), findsWidgets);
        await reveal(find.text('Open draggable sheet'));
        await t.tap(find.text('Open draggable sheet'));
        await t.pumpAndSettle();
        expect(find.byType(PxSheet), findsOneWidget);
        expect(t.takeException(), isNull);
        Navigator.of(t.element(find.byType(PxSheet))).pop();
        await t.pumpAndSettle();
        await reveal(find.text('Show loading skeleton'));
        final toggle = find.widgetWithText(
          SwitchListTile,
          'Show loading skeleton',
        );
        if (!t.widget<SwitchListTile>(toggle).value) {
          await t.tap(toggle);
          await t.pumpAndSettle();
        }
        await reveal(find.byType(PxSkeleton));
        await reveal(find.byType(GlassBar));
        expect(t.takeException(), isNull);
      }
      await t.pumpWidget(const SizedBox());
      await t.pump();
    },
  );

  testWidgets(
    'chip target is at least 48 dp; glass has solid reduced-motion fallback',
    (t) async {
      await t.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PxChip(label: 'Choose', selected: false, onSelected: (_) {}),
              const GlassBar(child: Text('Preview')),
            ],
          ),
          reduced: true,
        ),
      );
      await t.pumpAndSettle();
      final chip = t.getSize(find.byType(PxChip));
      expect(chip.height, greaterThanOrEqualTo(48));
      expect(chip.width, greaterThanOrEqualTo(48));
      expect(
        find.descendant(
          of: find.byType(GlassBar),
          matching: find.byType(BackdropFilter),
        ),
        findsNothing,
      );
    },
  );
}
