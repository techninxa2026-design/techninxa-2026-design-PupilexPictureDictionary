import 'package:material_ui/material_ui.dart';

/// Exactly seven named typography roles from section 6.2.
/// Bundled Nunito; Roboto/system fallback covers unsupported glyphs.
abstract final class PxText {
  static const display = TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: ['Noto Sans Bengali', 'Roboto'],
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation('wght', 900)],
  );
  static const titleL = TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: ['Noto Sans Bengali', 'Roboto'],
    fontSize: 24,
    height: 30 / 24,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const titleM = TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: ['Noto Sans Bengali', 'Roboto'],
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w800,
    fontVariations: [FontVariation('wght', 800)],
  );
  static const bodyL = TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: ['Noto Sans Bengali', 'Roboto'],
    fontSize: 17,
    height: 24 / 17,
    fontWeight: FontWeight.w600,
    fontVariations: [FontVariation('wght', 600)],
  );
  static const bodyM = TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: ['Noto Sans Bengali', 'Roboto'],
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation('wght', 500)],
  );
  static const label = TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: ['Noto Sans Bengali', 'Roboto'],
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
    letterSpacing: .2,
  );
  static const numeral = TextStyle(
    fontFamily: 'Nunito',
    fontFamilyFallback: ['Noto Sans Bengali', 'Roboto'],
    fontSize: 48,
    height: 52 / 48,
    fontWeight: FontWeight.w900,
    fontVariations: [FontVariation('wght', 900)],
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static TextTheme theme(Color ink, Color secondary) => const TextTheme(
    displayLarge: numeral,
    displayMedium: display,
    displaySmall: display,
    headlineLarge: display,
    headlineMedium: titleL,
    headlineSmall: titleM,
    titleLarge: titleL,
    titleMedium: titleM,
    titleSmall: bodyL,
    bodyLarge: bodyL,
    bodyMedium: bodyM,
    bodySmall: bodyM,
    labelLarge: label,
    labelMedium: label,
    labelSmall: label,
  ).apply(bodyColor: ink, displayColor: ink);
}
