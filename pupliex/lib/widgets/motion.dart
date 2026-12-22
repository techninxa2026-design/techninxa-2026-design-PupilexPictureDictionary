import 'package:material_ui/material_ui.dart';

import '../theme/motion_prefs.dart';
import '../theme/tokens.dart';

/// Shared, finite motion. No repeating controllers or delayed timers.
/// Keeping the child mounted preserves scroll, text fields and study state.
class PageArrival extends StatefulWidget {
  final bool active;
  final Widget child;
  const PageArrival({super.key, required this.active, required this.child});
  @override
  State<PageArrival> createState() => _PageArrivalState();
}

class _PageArrivalState extends State<PageArrival>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: PxTokens.standard,
    value: 1,
  );
  bool _entered = false;
  void _sync({bool replay = false}) {
    if (!widget.active ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _controller.stop();
      _controller.value = 1;
      return;
    }
    if (replay || !_entered) {
      _entered = true;
      _controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant PageArrival oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync(replay: widget.active && !oldWidget.active);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) {
      final value = MediaQuery.disableAnimationsOf(context)
          ? 1.0
          : Curves.easeOutCubic.transform(_controller.value);
      return Opacity(
        opacity: .82 + .18 * value,
        child: Transform.translate(
          offset: Offset(0, PxTokens.s16 * (1 - value)),
          child: child,
        ),
      );
    },
  );
}

/// Finite per-item entrance: first eight items, 40ms stagger, 320ms travel.
class StaggeredArrival extends StatelessWidget {
  final int index;
  final Widget child;
  const StaggeredArrival({super.key, required this.index, required this.child});
  @override
  Widget build(BuildContext context) {
    if (index < 0 || index >= 8 || !MotionPrefs.visible(context)) {
      return child;
    }
    final reduced = MotionPrefs.reduced(context);
    final delay = reduced ? Duration.zero : MotionPrefs.listStagger * index;
    final total = MotionPrefs.fade(context, delay + MotionPrefs.listEnter);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(
        delay.inMilliseconds / total.inMilliseconds,
        1,
        curve: PxTokens.curveEnter,
      ),
      child: child,
      builder: (context, v, child) => Opacity(
        opacity: v,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, reduced ? 0 : PxTokens.s16 * (1 - v)),
          transformHitTests: false,
          child: child,
        ),
      ),
    );
  }
}

/// Finite reveal for prominent illustrations, never an endless floating loop.
class ArtReveal extends StatelessWidget {
  final Widget child;
  const ArtReveal({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final reduced = MotionPrefs.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1.0 : 0.0, end: 1.0),
      duration: MotionPrefs.movement(context, MotionPrefs.imageReveal),
      curve: Curves.easeOutCubic,
      child: RepaintBoundary(child: child),
      builder: (context, v, child) => Opacity(
        key: const ValueKey('art:opacity'),
        opacity: reduced ? 1 : v,
        alwaysIncludeSemantics: true,
        child: child,
      ),
    );
  }
}

/// Animate the numeric fill, not the widget identity or progress persistence.
class MotionProgress extends StatelessWidget {
  final double value, minHeight;
  final BorderRadiusGeometry? borderRadius;
  final Color? backgroundColor;
  const MotionProgress({
    super.key,
    required this.value,
    this.minHeight = 4,
    this.borderRadius,
    this.backgroundColor,
  });
  @override
  Widget build(BuildContext context) {
    final target = value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      value: '${(target * 100).round()} percent',
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduced ? target : 0.0, end: target),
          duration: reduced ? Duration.zero : const Duration(milliseconds: 460),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => LinearProgressIndicator(
            value: reduced ? target : v,
            minHeight: minHeight,
            borderRadius: borderRadius,
            backgroundColor: backgroundColor,
          ),
        ),
      ),
    );
  }
}

/// All Material routes use one subtle transition. Reduced motion is immediate.
class PupilexPageTransitions extends PageTransitionsBuilder {
  const PupilexPageTransitions();
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final eased = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: animation.drive(Tween(begin: .65, end: 1.0)),
      child: SlideTransition(
        position: eased.drive(
          Tween(begin: const Offset(.025, .012), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}
