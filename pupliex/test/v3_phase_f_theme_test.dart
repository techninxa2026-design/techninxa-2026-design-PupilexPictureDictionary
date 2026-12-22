import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/theme/tokens.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('Ocean theme uses accessible text pairs: ${brightness.name}', () {
      final scheme = pupilexTheme(brightness).colorScheme;
      for (final pair in [
        (scheme.onPrimary, scheme.primary),
        (scheme.onSecondary, scheme.secondary),
        (scheme.onTertiary, scheme.tertiary),
        (scheme.onSurface, scheme.surface),
        (scheme.onSurfaceVariant, scheme.surface),
        (PxTokens.secondary(brightness), PxTokens.background(brightness)),
        (scheme.onError, scheme.error),
      ]) {
        expect(PxTokens.contrast(pair.$1, pair.$2), greaterThanOrEqualTo(4.5));
      }
      expect(PxTokens.target, greaterThanOrEqualTo(48));
      expect(PxTokens.contrast(Colors.white, PxTokens.ocean), greaterThanOrEqualTo(4.5));
    });
  }
}
