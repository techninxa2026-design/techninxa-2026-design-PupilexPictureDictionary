import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'progress_store.dart';

class Speaker {
  final ProgressStore store;
  final FlutterTts _tts=FlutterTts();
  bool _ready=false;
  bool available=true;
  Speaker(this.store);
  Future<void> init() async {
    try {
      final language=await _tts.setLanguage('en-US');
      if(language!=1)throw StateError('English voice unavailable');
      await _tts.setSpeechRate(store.ttsRate);
      await _tts.setPitch(store.ttsPitch);
      await _tts.setVolume(1.0);
      available=true;_ready=true;
    }catch(_){available=false;_ready=false;}
  }
  Future<void> say(String text,{bool slow=false}) async {
    try {
      if(!_ready)await init();
      if(!available)return;
      await _tts.stop();
      await _tts.setSpeechRate(slow?(store.ttsRate*.6).clamp(.1,1.0).toDouble():store.ttsRate);
      await _tts.setPitch(store.ttsPitch);
      if(await _tts.speak(text)!=1)throw StateError('Speech unavailable');
    }catch(_){available=false;_ready=false;}
  }
  Future<void> stop()async{try{await _tts.stop();}catch(_){}}
  void tap(){if(store.haptics)HapticFeedback.selectionClick();}
  void good(){if(store.haptics)HapticFeedback.lightImpact();}
  void bad(){if(store.haptics)HapticFeedback.heavyImpact();}
  void celebrate(){if(store.haptics)HapticFeedback.mediumImpact();}
}
