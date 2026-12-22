import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/theme/motion_prefs.dart';
import 'package:pupliex/theme/tokens.dart';

void main() {
  testWidgets(
    'motion preferences honour reduced motion and ticker visibility',
    (tester) async {
      late BuildContext context;
      Future<void> mount({required bool reduced, required bool ticker}) =>
          tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: TickerMode(
                enabled: ticker,
                child: Builder(
                  builder: (c) {
                    context = c;
                    return const SizedBox();
                  },
                ),
              ),
            ),
          );
      await mount(reduced: false, ticker: true);
      expect(MotionPrefs.canRepeat(context), isTrue);
      expect(PxTokens.motion(context, PxTokens.standard), PxTokens.standard);
      await mount(reduced: false, ticker: false);
      expect(MotionPrefs.canRepeat(context), isFalse);
      await mount(reduced: true, ticker: true);
      expect(MotionPrefs.canRepeat(context), isFalse);
      expect(PxTokens.motion(context, PxTokens.standard), Duration.zero);
      expect(
        MotionPrefs.fade(context, PxTokens.standard),
        MotionPrefs.reducedFade,
      );
      expect(
        MotionPrefs.fade(context, const Duration(milliseconds: 40)),
        const Duration(milliseconds: 40),
      );
    },
  );

  test('catalogue pulse and shake timings', () {
    expect(MotionPrefs.hotspotPulse.inMilliseconds, 1600);
    expect(MotionPrefs.wrongShake.inMilliseconds, 400);
  });
}
