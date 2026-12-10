import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'progress_store.dart';

/// Serializes platform calls; newest pronunciation wins. Missing voices are
/// recoverable rather than permanently disabling audio.
class Speaker {
  final ProgressStore store;
  final FlutterTts _tts=FlutterTts();
  bool _ready=false;
  bool available=true;
  int _generation=0;
  Future<void> _tail=Future.value();
  Speaker(this.store);
  Future<void> _enqueue(Future<void> Function() action){
    final next=_tail.then((_)=>action());
    _tail=next.catchError((Object _){});
    return next;
  }
  Future<void> _initialize() async {
    try {
      if(await _tts.setLanguage('en-US')!=1)throw StateError('English voice unavailable');
      await _tts.setSpeechRate(store.ttsRate);
      await _tts.setPitch(store.ttsPitch);
      await _tts.setVolume(1.0);
      available=true;_ready=true;
    }catch(_){available=false;_ready=false;}
  }
  Future<void> init()=>_enqueue(_initialize);
  Future<void> say(String text,{bool slow=false}){
    final ticket=++_generation;
    if(text.trim().isEmpty)return stop();
    return _enqueue(()async{
      if(ticket!=_generation)return;
      try{
        if(!_ready)await _initialize();
        if(!available||ticket!=_generation)return;
        await _tts.stop();
        await _tts.setSpeechRate(slow?(store.ttsRate*.6).clamp(.1,1.0).toDouble():store.ttsRate);
        await _tts.setPitch(store.ttsPitch);
        if(ticket!=_generation)return;
        if(await _tts.speak(text)!=1)throw StateError('Speech unavailable');
      }catch(_){available=false;_ready=false;}
    });
  }
  Future<void> stop(){
    ++_generation;
    return _enqueue(()async{try{await _tts.stop();}catch(_){}});
  }
  void tap(){if(store.haptics)unawaited(HapticFeedback.selectionClick());}
  void good(){if(store.haptics)unawaited(HapticFeedback.lightImpact());}
  void bad(){if(store.haptics)unawaited(HapticFeedback.heavyImpact());}
  void celebrate(){if(store.haptics)unawaited(HapticFeedback.mediumImpact());}
}
