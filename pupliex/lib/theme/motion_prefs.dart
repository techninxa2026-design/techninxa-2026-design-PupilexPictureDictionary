import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import 'tokens.dart';

/// Central motion policy for the Section 8 redesign catalogue.
/// Structural movement and repeating animations stop under reduced motion;
/// explicitly opacity-only transitions may use the short accessible fade.
abstract final class MotionPrefs {
  static const reducedFade = Duration(milliseconds: 80);
  static const buttonPress = Duration(milliseconds: 120);
  static const navChange = Duration(milliseconds: 320);
  static const listEnter = Duration(milliseconds: 320);
  static const listStagger = Duration(milliseconds: 40);
  static const hotspotSelect = Duration(milliseconds: 480);
  static const imageReveal = Duration(milliseconds: 200);
  static const pipIdle = Duration(milliseconds: 200);
  static const hotspotPulse = Duration(milliseconds: 1600);
  static const wrongShake = Duration(milliseconds: 400);
  static const optionCorrect = Duration(milliseconds: 300);
  static const feedbackSheet = Duration(milliseconds: 280);
  static const sheetCurve = _SheetSpring();
  static const comboPop = Duration(milliseconds: 250);
  static const letterFlight = Duration(milliseconds: 220);
  static const cardFlip = Duration(milliseconds: 480);
  static const memoryMatch = Duration(milliseconds: 420);
  static const streakIncrement = Duration(milliseconds: 700);
  static const xpGain = Duration(milliseconds: 600);
  static const levelUp = Duration(milliseconds: 1200);
  static const badgeUnlock = Duration(milliseconds: 700);
  static const resultStar = Duration(milliseconds: 450);
  static const resultStarStagger = Duration(milliseconds: 150);

  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  static bool canRepeat(BuildContext context) =>
      !reduced(context) && visible(context);

  static bool visible(BuildContext context) =>
      TickerMode.valuesOf(context).enabled &&
      (ModalRoute.isCurrentOf(context) ?? true) &&
      (WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed);

  static Duration movement(BuildContext context, Duration normal) =>
      reduced(context) ? Duration.zero : normal;

  static Duration fade(BuildContext context, Duration normal) {
    if (!reduced(context) || normal <= reducedFade) return normal;
    return reducedFade;
  }
}

/// Normalized soft spring: the sheet reaches its exact destination at 280 ms.
class _SheetSpring extends Curve {
  const _SheetSpring();
  static final _simulation = SpringSimulation(PxTokens.springSoft, 0, 1, 0);
  @override
  double transformInternal(double t) =>
      _simulation.x(t * .28) / _simulation.x(.28);
}
