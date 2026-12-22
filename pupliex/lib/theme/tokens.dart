import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import 'motion_prefs.dart';

/// V3 ocean-blue design tokens. Legacy indigo names remain source-compatible.
abstract final class PxTokens {
  static const ocean = Color(0xff087c9d), deepOcean = Color(0xff12334a);
  static const oceanOnDark = Color(0xff76d5eb);
  static const indigo = ocean, indigoDeep = deepOcean;
  static const mint = Color(0xff12c2a5),
      sun = Color(0xffffb020),
      coral = Color(0xffff6b5e);
  static const correct = Color(0xff22b573),
      wrong = Color(0xfff0455a),
      sky = Color(0xff2b8ce6);
  static const backgroundLight = Color(0xfff4f8fa),
      backgroundDark = Color(0xff101c28);
  static const surfaceLight = Color(0xffffffff),
      surfaceDark = Color(0xff182a39);
  static const tonalLight = Color(0xffe8f2f5), tonalDark = Color(0xff203746);
  static const outlineLight = Color(0xffcbdde4),
      outlineDark = Color(0xff385365);
  static const inkLight = Color(0xff12334a), inkDark = Color(0xffeff7fa);
  static const secondaryLight = Color(0xff476675),
      secondaryDark = Color(0xffb3cad4);
  static const correctLight = Color(0xffdff7ea),
      correctDark = Color(0xff12382a);
  static const wrongLight = Color(0xffffe3e7), wrongDark = Color(0xff4a1a25);
  static const double s4 = 4,
      s8 = 8,
      s12 = 12,
      s16 = 16,
      s20 = 20,
      s24 = 24,
      s32 = 32,
      s40 = 40;
  static const double sm = 12, md = 20, lg = 28, xl = 36, pill = 999;
  static const double target = 48,
      buttonHeight = 56,
      keycap = 4,
      navHeight = 64,
      navInset = 16,
      contentBottom = 96;
  static const double tablet = 600,
      column = 720,
      pressScale = .96,
      tileScale = .97,
      glassAlpha = .72,
      blurSigma = 18;
  static const micro = Duration(milliseconds: 120),
      short = Duration(milliseconds: 200),
      standard = Duration(milliseconds: 320),
      emphasized = Duration(milliseconds: 480),
      celebrate = Duration(milliseconds: 900),
      celebrateLong = Duration(milliseconds: 1200),
      stagger = Duration(milliseconds: 40),
      reduced = Duration(milliseconds: 80);
  static const springBouncy = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 20,
  );
  static const springSoft = SpringDescription(
    mass: 1,
    stiffness: 220,
    damping: 24,
  );
  static const releaseSpring = PxReleaseSpring();
  static const curveEnter = Cubic(.05, .7, .1, 1),
      curveExit = Cubic(.3, 0, .8, .15);
  static const indigoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo, indigoDeep],
  );
  static Color accent(Brightness b) =>
      b == Brightness.dark ? oceanOnDark : ocean;
  static Color onAccent(Brightness b) =>
      b == Brightness.dark ? deepOcean : Colors.white;
  static Color background(Brightness b) =>
      b == Brightness.dark ? backgroundDark : backgroundLight;
  static Color surface(Brightness b) =>
      b == Brightness.dark ? surfaceDark : surfaceLight;
  static Color tonal(Brightness b) =>
      b == Brightness.dark ? tonalDark : tonalLight;
  static Color outline(Brightness b) =>
      b == Brightness.dark ? outlineDark : outlineLight;
  static Color ink(Brightness b) => b == Brightness.dark ? inkDark : inkLight;
  static Color secondary(Brightness b) =>
      b == Brightness.dark ? secondaryDark : secondaryLight;
  static Color feedback(Brightness b, bool good) => good
      ? (b == Brightness.dark ? correctDark : correctLight)
      : (b == Brightness.dark ? wrongDark : wrongLight);
  static List<BoxShadow> elevation(Brightness b, int level) => switch (level) {
    1 => [
      BoxShadow(
        color: inkLight.withValues(alpha: .06),
        offset: const Offset(0, 2),
        blurRadius: 8,
      ),
    ],
    2 => [
      BoxShadow(
        color: (b == Brightness.dark ? Colors.black : indigo).withValues(
          alpha: b == Brightness.dark ? .35 : .10,
        ),
        offset: const Offset(0, 8),
        blurRadius: 24,
      ),
    ],
    _ => const [],
  };
  static double contrast(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
  }

  static Color readableOn(Color background) {
    final light = contrast(Colors.white, background);
    final dark = contrast(inkLight, background);
    if (light >= 4.5 && light >= dark) return Colors.white;
    if (dark >= 4.5) return inkLight;
    return contrast(backgroundDark, background) >= light
        ? backgroundDark : Colors.white;
  }
  static Duration motion(BuildContext context, Duration duration) =>
      MotionPrefs.movement(context, duration);
}

/// Normalized release spring shared by keycaps and bento tiles.
class PxReleaseSpring extends Curve {
  const PxReleaseSpring();
  static final _simulation = SpringSimulation(PxTokens.springBouncy, 0, 1, 0);
  @override
  double transformInternal(double t) =>
      _simulation.x(t * .12) / _simulation.x(.12);
}
