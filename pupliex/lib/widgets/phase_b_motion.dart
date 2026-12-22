import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/motion_prefs.dart';

/// Runs short, local decorative animations with an idle interval. Stops when
/// the containing tab/route is hidden or reduced motion is requested.
class PhaseBPeriodicMotion extends StatefulWidget {
  final bool enabled;
  final Duration interval, duration, initialDelay;
  final Widget Function(BuildContext, double, Widget?) builder;
  final Widget? child;
  const PhaseBPeriodicMotion({
    super.key,
    this.enabled = true,
    required this.interval,
    required this.duration,
    this.initialDelay = Duration.zero,
    required this.builder,
    this.child,
  });
  @override
  State<PhaseBPeriodicMotion> createState() => _PhaseBPeriodicMotionState();
}

class _PhaseBPeriodicMotionState extends State<PhaseBPeriodicMotion>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController motion = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  Timer? timer;
  bool foreground = true, active = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(covariant PhaseBPeriodicMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration ||
        widget.interval != oldWidget.interval ||
        widget.initialDelay != oldWidget.initialDelay) {
      timer?.cancel();
      timer = null;
      active = false;
      motion.duration = widget.duration;
    }
    sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    if (mounted) sync();
  }

  void sync() {
    final next =
        foreground &&
        widget.enabled &&
        MotionPrefs.canRepeat(context) &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (next == active) return;
    active = next;
    timer?.cancel();
    timer = null;
    if (!active) {
      motion.stop();
      motion.value = 1;
      return;
    }
    schedule(
      widget.initialDelay == Duration.zero
          ? widget.interval
          : widget.initialDelay,
    );
  }

  void schedule(Duration delay) {
    timer = Timer(delay, () {
      timer = null;
      if (!mounted || !active) return;
      motion.forward(from: 0);
      schedule(widget.interval);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: motion,
    child: widget.child,
    builder: (context, child) => widget.builder(context, motion.value, child),
  );
}

/// Scroll-driven decoration. No sensors, timer, or rebuild of the scroll view.
class PhaseBScrollParallax extends StatelessWidget {
  final double distance;
  final Widget child;
  const PhaseBScrollParallax({
    super.key,
    this.distance = 12,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null || MotionPrefs.reduced(context)) return child;
    return AnimatedBuilder(
      animation: position,
      child: child,
      builder: (context, child) {
        final offset = (position.pixels * .06)
            .clamp(-distance, distance)
            .toDouble();
        return Transform.translate(
          offset: position.axis == Axis.horizontal
              ? Offset(-offset, 0)
              : Offset(0, offset),
          child: child,
        );
      },
    );
  }
}
