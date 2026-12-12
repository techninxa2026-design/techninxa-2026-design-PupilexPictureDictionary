import 'dart:async';

import '../../screens/speak_screen.dart' show SpeechRecognition;
import 'language_rules.dart';

/// A microphone attempt returns recognized text only, not a pronunciation
/// score. Partial, absent, timed-out and cancelled results never earn credit.
final class CourseRecognition {
  final SpeechRecognition device;
  final Duration timeout;
  CourseRecognition(this.device,{this.timeout=const Duration(seconds:12)});
  int _generation=0;
  Completer<String?>? _pending;

  Future<String?> recognize(String locale) async {
    if(_pending!=null) return null;
    final ticket=++_generation;
    final pending=Completer<String?>();
    _pending=pending;
    void finish(String? text) {
      if(ticket==_generation&&!pending.isCompleted) pending.complete(text);
    }
    try {
      final ok=await device.initialize((_)=>finish(null)).timeout(const Duration(seconds:15));
      if(!ok||ticket!=_generation||pending.isCompleted) return null;
      final selected=matchingVoiceLocale(locale,await device.locales().timeout(const Duration(seconds:5)));
      if(selected==null||ticket!=_generation||pending.isCompleted) return null;
      await device.listen(selected,onLevel:(_){},onResult:(text,finalResult){
        if(finalResult) finish(answerKey(text).isEmpty?null:text);
      }).timeout(timeout);
      return await pending.future.timeout(timeout,onTimeout:()=>null);
    } catch (_) {
      return null;
    } finally {
      if(ticket==_generation) {
        ++_generation;
        try { await device.cancel().timeout(const Duration(seconds:3)); } catch (_) {}
      }
      if(identical(_pending,pending)) _pending=null;
    }
  }

  Future<void> cancel() async {
    ++_generation;
    final pending=_pending;
    if(pending!=null&&!pending.isCompleted) pending.complete(null);
    try { await device.cancel().timeout(const Duration(seconds:3)); } catch (_) {}
  }
}
