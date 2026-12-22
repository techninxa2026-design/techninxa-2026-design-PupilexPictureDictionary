import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';

enum PipMood { idle, happy, cheer, think, encourage, sleepy }

/// Original geometric mascot. Idle motion is confined to its paint boundary.
class PipMascot extends StatefulWidget {
  final PipMood mood;
  final double size;
  final bool animate;
  const PipMascot({
    super.key,
    this.mood = PipMood.idle,
    this.size = 96,
    this.animate = true,
  });
  @override
  State<PipMascot> createState() => _PipMascotState();
}

class _PipMascotState extends State<PipMascot>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: MotionPrefs.pipIdle,
  );
  Timer? timer;
  int tick = 0;
  bool wiggle = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted) sync();
  }

  void sync() {
    final enabled = widget.animate && MotionPrefs.canRepeat(context);
    if (!enabled) {
      timer?.cancel();
      timer = null;
      controller.stop();
      controller.value = 0;
      return;
    }
    timer ??= Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !MotionPrefs.canRepeat(context)) return;
      tick++;
      wiggle = tick.isEven;
      controller.forward(from: 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(covariant PipMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Pip, ${widget.mood.name}',
    child: RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedSwitcher(
          duration: MotionPrefs.fade(context, MotionPrefs.pipIdle),
          child: AnimatedBuilder(
            key: ValueKey(widget.mood),
            animation: controller,
            builder: (context, _) {
              final wave = math.sin(controller.value * math.pi);
              return CustomPaint(
                painter: _PipPainter(widget.mood, wave, wiggle),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _PipPainter extends CustomPainter {
  final PipMood mood;
  final double blink;
  final bool wiggle;
  const _PipPainter(this.mood, this.blink, this.wiggle);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final p = Paint()..isAntiAlias = true;
    void circle(double x, double y, double r, Color color) {
      canvas.drawCircle(Offset(x, y), r, p..color = color);
    }

    void rounded(
      double x,
      double y,
      double w,
      double h,
      double r,
      Color color,
    ) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        p..color = color,
      );
    }

    void ear(double x, double direction) {
      canvas.save();
      canvas.translate(x, 30);
      canvas.rotate(direction * (.13 + (wiggle ? .18 * blink : 0)));
      final path = Path()
        ..moveTo(-11, 4)
        ..quadraticBezierTo(-13, -3, -10, -10)
        ..lineTo(-2, -24)
        ..quadraticBezierTo(0, -28, 3, -23)
        ..lineTo(13, -7)
        ..quadraticBezierTo(17, 2, 11, 6)
        ..close();
      canvas.drawPath(path, p..color = PxTokens.indigoDeep);
      canvas.restore();
    }

    // Round triangle ears, rounded rectangle body, circular face and limbs.
    ear(29, -1);
    ear(71, 1);
    rounded(22, 44, 56, 48, 20, PxTokens.indigoDeep);
    rounded(25, 42, 50, 43, 20, PxTokens.indigo);
    circle(50, 40, 31, PxTokens.indigo);
    rounded(27, 30, 46, 32, 15, Colors.white);
    circle(22, 71, 9, PxTokens.indigoDeep);
    circle(78, mood == PipMood.cheer ? 47 : 71, 9, PxTokens.indigoDeep);
    rounded(31, 86, 14, 8, 4, PxTokens.indigoDeep);
    rounded(55, 86, 14, 8, 4, PxTokens.indigoDeep);
    final eyeHeight = mood == PipMood.sleepy
        ? 2.0
        : math.max(1.3, 9 * (1 - blink));
    for (final x in [39.0, 61.0]) {
      rounded(
        x - 3.5,
        42 - eyeHeight / 2,
        7,
        eyeHeight,
        3.5,
        PxTokens.inkLight,
      );
      if (mood == PipMood.happy || mood == PipMood.cheer) {
        circle(x, 52, 3, PxTokens.coral.withValues(alpha: .55));
      }
    }
    p.color = PxTokens.inkLight;
    p.strokeWidth = 2.5;
    p.strokeCap = StrokeCap.round;
    p.style = PaintingStyle.stroke;
    switch (mood) {
      case PipMood.cheer:
        p.style = PaintingStyle.fill;
        canvas.drawOval(const Rect.fromLTWH(44, 49, 12, 10), p);
        break;
      case PipMood.think:
        canvas.drawLine(const Offset(47, 54), const Offset(54, 54), p);
        break;
      case PipMood.sleepy:
        canvas.drawOval(const Rect.fromLTWH(47, 51, 6, 5), p);
        break;
      case PipMood.encourage:
        canvas.drawArc(
          const Rect.fromLTWH(44, 47, 12, 10),
          .15,
          math.pi - .3,
          false,
          p,
        );
        break;
      case PipMood.happy:
      case PipMood.idle:
        canvas.drawArc(
          const Rect.fromLTWH(43, 46, 14, 11),
          0,
          math.pi,
          false,
          p,
        );
        break;
    }
    p.style = PaintingStyle.fill;
    rounded(42, 68, 16, 9, 4, PxTokens.mint);
    if (mood == PipMood.cheer) {
      circle(13, 23, 3, PxTokens.sun);
      circle(88, 19, 4, PxTokens.sun);
      circle(91, 36, 2, PxTokens.mint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PipPainter old) =>
      old.mood != mood || old.blink != blink || old.wiggle != wiggle;
}
