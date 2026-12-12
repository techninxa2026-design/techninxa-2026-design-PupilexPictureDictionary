import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';

class FakeVoice implements LocaleVoice {
  final calls = <String>[];
  bool allow = true;
  @override
  Future<List<String>> locales() async => ['en-US','bn-BD','es-ES'];
  @override
  Future<bool> configure(String locale) async { calls.add('locale:$locale'); return allow; }
  @override
  Future<bool> speak(String text, {required bool slow}) async { calls.add('say:$text:$slow'); return true; }
  @override
  Future<void> stop() async { calls.add('stop'); }
}
void main() {
  test('speech uses selected language and fails closed', () async {
    final voice = FakeVoice(), service = CourseSpeech(voice);
    expect(await service.say('আপেল','bn',slow:true),isTrue);
    expect(await service.say('manzana','es'),isTrue);
    expect(await service.say('apple','en'),isTrue);
    expect(voice.calls,containsAllInOrder(['locale:bn-BD','say:আপেল:true','locale:es-ES','say:manzana:false','locale:en-US','say:apple:false']));
    expect(await service.say('مرحبا','ar'),isFalse);
    voice.allow = false;
    expect(await service.say('আপেল','bn'),isFalse);
    expect(voice.calls.where((x)=>x.startsWith('say:')),hasLength(3));
  });
  test('superseded requests never pronounce stale words', () async {
    final voice = FakeVoice(), service = CourseSpeech(voice);
    final a = service.say('apple','en'), b = service.say('আপেল','bn');
    expect(await a,isFalse);
    expect(await b,isTrue);
    expect(voice.calls,isNot(contains('say:apple:false')));
    await service.stop();
  });
}
