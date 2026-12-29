import 'package:material_ui/material_ui.dart';

import '../../l10n/ui_text.dart';
import 'course_rewards.dart';

/// Current rewards come from reviewed graded events, never the legacy store.
class CourseRewardsCard extends StatelessWidget {
  final CourseRewards rewards;
  final bool compact;
  const CourseRewardsCard({
    super.key,
    required this.rewards,
    this.compact = false,
  });

  String _text(BuildContext context, String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final values = <String, List<String>>{
      'total': ['Total', 'মোট', 'Total'],
      'level': ['Level', 'স্তর', 'Nivel'],
      'activity': [
        'Activity streak (all courses)',
        'সক্রিয় দিনের ধারা (সব কোর্স)',
        'Racha de actividad (todos los cursos)',
      ],
      'goal': [
        'Course goal streak',
        'কোর্সের লক্ষ্য পূরণের ধারা',
        'Racha de metas del curso',
      ],
      'reached': [
        'Today’s goal reached',
        'আজকের লক্ষ্য পূরণ হয়েছে',
        'Meta de hoy alcanzada',
      ],
      'calendar': ['Last 14 days', 'গত ১৪ দিন', 'Últimos 14 días'],
      'active': ['Active', 'সক্রিয়', 'Activo'],
    };
    return values[key]![lang == 'bn'
        ? 1
        : lang == 'es'
        ? 2
        : 0];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context),
        prefix = compact ? 'reviewed-home' : 'reviewed-progress';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${_text(context, 'total')}: ${rewards.totalXp} XP',
                  key: ValueKey(
                    compact ? 'reviewed-home-xp' : 'reviewed-progress-total-xp',
                  ),
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  '${_text(context, 'level')} ${rewards.level} · ${uiText(context, rewards.levelTitle)}',
                  key: ValueKey('$prefix-level'),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: rewards.levelFraction,
              semanticsLabel: _text(context, 'level'),
            ),
            const SizedBox(height: 14),
            const UiText('Daily XP goal'),
            Text(
              '${rewards.todayXp}/${rewards.goal} XP',
              key: ValueKey('$prefix-goal'),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: rewards.dailyFraction,
              semanticsLabel: uiText(context, 'Daily XP goal'),
            ),
            if (rewards.goalReachedToday)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _text(context, 'reached'),
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              '${_text(context, 'activity')}: ${rewards.activeStreak}',
              key: ValueKey('$prefix-activity-streak'),
            ),
            Text(
              '${_text(context, 'goal')}: ${rewards.goalStreak}',
              key: ValueKey('$prefix-goal-streak'),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseRewardsCalendar extends StatelessWidget {
  final CourseRewards rewards;
  const CourseRewardsCalendar({super.key, required this.rewards});
  String _dayKey(DateTime date) => date.toIso8601String().substring(0, 10);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context),
        lang = Localizations.localeOf(context).languageCode;
    final title = switch (lang) {
      'bn' => 'গত ১৪ দিন',
      'es' => 'Últimos 14 días',
      _ => 'Last 14 days',
    };
    final todayLabel = switch (lang) {
      'bn' => 'আজ',
      'es' => 'Hoy',
      _ => 'Today',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final day in rewards.recentDays)
                  Chip(
                    key: ValueKey('reviewed-progress-day:${_dayKey(day.day)}'),
                    side: day.day == rewards.today
                        ? BorderSide(color: theme.colorScheme.primary, width: 2)
                        : null,
                    avatar: day.goal
                        ? Icon(
                            Icons.check_circle_outline,
                            color: theme.colorScheme.primary,
                            size: 18,
                          )
                        : day.active
                        ? Icon(
                            Icons.local_fire_department_outlined,
                            color: theme.colorScheme.secondary,
                            size: 18,
                          )
                        : null,
                    label: Text(
                      '${day.day == rewards.today ? todayLabel : MaterialLocalizations.of(context).formatShortDate(day.day)} · ${day.xp} XP',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
