import 'package:material_ui/material_ui.dart';

import '../widgets/motion.dart';
import 'tokens.dart';
import 'px_text.dart';

/// Shared V3 ocean theme, used by the legacy dictionary and signed courses.
ThemeData pupilexTheme(Brightness b) {
  final ink = PxTokens.ink(b),
      surface = PxTokens.surface(b),
      tonal = PxTokens.tonal(b),
      secondary = PxTokens.secondary(b);
  final scheme = ColorScheme.fromSeed(seedColor: PxTokens.indigo, brightness: b)
      .copyWith(
        primary: PxTokens.accent(b),
        onPrimary: PxTokens.onAccent(b),
        secondary: PxTokens.mint,
        onSecondary: PxTokens.inkLight,
        tertiary: PxTokens.sun,
        onTertiary: PxTokens.inkLight,
        error: b == Brightness.dark ? const Color(0xffffa8b1) : const Color(0xffb52e45),
        onError: b == Brightness.dark ? PxTokens.deepOcean : Colors.white,
        surface: surface,
        onSurface: ink,
        onSurfaceVariant: secondary,
        surfaceContainerHighest: tonal,
        surfaceContainer: tonal,
        surfaceContainerLow: surface,
        outline: PxTokens.outline(b),
        outlineVariant: PxTokens.outline(b),
        primaryContainer: Color.alphaBlend(
          PxTokens.accent(b).withValues(alpha: .16),
          surface,
        ),
        onPrimaryContainer: ink,
        errorContainer: PxTokens.feedback(b, false),
        onErrorContainer: ink,
      );
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(PxTokens.md),
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    fontFamily: 'Nunito',
    fontFamilyFallback: const ['Noto Sans Bengali', 'Roboto'],
    textTheme: PxText.theme(ink, secondary),
    scaffoldBackgroundColor: PxTokens.background(b),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
  return base.copyWith(
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PupilexPageTransitions(),
        TargetPlatform.iOS: PupilexPageTransitions(),
        TargetPlatform.windows: PupilexPageTransitions(),
        TargetPlatform.linux: PupilexPageTransitions(),
        TargetPlatform.macOS: PupilexPageTransitions(),
        TargetPlatform.fuchsia: PupilexPageTransitions(),
      },
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: PxTokens.background(b),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      foregroundColor: ink,
      titleTextStyle: PxText.titleM.copyWith(color: ink),
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape.copyWith(side: BorderSide(color: PxTokens.outline(b))),
    ),
    dividerTheme: DividerThemeData(color: PxTokens.outline(b)),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surface,
      showDragHandle: true,
      dragHandleSize: const Size(36, 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(PxTokens.lg)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(PxTokens.target, PxTokens.buttonHeight),
        shape: shape,
        textStyle: PxText.label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(PxTokens.target, PxTokens.target),
        shape: shape,
        textStyle: PxText.label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(PxTokens.target, PxTokens.target),
        foregroundColor: ink,
        textStyle: PxText.label,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(PxTokens.target),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PxTokens.md),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PxTokens.md),
        borderSide: BorderSide(color: PxTokens.accent(b), width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PxTokens.md),
        borderSide: BorderSide(color: PxTokens.outline(b)),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: PxTokens.accent(b),
      linearTrackColor: tonal,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: PxTokens.navHeight,
      backgroundColor: surface,
      indicatorColor: PxTokens.accent(b),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 26,
          color: states.contains(WidgetState.selected)
              ? PxTokens.onAccent(b)
              : secondary,
        ),
      ),
    ),
  );
}
