import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/models.dart';
import '../../core/progress_store.dart';
import '../../core/study_history.dart';
import '../../l10n/ui_text.dart';
import '../transition/generated_word_images.dart';
import '../transition/reviewed_bindings.dart';

/// Reading a word and practicing it in a course are separate actions.
/// Keep graded English and reviewed course records independent.
StudyHistory? watchStudyHistory(BuildContext context) {
  if (context.watch<Reviewed2DTransition?>() != null ||
      context.watch<GeneratedWordImages?>()?.glossary == null) {
    return null;
  }
  return context.watch<ProgressStore>().studyHistory();
}

final class StudyCoverage {
  const StudyCoverage._(this.practiced, this.total);
  final int practiced;
  final int total;

  // Count words, not an average of topic percentages. A reference page
  // with no vocabulary contributes nothing to either side of the ratio.
  factory StudyCoverage(StudyHistory history, Iterable<Word> words) {
    var seen = 0, count = 0;
    for (final word in words) {
      if (history.practiced(word.id)) seen++;
      count++;
    }
    return StudyCoverage._(seen, count);
  }

  double get fraction => total == 0 ? 0 : practiced / total;
  bool get complete => total > 0 && practiced == total;
  String label(BuildContext context) {
    if (total == 0) return uiText(context, 'Reference topic');
    final local = MaterialLocalizations.of(context);
    return uiArgs(context, '{a} words practised', [
      '${local.formatDecimal(practiced)} / ${local.formatDecimal(total)}',
    ]);
  }
}

int courseActivityStreak(StudyHistory history, DateTime now) {
  // Calendar arithmetic keeps day boundaries stable at DST transitions.
  var date = DateTime(now.year, now.month, now.day);
  DateTime previous() => DateTime(date.year, date.month, date.day - 1);
  if (history.countOn(dayKey(date)) == 0) date = previous();
  var days = 0;
  while (history.countOn(dayKey(date)) > 0) {
    days++;
    date = previous();
  }
  return days;
}
