import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/pip_mascot.dart';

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
    duration: const Duration(milliseconds: 1000),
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
            body: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: PxTokens.indigoGradient,
              ),
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    child: AnimatedBuilder(
                      animation: controller,
                      builder: (context, _) {
                        final t = controller.value;
                        final logo = PxTokens.releaseSpring.transform(
                          (t / .12).clamp(0.0, 1.0).toDouble(),
                        );
                        final word = Curves.easeOut.transform(
                          ((t - .2) / .38).clamp(0.0, 1.0).toDouble(),
                        );
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 42),
                                  child: Transform.scale(
                                    scale: .6 + .4 * logo,
                                    child: Container(
                                      width: 104,
                                      height: 104,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          PxTokens.lg,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.auto_stories_rounded,
                                        size: 60,
                                        color: PxTokens.indigo,
                                      ),
                                    ),
                                  ),
                                ),
                                Transform.translate(
                                  offset: Offset(0, 24 * (1 - word)),
                                  child: const PipMascot(
                                    size: 72,
                                    mood: PipMood.happy,
                                    animate: false,
                                  ),
                                ),
                              ],
                            ),
                            Opacity(
                              opacity: word,
                              child: Transform.translate(
                                offset: Offset(0, 10 * (1 - word)),
                                child: Text(
                                  'pupilex',
                                  style: PxText.display.copyWith(
                                    color: Colors.white,
                                  ),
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
