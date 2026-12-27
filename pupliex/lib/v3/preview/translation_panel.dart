import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/audio.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import 'private_glossary.dart';

/// Separate from the English review buttons. Listening never changes mastery.
class TranslationPanel extends StatelessWidget {
  const TranslationPanel({
    super.key,
    required this.wordId,
    required this.glossary,
  });
  final String wordId;
  final PrivateGlossary glossary;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pair = glossary.meaning(wordId);
    if (pair == null) {
      return glossary.unresolved(wordId)
          ? Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(l.glossaryUnknown),
            )
          : const SizedBox.shrink();
    }
    final languages = Localizations.localeOf(context).languageCode == 'es'
        ? const ['es', 'bn']
        : const ['bn', 'es'];
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        border: Border.all(color: c.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.glossaryDraft,
            style: theme.textTheme.labelLarge?.copyWith(color: c.primary),
          ),
          for (final code in languages) ...[
            if (code != languages.first) const Divider(height: 16),
            _Meaning(code: code, text: code == 'bn' ? pair.bn : pair.es),
          ],
        ],
      ),
    );
  }
}

class _Meaning extends StatelessWidget {
  const _Meaning({required this.code, required this.text});
  final String code, text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final name = uiLanguageName(code);
    final large = MediaQuery.textScalerOf(context).scale(16) > 22;
    Widget play(bool slow) => IconButton(
      key: ValueKey('translation-listen:$code:$slow'),
      tooltip: '${slow ? l.slow : l.listen} · $name',
      onPressed: () async {
        final ok = await context.read<Speaker>().sayTranslation(
          text,
          code,
          slow: slow,
        );
        if (!context.mounted || ok) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l.voiceUnavailable)));
      },
      icon: Icon(
        slow ? Icons.slow_motion_video_outlined : Icons.volume_up_outlined,
      ),
    );
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 6),
        Text(
          name,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          text,
          key: ValueKey('translation-value:$code'),
          locale: Locale(code),
          style: theme.textTheme.titleMedium?.copyWith(height: 1.4),
        ),
      ],
    );
    final controls = Wrap(children: [play(false), play(true)]);
    return large
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [label, controls],
          )
        : Row(
            children: [
              Expanded(child: label),
              controls,
            ],
          );
  }
}
