import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../l10n/ui_text.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models.dart';
import '../../l10n/generated/app_localizations.dart';
import 'picture_study.dart';
import 'private_glossary.dart';
import 'study_production.dart';
import 'study_review_schedule.dart';

const draftCourseDirections = [
  StudyDirection.englishBengali,
  StudyDirection.bengaliEnglish,
  StudyDirection.englishSpanish,
];

StudyDirection draftCourseDirection(String? name) =>
    draftCourseDirections.firstWhere(
      (d) => d.name == name,
      orElse: () => StudyDirection.englishBengali,
    );

typedef DraftSkillCounts = ({int due, int fresh, int scheduled});

/// A read-only snapshot of the exact-revision learner reminder schedules.
/// Draft self-ratings must never be counted as reviewed skill mastery.
final class StudyReviewOverview {
  final Set<String> eligibleIds;
  final Set<String> weakIds;
  final Set<String> dueIds;
  final Map<String, int> remindersByWord;
  final Map<StudyReviewSkill, DraftSkillCounts> skills;

  const StudyReviewOverview._(
    this.eligibleIds,
    this.weakIds,
    this.dueIds,
    this.remindersByWord,
    this.skills,
  );

  int? countFor(String wordId) =>
      eligibleIds.contains(wordId) ? remindersByWord[wordId] ?? 0 : null;

  static Future<StudyReviewOverview> load({
    required Iterable<Word> words,
    required PrivateGlossary glossary,
    required StudyDirection direction,
    int? asOf,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final prompts = StudyProductionCatalog.build(
      words,
      glossary,
      direction,
      tiles: false,
    );
    final now = asOf ?? DateTime.now().millisecondsSinceEpoch;
    final counts = <String, int>{};
    final weakIds = <String>{}, dueIds = <String>{};
    final skills = <StudyReviewSkill, DraftSkillCounts>{};
    for (final skill in StudyReviewSkill.values) {
      final schedule = await StudyReviewSchedule.open(
        prefs,
        direction: direction,
        skill: skill,
        prompts: prompts,
        clock: () => now,
      );
      final rows = schedule.validEntries;
      var due = 0;
      for (final row in rows.entries) {
        counts[row.key] = (counts[row.key] ?? 0) + 1;
        if (row.value.box == 0) weakIds.add(row.key);
        if (row.value.dueAt <= now) {
          dueIds.add(row.key);
          due++;
        }
      }
      skills[skill] = (
        due: due,
        fresh: prompts.length - rows.length,
        scheduled: rows.length - due,
      );
    }
    return StudyReviewOverview._(
      Set.unmodifiable(prompts.map((p) => p.word.id)),
      Set.unmodifiable(weakIds),
      Set.unmodifiable(dueIds),
      Map.unmodifiable(counts),
      Map.unmodifiable(skills),
    );
  }
}

class StudyReviewStatsScreen extends StatefulWidget {
  const StudyReviewStatsScreen({
    super.key,
    required this.words,
    required this.glossary,
    this.initialDirection,
    this.onReview,
  });
  final Iterable<Word> words;
  final PrivateGlossary glossary;
  final String? initialDirection;
  final Future<void> Function(StudyDirection, StudyReviewSkill)? onReview;
  @override
  State<StudyReviewStatsScreen> createState() => _StudyReviewStatsState();
}

class _StudyReviewStatsState extends State<StudyReviewStatsScreen> {
  bool working = false;
  late StudyDirection direction = draftCourseDirection(widget.initialDirection);
  late Future<StudyReviewOverview> overview = _load();
  Future<StudyReviewOverview> _load() => StudyReviewOverview.load(
    words: widget.words,
    glossary: widget.glossary,
    direction: direction,
  );
  String _label(AppLocalizations l, StudyReviewSkill skill) => switch (skill) {
    StudyReviewSkill.recognition => l.draftReviewRecognition,
    StudyReviewSkill.listening => l.draftReviewListening,
    StudyReviewSkill.production => l.draftReviewProduction,
    StudyReviewSkill.speech => l.draftReviewSpeech,
  };

  Future<void> _review(StudyReviewSkill skill) async {
    if (working || widget.onReview == null) return;
    setState(() => working = true);
    try {
      await widget.onReview!(direction, skill);
    } finally {
      if (mounted) {
        setState(() {
          working = false;
          overview = _load();
        });
      }
    }
  }

  Future<void> _manage(
    StudyReviewOverview summary, {
    required bool clear,
  }) async {
    if (working) return;
    final l = AppLocalizations.of(context);
    final history = context.read<ProgressStore>().studyHistory(direction.name);
    setState(() => working = true);
    String? message;
    try {
      if (clear) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l.courseResetConfirm),
            content: Text('${direction.title(l)}\n\n${l.offlineClear}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(uiText(ctx, 'Cancel')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l.courseReset),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
        final ok =
            await StudyReviewSchedule.clearCourse(direction) &&
            await history.clear();
        message = ok ? l.courseResetDone : l.courseResetFailed;
      } else {
        final now = DateTime.now();
        final report = {
          'format': 'pupilex-local-self-check-v1',
          'graded': false,
          'course': direction.name,
          'exportedAt': now.toUtc().toIso8601String(),
          'practicedWords': history.count,
          'dailyCounts': history.snapshot()['days'],
          'wordsWithReminders': summary.remindersByWord.length,
          'skills': {
            for (final e in summary.skills.entries)
              e.key.name: {
                'new': e.value.fresh,
                'due': e.value.due,
                'scheduled': e.value.scheduled,
              },
          },
        };
        final path = await FilePicker.platform.saveFile(
          dialogTitle: l.courseExport,
          fileName: 'pupilex-${direction.name}-${dayKey(now)}.json',
          bytes: utf8.encode(
            const JsonEncoder.withIndent('  ').convert(report),
          ),
        );
        if (path != null) message = l.courseExportDone;
      }
    } catch (_) {
      message = clear ? l.courseResetFailed : l.courseExportFailed;
    } finally {
      if (mounted) {
        setState(() {
          working = false;
          overview = _load();
        });
        if (message != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.draftCourseStats,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(l.draftReviewNote),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in draftCourseDirections)
                  ChoiceChip(
                    key: ValueKey('draft-stats-direction:${d.name}'),
                    label: Text(d.title(l)),
                    selected: direction == d,
                    onSelected: working
                        ? null
                        : (_) {
                            if (d != direction) {
                              setState(() {
                                direction = d;
                                overview = _load();
                              });
                            }
                          },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder<StudyReviewOverview>(
              future: overview,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return TextButton(
                    onPressed: () => setState(() => overview = _load()),
                    child: Text(l.retry),
                  );
                }
                final data = snapshot.data!;
                final store = context.watch<ProgressStore?>();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.draftReviewRatedWords(
                        data.remindersByWord.length,
                        data.eligibleIds.length,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final skill in StudyReviewSkill.values)
                      Card(
                        child: Padding(
                          key: ValueKey('draft-stats:${skill.name}'),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _label(l, skill),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l.draftReviewCounts(
                                  data.skills[skill]!.due,
                                  data.skills[skill]!.fresh,
                                  data.skills[skill]!.scheduled,
                                ),
                              ),
                              if (widget.onReview != null)
                                TextButton.icon(
                                  key: ValueKey(
                                    'study-stats-review:${skill.name}',
                                  ),
                                  onPressed: working
                                      ? null
                                      : () => _review(skill),
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: Text(l.practice),
                                ),
                            ],
                          ),
                        ),
                      ),
                    if (store != null) ...[
                      const SizedBox(height: 16),
                      Text(l.courseExportDescription),
                      OutlinedButton.icon(
                        onPressed: working
                            ? null
                            : () => _manage(data, clear: false),
                        icon: const Icon(Icons.download_rounded),
                        label: Text(l.courseExport),
                      ),
                      TextButton.icon(
                        key: const ValueKey('study-stats-reset'),
                        onPressed: working
                            ? null
                            : () => _manage(data, clear: true),
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: Text(l.courseReset),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
