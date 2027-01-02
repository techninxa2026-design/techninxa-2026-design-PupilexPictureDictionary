import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/widgets/ui_emoji.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all existing avatars and achievements have decodable local artwork', () async {
    expect(UiEmoji.avatarLabels.length, 12);
    final values = [...UiEmoji.avatarLabels.keys, ...badgeDefs.map((b) => b.emoji)];
    expect(values.length, 25);
    for (final value in values) {
      final path = UiEmoji.assetFor(value);
      expect(path, isNotNull, reason: value);
      final data = await rootBundle.load(path!);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(
        data.offsetInBytes, data.lengthInBytes,
      ));
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThan(0));
      expect(frame.image.height, greaterThan(0));
      frame.image.dispose();
      codec.dispose();
    }
  });

  testWidgets('unknown legacy avatar has deterministic non-text fallback', (tester) async {
    expect(UiEmoji.assetFor('../bad'), isNull);
    await tester.pumpWidget(const MaterialApp(home: UiEmoji('unknown', size: 24)));
    expect(find.byIcon(Icons.account_circle_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
