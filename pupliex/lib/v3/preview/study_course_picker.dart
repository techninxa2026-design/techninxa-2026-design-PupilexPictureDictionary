import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../theme/tokens.dart';
import 'study_review_stats.dart';

/// A shared course default. Choosing a one-off direction inside a practice
/// round never moves the reading bookmark or changes the interface language.
class StudyCoursePicker extends StatelessWidget {
  const StudyCoursePicker({
    super.key,
    this.selected,
    this.onSelected,
    this.compact = false,
  });

  final String? selected;
  final ValueChanged<String>? onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>();
    final direction = draftCourseDirection(selected ?? store.studyCourse);
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final ink = compact ? Colors.white : colors.onSurface;
    return Material(
      borderRadius: BorderRadius.circular(16),
      color: compact ? PxTokens.deepOcean : colors.surfaceContainerHigh,
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<String>(
        key: const ValueKey('study-course-picker'),
        tooltip: l.studyChooseDirection,
        initialValue: direction.name,
        onSelected: (name) async {
          if (onSelected != null) {
            onSelected!(name);
          } else if (!await store.selectStudyCourse(name) && context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l.saveFailed)));
          }
        },
        itemBuilder: (_) => [
          for (final option in draftCourseDirections)
            CheckedPopupMenuItem(
              key: ValueKey('study-course:${option.name}'),
              value: option.name,
              checked: direction == option,
              child: Text(option.title(l)),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: Row(
              mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Icon(Icons.translate_rounded, color: ink, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  fit: compact ? FlexFit.loose : FlexFit.tight,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!compact)
                        Text(
                          l.studyChooseDirection,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      Text(
                        direction.title(l),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
