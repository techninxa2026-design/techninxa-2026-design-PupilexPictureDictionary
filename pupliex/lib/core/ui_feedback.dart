import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'progress_store.dart';

/// Offline, short and optional feedback. It never blocks a learning operation
/// or queues behind text-to-speech. Native feedback is a safe fallback.
enum UiCue { tap, correct, retry }

class UiFeedback {
  static const channel = MethodChannel('pupilex/ui_feedback');
  static Future<void> play(UiCue cue, {required bool enabled}) async {
    if (!enabled) return;
    try {
      final played = await channel.invokeMethod<bool>('play', cue.name);
      if (played == true) return;
    } catch (_) {}
    if (cue == UiCue.tap) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  static void tap(BuildContext context) {
    final store = context.read<ProgressStore?>();
    unawaited(play(UiCue.tap, enabled: store?.soundEffects ?? true));
  }

  static VoidCallback? action(BuildContext context, VoidCallback? callback) {
    if (callback == null) return null;
    return () {
      tap(context);
      callback();
    };
  }
}
