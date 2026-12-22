import 'dart:async';

import '../../screens/speak_screen.dart' show SpeechRecognition;
import 'language_rules.dart';

final class _RecognitionAttempt {
  final result = Completer<String?>();
  Future<void>? cleanup;

  void complete(String? value) {
    if (!result.isCompleted) result.complete(value);
  }
}

/// Recognition returns final text, never a pronunciation score. Cancellation
/// races every platform wait; late callbacks from an old attempt are ignored.
final class CourseRecognition {
  final SpeechRecognition device;
  final Duration timeout;
  final Duration initializationTimeout;
  CourseRecognition(
    this.device, {
    this.timeout = const Duration(seconds: 12),
    this.initializationTimeout = const Duration(seconds: 15),
  });

  _RecognitionAttempt? _active;

  Future<T?> _untilDone<T>(
    Future<T> operation,
    _RecognitionAttempt attempt,
    Duration limit,
  ) =>
      Future.any<T?>([
        operation,
        attempt.result.future.then<T?>((_) => null),
      ]).timeout(limit);

  bool _isCurrent(_RecognitionAttempt attempt) =>
      identical(_active, attempt) && !attempt.result.isCompleted;

  Future<void> _stop(_RecognitionAttempt attempt) =>
      attempt.cleanup ??= () async {
        try {
          await device.cancel().timeout(const Duration(seconds: 3));
        } catch (_) {
          // Platform failure must not prevent text-based learning.
        } finally {
          if (identical(_active, attempt)) _active = null;
        }
      }();

  Future<String?> recognize(String locale) async {
    if (_active != null) return null;
    final attempt = _RecognitionAttempt();
    _active = attempt;
    try {
      final ok = await _untilDone(
        device.initialize((_) {
          if (_isCurrent(attempt)) attempt.complete(null);
        }),
        attempt,
        initializationTimeout,
      );
      if (ok != true || !_isCurrent(attempt)) return null;
      final locales = await _untilDone(
        device.locales(),
        attempt,
        const Duration(seconds: 5),
      );
      if (locales == null || !_isCurrent(attempt)) return null;
      final selected = matchingVoiceLocale(locale, locales);
      if (selected == null) return null;
      // Start and final result share one bounded recognition window.
      final listen = device.listen(
        selected,
        onLevel: (_) {},
        onResult: (text, finalResult) {
          if (finalResult && _isCurrent(attempt)) {
            attempt.complete(answerKey(text).isEmpty ? null : text);
          }
        },
      );
      final elapsed = Stopwatch()..start();
      await _untilDone(listen.then((_) => true), attempt, timeout);
      final remaining = timeout - elapsed.elapsed;
      if (attempt.result.isCompleted) return await attempt.result.future;
      if (remaining <= Duration.zero) return null;
      return await attempt.result.future.timeout(
        remaining,
        onTimeout: () => null,
      );
    } catch (_) {
      return null;
    } finally {
      attempt.complete(null);
      await _stop(attempt);
    }
  }

  Future<void> cancel() async {
    final attempt = _active;
    if (attempt == null) return;
    attempt.complete(null);
    await _stop(attempt);
  }
}
