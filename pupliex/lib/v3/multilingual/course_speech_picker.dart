import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'course_engine.dart';

/// Only unambiguous, approved target speech prompts can be scored. A
/// production/typing result never makes a speech prompt due or learned.
List<CourseWord> reviewedSpeechWords(
  MultilingualEngine engine,
  String courseId, {
  required List<Json> progress,
  required int now,
  String? lessonId,
  String? categoryId,
  Set<String>? saved,
  bool dueOnly = false,
}) {
  final scope = engine.scopeIds(
    courseId,
    lessonId: lessonId,
    categoryId: categoryId,
  );
  final rows = {
    for (final p in progress)
      if (p['skill'] == Skill.speech.name) p['sense_id']: p,
  };
  final due = <({CourseWord word, int at, int rank})>[], fresh = <CourseWord>[];
  final words = engine.words(courseId);
  for (var i = 0; i < words.length; i++) {
    final w = words[i];
    if (!engine.directRecallAvailable(courseId, w.senseId, Skill.speech) ||
        (scope != null && !scope.contains(w.senseId)) ||
        (saved != null && !saved.contains(w.senseId))) {
      continue;
    }
    final row = rows[w.senseId];
    if (row != null && (row['due_at'] as int) > now) continue;
    final attempted =
        row != null && ((row['correct'] as int) + (row['wrong'] as int)) > 0;
    if (dueOnly && !attempted) continue;
    if (attempted) {
      due.add((word: w, at: row['due_at'] as int, rank: i));
    } else {
      fresh.add(w);
    }
  }
  due.sort((a, b) {
    final cmp = a.at.compareTo(b.at);
    return cmp == 0 ? a.rank.compareTo(b.rank) : cmp;
  });
  return List.unmodifiable([for (final item in due) item.word, ...fresh]);
}

class CourseSpeechPicker extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final String profileId, courseId;
  final String? initialLessonId, initialCategoryId;
  final Future<void> Function(BuildContext, CourseWord) onOpenWord;
  const CourseSpeechPicker({
    super.key,
    required this.engine,
    required this.database,
    required this.profileId,
    required this.courseId,
    this.initialLessonId,
    this.initialCategoryId,
    required this.onOpenWord,
  });

  @override
  State<CourseSpeechPicker> createState() => _CourseSpeechPickerState();
}

class _CourseSpeechPickerState extends State<CourseSpeechPicker> {
  late String _lesson = widget.initialLessonId ?? '';
  bool _due = false, _saved = false, _opening = false;
  final _visited = <String>{};
  late Future<List<CourseWord>> _load = _read();
  Future<List<CourseWord>> _read() async {
    final lesson = _lesson, due = _due, saved = _saved;
    final history = await widget.database.courseProgress(
      widget.profileId,
      widget.courseId,
    );
    final savedIds = saved
        ? (await widget.database.savedSenses(
            widget.profileId,
            widget.courseId,
          )).toSet()
        : null;
    return reviewedSpeechWords(
      widget.engine,
      widget.courseId,
      progress: history,
      now: DateTime.now().millisecondsSinceEpoch,
      lessonId: lesson.isEmpty ? null : lesson,
      categoryId: widget.initialCategoryId,
      saved: savedIds,
      dueOnly: due,
    );
  }

  void _change(VoidCallback callback) {
    if (_opening) return;
    setState(() {
      callback();
      _visited.clear();
      _load = _read();
    });
  }

  Future<void> _open(List<CourseWord> words) async {
    if (_opening || words.isEmpty) return;
    final next = words.where((w) => !_visited.contains(w.senseId)).firstOrNull;
    if (next == null) _visited.clear();
    final word = next ?? words.first;
    setState(() {
      _opening = true;
      _visited.add(word.senseId);
    });
    try {
      await widget.onOpenWord(context, word);
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
          _load = _read();
        });
      }
    }
  }

  String _all(BuildContext context) =>
      switch (Localizations.localeOf(context).languageCode) {
        'bn' => 'সব পাঠ',
        'es' => 'Todas las lecciones',
        _ => 'All lessons',
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const UiText('Speak it')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButton<String>(
              key: const ValueKey('reviewed-speech-lesson'),
              isExpanded: true,
              value: _lesson,
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(
                    widget.initialCategoryId == null
                        ? _all(context)
                        : uiText(
                            context,
                            widget.engine.categoryTitle(
                              widget.courseId,
                              widget.initialCategoryId!,
                            ),
                          ),
                  ),
                ),
                for (final lesson in widget.engine.lessonsForScope(
                  widget.courseId,
                  categoryId: widget.initialCategoryId,
                ))
                  DropdownMenuItem(
                    value: lesson.id,
                    child: Text(
                      lesson.objectives.first,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _opening
                  ? null
                  : (value) {
                      if (value != null) _change(() => _lesson = value);
                    },
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                FilterChip(
                  key: const ValueKey('reviewed-speech-due'),
                  label: Text(l.courseDue),
                  selected: _due,
                  onSelected: _opening
                      ? null
                      : (value) => _change(() => _due = value),
                ),
                FilterChip(
                  key: const ValueKey('reviewed-speech-saved'),
                  label: Text(l.courseSavedWords),
                  selected: _saved,
                  onSelected: _opening
                      ? null
                      : (value) => _change(() => _saved = value),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder(
              future: _load,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return TextButton(
                    onPressed: () => _change(() {}),
                    child: Text(l.retry),
                  );
                }
                final words = snapshot.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${l.ui142}: ${words.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (words.isEmpty)
                      Text(l.guidedNoTasks)
                    else
                      FilledButton.icon(
                        key: const ValueKey('reviewed-speech-start'),
                        onPressed: _opening ? null : () => _open(words),
                        icon: const Icon(Icons.mic),
                        label: Text(l.practice),
                      ),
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
