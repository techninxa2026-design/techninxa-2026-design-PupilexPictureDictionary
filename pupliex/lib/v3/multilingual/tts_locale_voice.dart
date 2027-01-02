import 'package:flutter_tts/flutter_tts.dart';
import '../../core/audio.dart';
import '../../core/progress_store.dart';
import 'course_speech.dart';

final class TtsLocaleVoice implements LocaleVoice {
  final ProgressStore? store;
  final FlutterTts tts;
  TtsLocaleVoice(this.store, {FlutterTts? tts}) : tts = tts ?? FlutterTts();
  static const timeout = Duration(seconds: 4);

  @override
  Future<List<String>> locales() async {
    final values = await tts.getLanguages.timeout(timeout);
    return values is List ? values.whereType<String>().toList() : [];
  }
  @override
  Future<bool> configure(String locale) async =>
      await tts.setLanguage(locale.replaceAll('_','-')).timeout(timeout) == 1;
  @override
  Future<bool> speak(String text, {required bool slow}) async {
    await tts.setSpeechRate(Speaker.learningRate(store?.ttsRate ?? ProgressStore.defaultSpeechRate, slow: slow)).timeout(timeout);
    await tts.setPitch(store?.ttsPitch ?? 1.0).timeout(timeout);
    await tts.setVolume(1.0).timeout(timeout);
    return await tts.speak(text).timeout(timeout) == 1;
  }
  @override
  Future<void> stop() async { await tts.stop().timeout(timeout); }
}
