import 'language_rules.dart';

abstract interface class LocaleVoice {
  Future<List<String>> locales();
  Future<bool> configure(String locale);
  Future<bool> speak(String text, {required bool slow});
  Future<void> stop();
}

/// Serializes locale changes; no fallback to an unrelated language.
final class CourseSpeech {
  final LocaleVoice voice;
  CourseSpeech(this.voice);
  int _generation = 0;
  Future<void> _tail = Future.value();

  Future<bool> say(String text, String locale, {bool slow = false}) {
    final ticket = ++_generation;
    final work = _tail.then((_) async {
      if (ticket != _generation) return false;
      try {
        await voice.stop();
        if (ticket != _generation || text.trim().isEmpty) return false;
        final match = matchingVoiceLocale(locale, await voice.locales());
        if (ticket != _generation || match == null) return false;
        if (!await voice.configure(match) || ticket != _generation) return false;
        final result = await voice.speak(text, slow: slow);
        return result && ticket == _generation;
      } catch (_) {
        return false;
      }
    });
    _tail = work.then<void>((_) {});
    return work;
  }

  Future<void> stop() {
    ++_generation;
    final work = _tail.then((_) async {
      try { await voice.stop(); } catch (_) {}
    });
    _tail = work;
    return work;
  }
}
