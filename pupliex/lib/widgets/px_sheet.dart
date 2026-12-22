import '../l10n/ui_text.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../theme/motion_prefs.dart';

/// A scrollable sheet whose contents share the draggable scroll controller.
class PxSheet extends StatelessWidget {
  final Widget Function(BuildContext, ScrollController) builder;
  final double initialSize;
  final DraggableScrollableController? controller;
  final bool expand, wrapSurface;
  const PxSheet({
    super.key,
    required this.builder,
    this.initialSize = .42,
    this.controller,
    this.expand = false,
    this.wrapSurface = true,
  });
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget Function(BuildContext, ScrollController) builder,
    double initialSize = .42,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: .40),
      showDragHandle: false,
      enableDrag: false,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: Duration(milliseconds: 280),
              reverseDuration: PxTokens.short,
            ),
      builder: (context) => PxSheet(builder: builder, initialSize: initialSize),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: controller,
      initialChildSize: initialSize.clamp(.18, .9).toDouble(),
      minChildSize: .18,
      maxChildSize: .9,
      snap: !MediaQuery.disableAnimationsOf(context),
      snapSizes: const [.42],
      snapAnimationDuration: MediaQuery.disableAnimationsOf(context)
          ? null
          : const Duration(milliseconds: 280),
      expand: expand,
      shouldCloseOnMinExtent: wrapSurface,
      builder: (context, controller) => !wrapSurface
          ? builder(context, controller)
          : Material(
              color: PxTokens.surface(Theme.of(context).brightness),
              clipBehavior: Clip.antiAlias,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(PxTokens.lg),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: PxTokens.s12,
                      ),
                      child: Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: PxTokens.secondary(
                              Theme.of(context).brightness,
                            ),
                            borderRadius: BorderRadius.circular(PxTokens.pill),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: builder(context, controller)),
                  ],
                ),
              ),
            ),
    );
  }
}

/// One transient, accessible overlay per route overlay. Repeated messages
/// replace the previous one; timers belong to the overlay widget.
abstract final class PxToast {
  static final _entries = <OverlayState, OverlayEntry>{};
  static void show(
    BuildContext context,
    String message, {
    IconData icon = Icons.info_outline_rounded,
  }) {
    final overlay = Overlay.maybeOf(context);
    final media = MediaQuery.maybeOf(context);
    if (overlay == null) return;
    final previous = _entries.remove(overlay);
    if (previous != null) {
      previous.remove();
      previous.dispose();
    }
    late final OverlayEntry entry;
    void dismiss() {
      if (!identical(_entries[overlay], entry)) return;
      _entries.remove(overlay);
      entry.remove();
      entry.dispose();
    }

    final banner = _ToastBanner(
      message: uiText(context,message),
      icon: icon,
      onDismiss: dismiss,
      onDispose: () {
        if (identical(_entries[overlay], entry)) _entries.remove(overlay);
      },
    );
    final themed = InheritedTheme.captureAll(context, banner);
    entry = OverlayEntry(
      builder: (_) =>
          media == null ? themed : MediaQuery(data: media, child: themed),
    );
    _entries[overlay] = entry;
    overlay.insert(entry);
  }
}

class _ToastBanner extends StatefulWidget {
  final String message;
  final IconData icon;
  final VoidCallback onDismiss, onDispose;
  const _ToastBanner({
    required this.message,
    required this.icon,
    required this.onDismiss,
    required this.onDispose,
  });
  @override
  State<_ToastBanner> createState() => _ToastBannerState();
}

class _ToastBannerState extends State<_ToastBanner> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(seconds: 2), widget.onDismiss);
  }

  @override
  void dispose() {
    timer?.cancel();
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Positioned(
      top: MediaQuery.paddingOf(context).top + PxTokens.s8,
      left: PxTokens.s16,
      right: PxTokens.s16,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PxTokens.column),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: MotionPrefs.fade(context, PxTokens.standard),
            curve: reduced ? Curves.linear : MotionPrefs.sheetCurve,
            builder: (context, v, child) => reduced
                ? Opacity(opacity: v.clamp(0.0, 1.0).toDouble(), child: child)
                : Transform.translate(
                    offset: Offset(0, -24 * (1 - v)),
                    child: child,
                  ),
            child: Semantics(
              liveRegion: true,
              child: Material(
                color: PxTokens.surface(b),
                elevation: 2,
                borderRadius: BorderRadius.circular(PxTokens.pill),
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: PxTokens.s16,
                    right: PxTokens.s4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, color: PxTokens.ink(b)),
                      const SizedBox(width: PxTokens.s8),
                      Flexible(
                        child: Text(
                          widget.message,
                          style: PxText.bodyM.copyWith(color: PxTokens.ink(b)),
                        ),
                      ),
                      IconButton(
                        tooltip: uiText(context,'Dismiss notification'),
                        onPressed: widget.onDismiss,
                        icon: const Icon(Icons.close_rounded),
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
