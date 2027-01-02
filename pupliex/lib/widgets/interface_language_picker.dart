import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/ui_locale.dart';
import '../l10n/ui_text.dart';

/// One language control for both first-run onboarding and the app header.
/// It changes the interface only, not the language being studied.
class InterfaceLanguagePicker extends StatelessWidget {
  final Color? color;
  final bool showName;
  const InterfaceLanguagePicker({super.key, this.color, this.showName = false});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<UiLocaleController?>();
    if (controller == null) return const SizedBox(width: 48);
    final label = Localizations.of<AppLocalizations>(context, AppLocalizations)
            ?.appInterfaceLanguage ??
        'Interface language';
    return PopupMenuButton<String>(
      key: const ValueKey('interface-language-picker'),
      enabled: !controller.saving,
      tooltip: label,
      icon: showName ? null : Icon(Icons.language, color: color),
      onSelected: (code) async {
        final saved = await controller.choose(code);
        if (!saved && context.mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
            content: UiText('Language preference could not be saved.'),
          ));
        }
      },
      itemBuilder: (context) => [
        for (final code in UiLocaleController.supported)
          PopupMenuItem<String>(
            value: code,
            child: Row(
              children: [
                Expanded(child: Text(uiLanguageName(code))),
                if (controller.locale.languageCode == code)
                  const Icon(Icons.check, size: 18),
              ],
            ),
          ),
      ],
      child: showName ? Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.language_rounded, size: 19),
          const SizedBox(width: 7),
          Flexible(child: Text(
            uiLanguageName(controller.locale.languageCode),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge,
          )),
          const SizedBox(width: 3),
          const Icon(Icons.expand_more_rounded, size: 18),
        ]),
      ) : null,
    );
  }
}
