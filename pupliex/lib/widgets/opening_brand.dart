import 'package:material_ui/material_ui.dart';

import '../theme/px_text.dart';
import '../theme/tokens.dart';

/// Decorative brand art is independent of study and assessment content.
class OpeningCanvas extends StatelessWidget {
  final Widget child;
  const OpeningCanvas({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .64, 1],
          colors: dark
              ? const [Color(0xff102838), PxTokens.backgroundDark, PxTokens.backgroundDark]
              : const [Color(0xffedf9fa), Colors.white, Colors.white],
        ),
      ),
      child: child,
    );
  }
}

class PupilexWordmark extends StatelessWidget {
  final bool large;
  const PupilexWordmark({super.key, this.large = false});

  @override
  Widget build(BuildContext context) => Text(
    'pupilex',
    style: PxText.display.copyWith(
      color: PxTokens.accent(Theme.of(context).brightness),
      fontSize: large ? 48 : 27,
      height: 1.16,
      letterSpacing: large ? -1.8 : -.9,
    ),
  );
}

class WelcomeArt extends StatelessWidget {
  final double height;
  const WelcomeArt({super.key, required this.height});

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/welcome.png',
    height: height,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    cacheWidth: 1080,
  );
}
