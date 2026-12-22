import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Use only for small floating navigation and artwork overlays.
class GlassBar extends StatelessWidget {
  final Widget child;
  final bool blur;
  final EdgeInsetsGeometry padding;
  final double radius;
  const GlassBar({
    super.key,
    required this.child,
    this.blur = true,
    this.padding = const EdgeInsets.all(PxTokens.s8),
    this.radius = PxTokens.pill,
  });
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final useBlur =
        blur &&
        !MediaQuery.highContrastOf(context) &&
        !MediaQuery.disableAnimationsOf(context);
    final corners = BorderRadius.circular(radius);
    final surface = PxTokens.surface(b);
    final content = DecoratedBox(
      decoration: BoxDecoration(
        color: surface.withValues(alpha: useBlur ? PxTokens.glassAlpha : 1),
        borderRadius: corners,
        border: Border.all(color: PxTokens.outline(b)),
      ),
      child: Padding(padding: padding, child: child),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: PxTokens.elevation(b, 2),
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: useBlur
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: PxTokens.blurSigma,
                  sigmaY: PxTokens.blurSigma,
                ),
                child: content,
              )
            : content,
      ),
    );
  }
}
