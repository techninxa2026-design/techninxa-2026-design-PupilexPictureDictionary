import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';

/// Markers remain 28 dp independently of scene zoom. Only the paint layer
/// ticks; the scene, vocabulary panel and semantics tree stay stationary.
class WorldHotspots extends StatefulWidget {
  final Rect artRect;
  final Map<String, Offset> points;
  final Map<String, int> numbers;
  final Set<String> mastered;
  final String? selected;
  final TransformationController transform;
  const WorldHotspots({
    super.key,
    required this.artRect,
    required this.points,
    required this.numbers,
    required this.mastered,
    required this.selected,
    required this.transform,
  });
  @override
  State<WorldHotspots> createState() => _WorldHotspotsState();
}

class _WorldHotspotsState extends State<WorldHotspots>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController pulse = AnimationController(
    vsync: this,
    duration: MotionPrefs.hotspotPulse,
  );
  late final AnimationController selection = AnimationController(
    vsync: this,
    duration: PxTokens.emphasized,
    value: 1,
  );
  bool foreground = true, reduced = false;
  String? previous;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant WorldHotspots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      previous = oldWidget.selected;
      if (reduced || !foreground || !TickerMode.valuesOf(context).enabled) {
        selection.stop();
        selection.value = 1;
      } else {
        selection.forward(from: 0);
      }
    }
    _sync();
  }

  void _sync() {
    reduced = MotionPrefs.reduced(context);
    final active =
        foreground &&
        MotionPrefs.canRepeat(context) &&
        (ModalRoute.of(context)?.isCurrent ?? true) &&
        widget.points.isNotEmpty;
    if (active) {
      if (!pulse.isAnimating) pulse.repeat();
    } else {
      pulse.stop();
      pulse.value = 0;
      selection.stop();
      selection.value = 1;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    if (mounted) _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    pulse.dispose();
    selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _HotspotPainter(
            widget.artRect,
            widget.points,
            widget.numbers,
            widget.mastered,
            widget.selected,
            previous,
            widget.transform,
            pulse,
            selection,
            !reduced &&
                foreground &&
                MotionPrefs.canRepeat(context) &&
                (ModalRoute.of(context)?.isCurrent ?? true),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
}

class _HotspotPainter extends CustomPainter {
  final Rect rect;
  final Map<String, Offset> points;
  final Map<String, int> numbers;
  final Set<String> mastered;
  final String? selected, previous;
  final TransformationController transform;
  final Animation<double> pulse, selection;
  final bool animate;
  final Map<String, TextPainter> labels = {};
  static final _spring = SpringSimulation(PxTokens.springBouncy, 0, 1, 0);
  _HotspotPainter(
    this.rect,
    this.points,
    this.numbers,
    this.mastered,
    this.selected,
    this.previous,
    this.transform,
    this.pulse,
    this.selection,
    this.animate,
  ) : super(repaint: Listenable.merge([transform, pulse, selection]));
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final progress = selection.value >= 1
        ? 1.0
        : _spring.x(selection.value * .48).clamp(0.0, 1.2).toDouble();
    for (final entry in points.entries) {
      final id = entry.key, p = entry.value;
      final at = MatrixUtils.transformPoint(
        transform.value,
        Offset(rect.left + p.dx * rect.width, rect.top + p.dy * rect.height),
      );
      if (!(Offset.zero & size).inflate(28).contains(at)) continue;
      final chosen = id == selected,
          opacity = selected == null || chosen ? 1.0 : .60;
      final radius =
          14.0 +
          3.5 *
              (chosen
                  ? progress
                  : id == previous
                  ? (1 - progress).clamp(0.0, 1.0)
                  : 0);
      final fill = mastered.contains(id) ? PxTokens.correct : PxTokens.indigo;
      final phase = (pulse.value + ((numbers[id] ?? 1) * .61803398875) % 1) % 1;
      if (animate) {
        canvas.drawCircle(
          at,
          radius * (1 + .9 * phase),
          Paint()..color = fill.withValues(alpha: .45 * (1 - phase) * opacity),
        );
      }
      canvas.drawCircle(
        at,
        radius,
        Paint()..color = fill.withValues(alpha: opacity),
      );
      canvas.drawCircle(
        at,
        radius - 1.25,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Colors.white.withValues(alpha: opacity),
      );
      final text = labels.putIfAbsent(
        id,
        () => TextPainter(
          text: TextSpan(
            text: mastered.contains(id) ? '✓' : '${numbers[id] ?? 1}',
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: (mastered.contains(id) ? PxTokens.inkLight : Colors.white)
                  .withValues(alpha: opacity),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
      );
      text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HotspotPainter old) => true;
}
