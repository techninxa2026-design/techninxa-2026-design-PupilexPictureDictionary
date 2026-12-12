import 'package:pupliex/core/audio.dart';

class WorldVoice extends Speaker {
  WorldVoice(super.store);
  final spoken = <String>[];
  @override
  Future<void> say(String text, {bool slow = false}) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
  @override
  void tap() {}
  @override
  void good() {}
  @override
  void bad() {}
  @override
  void celebrate() {}
}

