import 'package:material_ui/material_ui.dart';

/// Local, licensed bitmap artwork for profile and achievement symbols.
/// The original emoji string remains the stored identity; no migration is needed.
class UiEmoji extends StatelessWidget {
  final String symbol;
  final double size;
  const UiEmoji(this.symbol, {super.key, required this.size});

  static const avatarLabels = {
    '🦊': 'Fox', '🐼': 'Panda', '🐱': 'Cat', '🐸': 'Frog',
    '🐯': 'Tiger', '🦉': 'Owl', '🐶': 'Dog', '🐨': 'Koala',
    '🐰': 'Rabbit', '🐧': 'Penguin', '🦁': 'Lion', '🐻': 'Bear',
  };
  static const supported = {
    '🦊', '🐼', '🐱', '🐸', '🐯', '🦉', '🐶', '🐨', '🐰', '🐧', '🦁', '🐻',
    '🌱', '📚', '🧭', '👁', '🎧', '✍', '🗣', '🧠', '⚡', '🔥', '💎', '🎯', '👑',
  };

  static String? assetFor(String value) {
    final normalized = value.replaceAll('\uFE0F', '').replaceAll('\uFE0E', '');
    if (!supported.contains(normalized)) return null;
    return 'assets/ui_emoji/${normalized.runes.single.toRadixString(16)}.png';
  }

  @override
  Widget build(BuildContext context) {
    final asset = assetFor(symbol);
    Widget fallback() => Icon(Icons.account_circle_outlined, size: size);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: asset == null
            ? fallback()
            : Image.asset(
                asset,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => fallback(),
              ),
      ),
    );
  }
}
