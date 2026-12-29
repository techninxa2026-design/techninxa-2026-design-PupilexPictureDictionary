import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../widgets/opening_brand.dart';

/// One finite startup animation, independent of persisted onboarding.
class SplashGate extends StatefulWidget {
  final Widget child;
  const SplashGate({super.key, required this.child});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );
  bool done = false, started = false;
  @override
  void initState() {
    super.initState();
    controller.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted && !done) {
        setState(() => done = true);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.stop();
      done = true;
    } else if (!started && !done) {
      started = true;
      controller.forward();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: PxTokens.motion(context, PxTokens.short),
    child: done
        ? KeyedSubtree(key: const ValueKey('ready'), child: widget.child)
        : Scaffold(
            key: const ValueKey('splash'),
            body: OpeningCanvas(
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    child: AnimatedBuilder(
                      animation: controller,
                      child: const WelcomeArt(height: 144),
                      builder: (context, child) {
                        final t = Curves.easeOutCubic.transform(
                          (controller.value / .7).clamp(0.0, 1.0),
                        );
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.scale(scale: .83 + .17 * t, child: child),
                            const SizedBox(height: 12),
                            Opacity(
                              opacity: t,
                              child: Transform.translate(
                                offset: Offset(0, 12 * (1 - t)),
                                child: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: PupilexWordmark(large: true),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
  );
}
