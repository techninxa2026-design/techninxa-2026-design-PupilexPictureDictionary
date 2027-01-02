import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/study_history.dart';
import '../l10n/ui_text.dart';
import '../theme/px_text.dart';
import '../theme/tokens.dart';
import '../v3/preview/study_coverage.dart';
import 'px_progress.dart';

/// Activity from the selected course only. A learner can inspect a day
/// without seeing scores inferred from self-ratings.
class StudyActivity extends StatelessWidget {
  const StudyActivity({
    super.key,
    required this.history,
    required this.days,
    required this.onUnit,
  });

  final StudyHistory history;
  final List<DateTime> days;
  final ValueChanged<Unit> onUnit;

  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repository>();
    final b = Theme.of(context).brightness;
    final ink = PxTokens.ink(b);
    final local = MaterialLocalizations.of(context);
    final overall = StudyCoverage(history, repo.allWords);
    final peak = days.fold<int>(
      1,
      (max, d) => math.max(max, history.countOn(dayKey(d))),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          overall.label(context),
          key: const ValueKey('course-coverage'),
          style: PxText.titleM.copyWith(color: ink),
        ),
        const SizedBox(height: 8),
        PxProgressBar(value: overall.fraction, color: PxTokens.mint),
        const SizedBox(height: 24),
        UiText('Last 14 days', style: PxText.titleL.copyWith(color: ink)),
        const SizedBox(height: 4),
        Text(
          uiArgs(context, '{a} day activity streak', [
            local.formatDecimal(courseActivityStreak(history, days.last)),
          ]),
          key: const ValueKey('course-activity-streak'),
          style: PxText.bodyM.copyWith(color: PxTokens.secondary(b)),
        ),
        const SizedBox(height: 16),
        for (var start = 0; start < days.length; start += 7)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (final day in days.skip(start).take(7))
                  Expanded(
                    child: _PracticeDay(
                      day: day,
                      count: history.countOn(dayKey(day)),
                      peak: peak,
                      today: day == days.last,
                    ),
                  ),
              ],
            ),
          ),
        ExpansionTile(
          key: const PageStorageKey('study-progress-units'),
          tilePadding: EdgeInsets.zero,
          title: UiText(
            'Unit progress',
            style: PxText.titleL.copyWith(color: ink),
          ),
          children: [
            for (final unit in repo.units)
              Builder(
                builder: (context) {
                  final count = StudyCoverage(
                    history,
                    repo.topicsOf(unit).expand((topic) => topic.words),
                  );
                  return ListTile(
                    key: ValueKey('course-unit:${unit.id}'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(unit.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(count.label(context)),
                        const SizedBox(height: 6),
                        PxProgressBar(value: count.fraction, color: unit.color),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => onUnit(unit),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _PracticeDay extends StatelessWidget {
  const _PracticeDay({
    required this.day,
    required this.count,
    required this.peak,
    required this.today,
  });

  final DateTime day;
  final int count;
  final int peak;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final local = MaterialLocalizations.of(context);
    final b = Theme.of(context).brightness;
    final label = local.formatDecimal(count);
    final description =
        '${local.formatFullDate(day)} · ${uiArgs(context, '{a} words practised', [label])}';
    return Semantics(
      key: ValueKey('course-day:${dayKey(day)}'),
      label: description,
      child: ExcludeSemantics(
        child: Tooltip(
          message: description,
          triggerMode: TooltipTriggerMode.tap,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              border: Border.all(
                color: today ? PxTokens.accent(b) : Colors.transparent,
              ),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: PxText.label.copyWith(color: PxTokens.ink(b)),
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      width: 10,
                      height: count == 0 ? 2 : 5 + 23 * count / peak,
                      decoration: BoxDecoration(
                        color: count == 0
                            ? PxTokens.outline(b)
                            : PxTokens.accent(b),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    local.formatDecimal(day.day),
                    style: PxText.label.copyWith(color: PxTokens.secondary(b)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
