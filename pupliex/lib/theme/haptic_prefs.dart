import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import 'motion_prefs.dart';

/// Presentation-only feedback. Motion and haptics are independent preferences.
/// Platform failures must never interrupt the user's action.
enum PxHaptic { selection, light, medium, heavy }

abstract final class HapticPrefs {
  static void play(BuildContext context, PxHaptic cue, {bool? enabled}) {
    if (!(enabled ?? context.read<ProgressStore?>()?.haptics ?? true) ||
        !MotionPrefs.visible(context)) {
      return;
    }
    final result = switch (cue) {
      PxHaptic.selection => HapticFeedback.selectionClick(),
      PxHaptic.light => HapticFeedback.lightImpact(),
      PxHaptic.medium => HapticFeedback.mediumImpact(),
      PxHaptic.heavy => HapticFeedback.heavyImpact(),
    };
    unawaited(result.catchError((Object _) {}));
  }

  static VoidCallback? action(BuildContext context, VoidCallback? callback) {
    if (callback == null) return null;
    return () {
      play(context, PxHaptic.selection);
      callback();
    };
  }
}
