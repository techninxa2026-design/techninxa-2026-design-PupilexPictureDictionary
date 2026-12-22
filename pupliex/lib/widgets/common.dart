import '../l10n/ui_text.dart';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/ui_feedback.dart';
import '../theme/motion_prefs.dart';
import '../theme/tokens.dart';
import '../theme/haptic_prefs.dart';

bool reduceMotion(BuildContext context) => MotionPrefs.reduced(context);

class BouncyTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;
  const BouncyTap({
    super.key,
    required this.child,
    this.onTap,
    this.scale = .95,
    this.semanticLabel,
  });
  @override
  State<BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<BouncyTap> {
  bool pressed = false;
  @override
  void didUpdateWidget(covariant BouncyTap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null) pressed = false;
  }

  void _press(bool value) {
    if (pressed != value && mounted) setState(() => pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      label: widget.semanticLabel,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: UiFeedback.action(context, widget.onTap),
          enableFeedback: false,
          onHighlightChanged: _press,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: PxTokens.target,
              minHeight: PxTokens.target,
            ),
            child: AnimatedScale(
              scale: pressed && !reduceMotion(context) ? widget.scale : 1,
              duration: reduceMotion(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 120),
              curve: Curves.easeOutBack,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class PxButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;
  final bool outlined;
  final double height;
  const PxButton({
    super.key,
    required this.label,
    this.onTap,
    this.color = PX.primary,
    this.icon,
    this.outlined = false,
    this.height = 56,
  });
  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
    final min = Size(PxTokens.target, math.max(PxTokens.target, height));
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton(
              onPressed: HapticPrefs.action(
                context,
                UiFeedback.action(context, onTap),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: min,
                enableFeedback: false,
              ),
              child: child,
            )
          : FilledButton(
              onPressed: HapticPrefs.action(
                context,
                UiFeedback.action(context, onTap),
              ),
              style: FilledButton.styleFrom(
                enableFeedback: false,
                backgroundColor: color == PX.primary
                    ? Theme.of(context).colorScheme.primary
                    : color,
                foregroundColor: color == PX.primary
                    ? Theme.of(context).colorScheme.onPrimary
                    : PxTokens.readableOn(color),
                minimumSize: min,
              ),
              child: child,
            ),
    );
  }
}

class PxCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Gradient? gradient;
  final Color? color;
  final double radius;
  final VoidCallback? onTap;
  const PxCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.gradient,
    this.color,
    this.radius = 18,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? context.cardColor) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: gradient == null
            ? Border.all(
                color: Theme.of(context).colorScheme.outlineVariant
                    .withValues(alpha: .8),
              )
            : null,
        boxShadow: gradient == null ? null : softShadow(context),
      ),
      child: child,
    );
    return onTap == null
        ? content
        : BouncyTap(onTap: onTap, scale: .97, child: content);
  }
}

class ProgressRing extends StatelessWidget {
  final double value, size, stroke;
  final Color color;
  final Widget? child;
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 64,
    this.stroke = 8,
    this.color = PX.primary,
    this.child,
  });
  @override
  Widget build(BuildContext context) {
    final progress = value.isFinite ? value.clamp(0.0, 1.0).toDouble() : 0.0;
    return Semantics(
      value: '${(progress * 100).round()} percent',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        child: child,
        builder: (context, v, child) => SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RingPainter(v, stroke, color),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double v, stroke;
  final Color color;
  _RingPainter(this.v, this.stroke, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final width = stroke.clamp(0.0, size.shortestSide).toDouble();
    final rect = (Offset.zero & size).deflate(width / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      p..color = color.withValues(alpha: .18),
    );
    if (v > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * v,
        false,
        p..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.v != v || old.stroke != stroke || old.color != color;
}

class StatPill extends StatelessWidget {
  final String? emoji;
  final String text;
  final Color color;
  final IconData? icon;
  const StatPill({
    super.key,
    this.emoji,
    this.icon,
    required this.text,
    this.color = PX.sun,
  }) : assert(emoji != null || icon != null);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .16),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: icon != null
              ? Icon(icon, size: 18, color: context.textColor)
              : Text(emoji!, style: const TextStyle(fontSize: 16)),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: UiText(
            text,
            style: TextStyle(
              color: context.textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const SectionTitle(this.title, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 26, bottom: 10),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(uiText(context,title), style: Theme.of(context).textTheme.titleLarge),
          ),
        ),
        if (action != null && onAction != null)
          TextButton(onPressed: onAction, child: UiText(action!)),
      ],
    ),
  );
}

class PulseDot extends StatefulWidget {
  final double size;
  final Color color;
  final Widget? child;
  final bool pulse;
  const PulseDot({
    super.key,
    this.size = 30,
    this.color = PX.primary,
    this.child,
    this.pulse = true,
  });
  @override
  State<PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<PulseDot>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: MotionPrefs.hotspotPulse,
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted) _sync();
  }

  void _sync() {
    if (widget.pulse && MotionPrefs.canRepeat(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant PulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: widget.size * 1.9,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (widget.pulse && MotionPrefs.canRepeat(context))
          AnimatedBuilder(
            animation: _c,
            builder: (context, child) => Container(
              width: widget.size * (1 + _c.value * .9),
              height: widget.size * (1 + _c.value * .9),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withValues(alpha: .45 * (1 - _c.value)),
              ),
            ),
          ),
        Container(
          width: widget.size,
          height: widget.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: widget.child,
        ),
      ],
    ),
  );
}

class WrongShake extends StatefulWidget {
  final bool active;
  final Widget child;
  const WrongShake({super.key, required this.active, required this.child});
  @override
  State<WrongShake> createState() => _WrongShakeState();
}

class _WrongShakeState extends State<WrongShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: MotionPrefs.wrongShake,
  );
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
      _c.value = 1;
    }
  }

  @override
  void didUpdateWidget(covariant WrongShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && !reduceMotion(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) => Transform.translate(
      offset: Offset(
        reduceMotion(context)
            ? 0
            : math.sin(_c.value * math.pi * 6) * 8 * (1 - _c.value),
        0,
      ),
      child: child,
    ),
  );
}

class EmptyState extends StatelessWidget {
  final String emoji, title, message;
  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    required this.message,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        UiText(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        UiText(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.subtle),
        ),
      ],
    ),
  );
}

void showSnack(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: UiText(msg), behavior: SnackBarBehavior.floating),
    );
}
