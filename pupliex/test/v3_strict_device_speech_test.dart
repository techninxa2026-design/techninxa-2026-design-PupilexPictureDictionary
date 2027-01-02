import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/screens/speak_screen.dart' show DeviceSpeechRecognition;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('pupilex/local_speech');
  final calls = <MethodCall>[];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    calls.clear();
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('Unsupported local recognition fails closed without attempting default recognizer', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' => false,
        'locales' => <String>[],
        _ => throw StateError('Unexpected method'),
      };
    });
    final speech = DeviceSpeechRecognition();
    expect(await speech.initialize((_) {}), isFalse);
    expect(calls.map((c) => c.method), ['initialize']);
    expect(await speech.locales(), isEmpty);
  });
  test('Strict Android method channel accepts only matching active-attempt callbacks', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'initialize' => true,
        'locales' => ['en_US', 'bn_BD', 'es_ES'],
        'listen' => true,
        'cancel' => true,
        _ => throw StateError('Unexpected method'),
      };
    });
    final recognition = DeviceSpeechRecognition();
    final heard = <String>[], errors = <String>[];
    expect(await recognition.initialize(errors.add), isTrue);
    expect(await recognition.locales(), contains('bn_BD'));
    await recognition.listen(
      'bn_BD',
      onLevel: (_) {},
      onResult: (text, finalResult) {
        if (finalResult) heard.add(text);
      },
    );
    final first = (calls.last.arguments as Map)['attempt'] as int;
    Future<void> event(int id, String text) async {
      await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('event', {'attempt': id, 'kind': 'final', 'value': text}),
        ),
        (_) {},
      );
    }

    await recognition.cancel();
    await recognition.listen(
      'es_ES',
      onLevel: (_) {},
      onResult: (text, finalResult) {
        if (finalResult) heard.add(text);
      },
    );
    final second = (calls.last.arguments as Map)['attempt'] as int;
    expect(second, isNot(first));
    await event(first, 'stale');
    await event(second, 'hola');
    expect(heard, ['hola']);
    expect(errors, isEmpty);
    await recognition.cancel();
  });
  test('Cancellation during a superseded native stop never starts a fresh microphone', () async {
    final stopped = Completer<void>();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'cancel') {
        await stopped.future;
        return null;
      }
      return switch (call.method) {
        'initialize' => true,
        'locales' => ['en_US'],
        'listen' => true,
        _ => null,
      };
    });
    final rec = DeviceSpeechRecognition();
    expect(await rec.initialize((_) {}), isTrue);
    await rec.listen('en_US', onLevel: (_) {}, onResult: (_, _) {});
    final pending = rec.listen('en_US', onLevel: (_) {}, onResult: (_, _) {});
    // The second listen waits for cancellation of the first native attempt.
    await Future<void>.delayed(Duration.zero);
    expect(calls.last.method, 'cancel');
    await rec.cancel();
    stopped.complete();
    await pending;
    expect(calls.where((c) => c.method == 'listen'), hasLength(1));
  });
  test('Native Android source and dependencies exclude default recognizer fallback', () {
    final bridge = File(
      'android/app/src/main/java/com/cytech/pupliex/LocalSpeechBridge.java',
    ).readAsStringSync();
    expect(bridge, contains('SpeechRecognizer.createOnDeviceSpeechRecognizer'));
    expect(bridge, contains('SpeechRecognizer.isOnDeviceRecognitionAvailable'));
    expect(bridge, contains('getInstalledOnDeviceLanguages'));
    expect(bridge, contains('Build.VERSION_CODES.S'));
    expect(bridge, isNot(contains(RegExp(r'\bcreateSpeechRecognizer\s*\('))));
    expect(
      File('pubspec.yaml').readAsStringSync(),
      isNot(contains('speech_to_text:')),
    );
  });
}
