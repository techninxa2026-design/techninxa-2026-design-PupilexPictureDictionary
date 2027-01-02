import 'package:material_ui/material_ui.dart';

import '../../l10n/ui_text.dart';

/// An unfinished reviewed game may be closed, but not silently discarded.
Future<bool> confirmReviewedSessionExit(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: const UiText('Keep going?'),
        content: const UiText(
          'Your recorded answers and earned XP are kept. This session will end.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const UiText('Keep learning'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialog).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialog, true),
            child: const UiText('Leave'),
          ),
        ],
      ),
    ) ==
    true;
