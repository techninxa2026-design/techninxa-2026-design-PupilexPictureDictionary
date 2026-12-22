import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';

double _fraction(double v) => v.isFinite ? v.clamp(0.0, 1.0).toDouble() : 0;

class PxProgressBar extends StatefulWidget {
  final double value;
  final int combo;
  final Color color;
  final Color? trackColor;
  const PxProgressBar({
    super.key,
    required this.value,
    this.combo = 0,
    this.trackColor,
    this.color = PxTokens.indigo,
  });
  @override
  State<PxProgressBar> createState() => _PxProgressBarState();
}

class _PxProgressBarState extends State<PxProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bump = AnimationController(
    vsync: this,
    duration: MotionPrefs.comboPop,
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.08,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.08,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 60,
    ),
  ]).animate(_bump);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MotionPrefs.canRepeat(context)) {
      _bump.stop();
      _bump.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant PxProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.combo > oldWidget.combo && MotionPrefs.canRepeat(context)) {
      _bump.forward(from: 0);
    } else if (widget.combo < oldWidget.combo) {
      _bump.stop();
      _bump.value = 1;
    }
  }

  @override
  void dispose() {
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final value = widget.value, color = widget.color;
    return Semantics(
      value: '${(_fraction(value) * 100).round()} percent',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: _fraction(value)),
        duration: PxTokens.motion(context, const Duration(milliseconds: 400)),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) {
          final track = ClipRRect(
            borderRadius: BorderRadius.circular(PxTokens.pill),
            child: SizedBox(
              height: 14,
              child: ColoredBox(
                color: widget.trackColor ?? PxTokens.tonal(b),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: v,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color,
                            Color.lerp(color, Colors.white, .20)!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(PxTokens.pill),
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: FractionallySizedBox(
                          widthFactor: .88,
                          child: Container(
                            height: 3,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .28),
                              borderRadius: BorderRadius.circular(
                                PxTokens.pill,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          return AnimatedBuilder(
            animation: _scale,
            builder: (context, child) =>
                Transform.scale(scaleY: _scale.value, child: child),
            child: track,
          );
        },
      ),
    );
  }
}

class PxRing extends StatelessWidget {
  final double value, size;
  final Color color;
  final Widget? child;
  final Color? trackColor;
  const PxRing({
    super.key,
    required this.value,
    this.size = 96,
    this.color = PxTokens.mint,
    this.trackColor,
    this.child,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(_fraction(value) * 100).round()} percent',
    child: SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: _fraction(value)),
        duration: PxTokens.motion(context, PxTokens.celebrate),
        curve: Curves.easeOutCubic,
        child: child,
        builder: (context, v, c) => CustomPaint(
          painter: _PxRingPainter(
            v,
            color,
            trackColor ?? PxTokens.tonal(Theme.of(context).brightness),
          ),
          child: Center(child: c),
        ),
      ),
    ),
  );
}

class _PxRingPainter extends CustomPainter {
  final double value;
  final Color color, track;
  const _PxRingPainter(this.value, this.color, this.track);
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.min(10.0, size.shortestSide / 3);
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawOval(rect, p..color = track);
    if (value > 0) {
      p.shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [color, Color.lerp(color, Colors.white, .28)!],
      ).createShader(rect);
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, p);
    }
  }

  @override
  bool shouldRepaint(covariant _PxRingPainter old) =>
      value != old.value || color != old.color || track != old.track;
}

class MasteryPips extends StatelessWidget {
  final int box;
  final Color accent;
  const MasteryPips({
    super.key,
    required this.box,
    this.accent = PxTokens.indigo,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Mastery box ${box.clamp(0, 5)} of 5',
    child: ExcludeSemantics(
      child: Wrap(
        spacing: PxTokens.s4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 1; i <= 5; i++)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i <= box
                    ? accent
                    : PxTokens.outline(Theme.of(context).brightness),
              ),
            ),
          if (box >= 4)
            const Icon(Icons.star_rounded, color: PxTokens.sun, size: 14),
        ],
      ),
    ),
  );
}
