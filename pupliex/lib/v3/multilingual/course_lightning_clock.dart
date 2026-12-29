/// Monotonic active-answer clock. Loading a reviewed asset or saving feedback
/// does not consume the learner's 60-second answering window.
final class CourseLightningClock {
  final Duration limit;
  late Duration _left = limit;
  Duration? _startedAt;
  CourseLightningClock({this.limit = const Duration(seconds: 60)})
    : assert(limit > Duration.zero);

  bool get running => _startedAt != null;
  Duration remaining(Duration now) {
    final start = _startedAt;
    if (start == null) return _left;
    final elapsed = now > start ? now - start : Duration.zero;
    return elapsed >= _left ? Duration.zero : _left - elapsed;
  }

  void resume(Duration now) {
    if (!running && _left > Duration.zero) _startedAt = now;
  }

  void pause(Duration now) {
    _left = remaining(now);
    _startedAt = null;
  }
}
