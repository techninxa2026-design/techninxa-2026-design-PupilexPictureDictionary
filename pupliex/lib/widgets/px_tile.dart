import '../l10n/ui_text.dart';
import 'package:material_ui/material_ui.dart';

import '../core/ui_feedback.dart';
import '../theme/tokens.dart';
import '../theme/haptic_prefs.dart';
import '../theme/px_text.dart';

class PxTile extends StatefulWidget {
  final Widget child;
  final Widget? illustration;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final String? semanticLabel;
  const PxTile({
    super.key,
    required this.child,
    this.illustration,
    this.gradient,
    this.onTap,
    this.semanticLabel,
  });
  @override
  State<PxTile> createState() => _PxTileState();
}

class _PxTileState extends State<PxTile> {
  bool pressed = false;
  @override
  void didUpdateWidget(covariant PxTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null) pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(PxTokens.lg);
    final b = Theme.of(context).brightness;
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: widget.gradient == null ? PxTokens.tonal(b) : null,
        gradient: widget.gradient,
        borderRadius: radius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(PxTokens.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.illustration != null) ...[
              widget.illustration!,
              const SizedBox(height: PxTokens.s12),
            ],
            widget.child,
          ],
        ),
      ),
    );
    if (widget.onTap == null) return content;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: pressed && !MediaQuery.disableAnimationsOf(context)
            ? PxTokens.tileScale
            : 1,
        duration: PxTokens.motion(context, PxTokens.micro),
        curve: pressed ? Curves.easeOutCubic : PxTokens.releaseSpring,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            enableFeedback: false,
            onTap: HapticPrefs.action(
              context,
              UiFeedback.action(context, widget.onTap),
            ),
            onHighlightChanged: (v) {
              if (mounted) setState(() => pressed = v);
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: PxTokens.target,
                minHeight: PxTokens.target,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// A non-interactive 32 dp tonal label. For interactive chips use a 48 dp target.
class PxPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? accent;
  const PxPill({super.key, required this.label, this.icon, this.accent});
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(
        horizontal: PxTokens.s12,
        vertical: PxTokens.s4,
      ),
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          (accent ?? PxTokens.indigo).withValues(alpha: .14),
          PxTokens.surface(b),
        ),
        borderRadius: BorderRadius.circular(PxTokens.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: PxTokens.ink(b)),
            const SizedBox(width: PxTokens.s4),
          ],
          Flexible(
            child: Text(
              uiText(context,label),
              style: PxText.label.copyWith(color: PxTokens.ink(b)),
            ),
          ),
        ],
      ),
    );
  }
}

class PxChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final IconData? icon;
  const PxChip({
    super.key,
    required this.label,
    required this.selected,
    this.onSelected,
    this.icon,
  });
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Semantics(
      selected: selected,
      child: FilterChip(
        label: Text(
          uiText(context,label),
          style: PxText.label.copyWith(color: PxTokens.ink(b)),
        ),
        avatar: icon == null
            ? null
            : Icon(icon, size: 18, color: PxTokens.ink(b)),
        selected: selected,
        onSelected: onSelected == null
            ? null
            : (v) {
                HapticPrefs.play(context, PxHaptic.selection);
                onSelected!(v);
              },
        showCheckmark: true,
        checkmarkColor: PxTokens.ink(b),
        backgroundColor: PxTokens.tonal(b),
        selectedColor: Color.alphaBlend(
          PxTokens.indigo.withValues(alpha: .16),
          PxTokens.surface(b),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PxTokens.pill),
        ),
        side: BorderSide(
          color: selected ? PxTokens.indigo : Colors.transparent,
        ),
        materialTapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
        padding: const EdgeInsets.symmetric(
          horizontal: PxTokens.s8,
          vertical: PxTokens.s4,
        ),
      ),
    );
  }
}
