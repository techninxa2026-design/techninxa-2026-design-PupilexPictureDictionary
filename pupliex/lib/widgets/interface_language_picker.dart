import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/ui_locale.dart';
import '../l10n/ui_text.dart';

/// One language control for both first-run onboarding and the app header.
/// It changes the interface only, not the language being studied.
class InterfaceLanguagePicker extends StatelessWidget {
  final Color? color;
  const InterfaceLanguagePicker({super.key, this.color});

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
      icon: Icon(Icons.language, color: color),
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
    );
  }
}
