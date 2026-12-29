import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../widgets/ui_emoji.dart';
import 'course_badges.dart';
import 'course_progress.dart';

class CourseUnitProgressPanel extends StatelessWidget {
  final List<CourseUnitProgress> units;
  const CourseUnitProgressPanel({super.key, required this.units});

  @override
  Widget build(BuildContext context) {
    if (units.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context), text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UiText('Unit progress', style: text.titleLarge),
        const SizedBox(height: 8),
        for (final item in units)
          Padding(
            key: ValueKey('reviewed-unit:${item.unit.id}'),
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_stories_outlined, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        uiText(context, item.unit.titleKey),
                        style: text.titleMedium,
                      ),
                    ),
                    Text('${(item.fraction * 100).round()}%'),
                  ],
                ),
                const SizedBox(height: 5),
                LinearProgressIndicator(
                  value: item.fraction,
                  semanticsLabel: l.courseLearnedAny,
                ),
                Text(
                  '${l.courseLearnedAny}: ${item.learned}/${item.words} · ${l.courseMasteredAll}: ${item.mastered}/${item.words}',
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class CourseAchievementsPanel extends StatelessWidget {
  final List<CourseBadgeProgress> badges;
  const CourseAchievementsPanel({super.key, required this.badges});

  @override
  Widget build(BuildContext context) {
    final unlocked = badges.where((badge) => badge.unlocked).length;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: UiText('Achievements', style: theme.textTheme.titleLarge),
            ),
            Text(
              '$unlocked/${badges.length}',
              key: ValueKey(
                'reviewed-badges-locked:${badges.length - unlocked}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoColumns =
                constraints.maxWidth >= 660 &&
                MediaQuery.textScalerOf(context).scale(14) <= 18;
            final width = twoColumns
                ? (constraints.maxWidth - 8) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final badge in badges)
                  SizedBox(
                    key: ValueKey('reviewed-badge:${badge.definition.id}'),
                    width: width,
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Opacity(
                              opacity: badge.unlocked ? 1 : .45,
                              child: UiEmoji(badge.definition.emoji, size: 36),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  UiText(
                                    badge.definition.title,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  UiText(
                                    badge.definition.desc,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 5),
                                  LinearProgressIndicator(
                                    value: badge.unlocked
                                        ? 1
                                        : (badge.current / badge.target)
                                              .clamp(0, 1)
                                              .toDouble(),
                                    semanticsLabel: uiText(
                                      context,
                                      badge.definition.title,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Icon(
                                        badge.unlocked
                                            ? Icons.verified_outlined
                                            : Icons.lock_outline,
                                        size: 15,
                                      ),
                                      UiText(
                                        badge.unlocked ? 'unlocked' : 'locked',
                                        style: theme.textTheme.labelSmall,
                                      ),
                                      if (!badge.unlocked)
                                        Text(
                                          '${badge.current}/${badge.target}',
                                          style: theme.textTheme.labelSmall,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
