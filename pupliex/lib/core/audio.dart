import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../v3/multilingual/language_rules.dart' show matchingVoiceLocale;
import 'progress_store.dart';
import 'ui_feedback.dart';

/// Serializes platform calls; newest pronunciation wins. Missing voices are
/// recoverable rather than permanently disabling audio.
class Speaker {
  final ProgressStore store;
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;
  final ValueNotifier<bool> _availability = ValueNotifier(true);
  ValueListenable<bool> get availability => _availability;
  bool get available => _availability.value;
  set available(bool value) => _availability.value = value;
  int _generation = 0;
  Future<void> _tail = Future.value();
  static const _platformTimeout = Duration(seconds: 4);
  static double learningRate(double rate, {bool slow = false}) =>
      (slow ? rate * .65 : rate)
          .clamp(.1, ProgressStore.maxSpeechRate)
          .toDouble();
  Speaker(this.store);
  Future<void> _enqueue(Future<void> Function() action) {
    final next = _tail.then((_) => action());
    _tail = next.catchError((Object _) {});
    return next;
  }

  Future<void> _initialize() async {
    try {
      if (await _tts.setLanguage('en-US').timeout(_platformTimeout) != 1) {
        throw StateError('English voice unavailable');
      }
      await _tts
          .setSpeechRate(learningRate(store.ttsRate))
          .timeout(_platformTimeout);
      await _tts.setPitch(store.ttsPitch).timeout(_platformTimeout);
      await _tts.setVolume(1.0).timeout(_platformTimeout);
      available = true;
      _ready = true;
    } catch (_) {
      available = false;
      _ready = false;
    }
  }

  Future<void> init() => _enqueue(_initialize);
  Future<void> say(String text, {bool slow = false}) {
    final ticket = ++_generation;
    if (text.trim().isEmpty) return stop();
    return _enqueue(() async {
      if (ticket != _generation) return;
      try {
        if (!_ready) await _initialize();
        if (!available || ticket != _generation) return;
        await _tts.stop().timeout(_platformTimeout);
        if (ticket != _generation) return;
        await _tts
            .setSpeechRate(learningRate(store.ttsRate, slow: slow))
            .timeout(_platformTimeout);
        if (ticket != _generation) return;
        await _tts.setPitch(store.ttsPitch).timeout(_platformTimeout);
        if (ticket != _generation) return;
        if (await _tts.speak(text).timeout(_platformTimeout) != 1) {
          throw StateError('Speech unavailable');
        }
      } catch (_) {
        if (ticket == _generation) {
          available = false;
          _ready = false;
        }
      }
    });
  }

  /// English availability says nothing about another installed locale.
  Future<bool> hasStudyVoice(String language) async {
    if (language == 'en') return available;
    try {
      final languages = await _tts.getLanguages.timeout(_platformTimeout);
      return languages is List &&
          matchingVoiceLocale(language, languages.whereType<String>()) != null;
    } catch (_) {
      return false;
    }
  }

  /// Use the same serialized engine as English, and explicitly restore
  /// English on its next request, even after a failed foreign voice change.
  Future<bool> sayTranslation(
    String text,
    String language, {
    bool slow = false,
  }) async {
    if (!const {'bn', 'es'}.contains(language) || text.trim().isEmpty) {
      return false;
    }
    final ticket = ++_generation;
    var played = false;
    await _enqueue(() async {
      if (ticket != _generation) return;
      try {
        await _tts.stop().timeout(_platformTimeout);
        final languages = await _tts.getLanguages.timeout(_platformTimeout);
        if (languages is! List || ticket != _generation) return;
        final locale = matchingVoiceLocale(
          language,
          languages.whereType<String>(),
        );
        if (locale == null) return;
        _ready = false;
        if (await _tts
                .setLanguage(locale.replaceAll('_', '-'))
                .timeout(_platformTimeout) !=
            1) {
          return;
        }
        if (ticket != _generation) return;
        await _tts
            .setSpeechRate(learningRate(store.ttsRate, slow: slow))
            .timeout(_platformTimeout);
        await _tts.setPitch(store.ttsPitch).timeout(_platformTimeout);
        await _tts.setVolume(1.0).timeout(_platformTimeout);
        if (ticket == _generation) {
          played = await _tts.speak(text).timeout(_platformTimeout) == 1;
        }
      } catch (_) {
        _ready = false;
      }
    });
    // A superseded request should not show a missing-voice error.
    return played || ticket != _generation;
  }

  Future<void> stop() {
    ++_generation;
    return _enqueue(() async {
      try {
        await _tts.stop().timeout(_platformTimeout);
      } catch (_) {}
    });
  }

  void tap() {
    if (store.haptics) {
      unawaited(HapticFeedback.selectionClick().catchError((Object _) {}));
    }
  }

  void good() {
    if (store.haptics) {
      unawaited(HapticFeedback.lightImpact().catchError((Object _) {}));
    }
    unawaited(UiFeedback.play(UiCue.correct, enabled: store.soundEffects));
  }

  void bad() {
    if (store.haptics) {
      unawaited(HapticFeedback.heavyImpact().catchError((Object _) {}));
    }
    unawaited(UiFeedback.play(UiCue.retry, enabled: store.soundEffects));
  }

  void celebrate() {
    if (store.haptics) {
      unawaited(HapticFeedback.mediumImpact().catchError((Object _) {}));
    }
  }
}
