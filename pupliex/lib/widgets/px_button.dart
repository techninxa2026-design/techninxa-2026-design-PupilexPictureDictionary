import '../l10n/ui_text.dart';
import 'package:material_ui/material_ui.dart';

import '../core/ui_feedback.dart';
import '../theme/tokens.dart';
import '../theme/haptic_prefs.dart';
import '../theme/px_text.dart';

enum PxButtonVariant { filled, tonal, text }

/// A focusable keycap button. Minimum height grows for accessibility text sizes.
class PxButton extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? color;
  final PxButtonVariant variant;
  const PxButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.color,
    this.variant = PxButtonVariant.filled,
  });
  @override
  State<PxButton> createState() => _PxButtonState();
}

class _PxButtonState extends State<PxButton> {
  bool _pressed = false;
  void _highlight(bool v) {
    if (mounted && _pressed != v) setState(() => _pressed = v);
  }

  @override
  void didUpdateWidget(covariant PxButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness, enabled = widget.onTap != null;
    final filled = widget.variant == PxButtonVariant.filled,
        tonal = widget.variant == PxButtonVariant.tonal;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final color = enabled
        ? (filled
              ? widget.color ?? PxTokens.accent(b)
              : tonal
              ? PxTokens.tonal(b)
              : Colors.transparent)
        : PxTokens.tonal(b);
    final foreground = filled && enabled
        ? PxTokens.readableOn(color)
        : PxTokens.ink(b);
    final edge = filled && enabled
        ? (color == PxTokens.indigo
              ? PxTokens.indigoDeep
              : Color.lerp(color, Colors.black, .24)!)
        : Colors.transparent;
    final duration = PxTokens.motion(context, PxTokens.micro);
    final down = _pressed && enabled && !reduced;
    final radius = BorderRadius.circular(PxTokens.md + (down ? 6 : 0));
    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedScale(
        scale: down ? PxTokens.pressScale : 1,
        duration: duration,
        curve: down ? Curves.easeOutCubic : PxTokens.releaseSpring,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(color: edge, borderRadius: radius),
          padding: EdgeInsets.only(
            top: down ? 3 : 0,
            bottom: filled ? (down ? 1 : PxTokens.keycap) : 0,
          ),
          child: Material(
            color: color,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              borderRadius: radius,
              enableFeedback: false,
              splashFactory: NoSplash.splashFactory,
              highlightColor: Colors.transparent,
              onHighlightChanged: _highlight,
              onTap: enabled
                  ? () {
                      HapticPrefs.play(context, PxHaptic.selection);
                      UiFeedback.tap(context);
                      widget.onTap!();
                    }
                  : null,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: filled
                      ? PxTokens.buttonHeight - PxTokens.keycap
                      : PxTokens.buttonHeight,
                  minWidth: PxTokens.target,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PxTokens.s16,
                    vertical: PxTokens.s12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: foreground, size: 24),
                        const SizedBox(width: PxTokens.s8),
                      ],
                      Flexible(
                        child: Text(
                          uiText(context,widget.label),
                          textAlign: TextAlign.center,
                          style: PxText.label.copyWith(color: foreground),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
