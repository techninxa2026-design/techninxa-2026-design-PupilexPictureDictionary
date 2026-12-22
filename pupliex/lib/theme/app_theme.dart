import 'package:material_ui/material_ui.dart';

import '../widgets/motion.dart';
import 'tokens.dart';
import 'px_text.dart';

/// New theme, deliberately isolated until the shell is migrated in phase B.
ThemeData pupilexTheme(Brightness b) {
  final ink = PxTokens.ink(b),
      surface = PxTokens.surface(b),
      tonal = PxTokens.tonal(b),
      secondary = PxTokens.secondary(b);
  final scheme = ColorScheme.fromSeed(seedColor: PxTokens.indigo, brightness: b)
      .copyWith(
        primary: PxTokens.indigo,
        onPrimary: Colors.white,
        secondary: PxTokens.mint,
        onSecondary: PxTokens.inkLight,
        tertiary: PxTokens.sun,
        onTertiary: PxTokens.inkLight,
        error: PxTokens.wrong,
        onError: PxTokens.inkLight,
        surface: surface,
        onSurface: ink,
        onSurfaceVariant: secondary,
        surfaceContainerHighest: tonal,
        surfaceContainer: tonal,
        surfaceContainerLow: surface,
        outline: PxTokens.outline(b),
        outlineVariant: PxTokens.outline(b),
        primaryContainer: Color.alphaBlend(
          PxTokens.indigo.withValues(alpha: .16),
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
      titleTextStyle: PxText.titleL.copyWith(color: ink),
    ),
    cardTheme: CardThemeData(
      color: tonal,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape,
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
      fillColor: tonal,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PxTokens.md),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(PxTokens.md),
        borderSide: BorderSide(color: PxTokens.outline(b)),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: PxTokens.indigo,
      linearTrackColor: tonal,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: PxTokens.navHeight,
      backgroundColor: surface,
      indicatorColor: PxTokens.indigo,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 26,
          color: states.contains(WidgetState.selected)
              ? Colors.white
              : secondary,
        ),
      ),
    ),
  );
}
