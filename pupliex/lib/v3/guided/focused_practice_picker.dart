import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../data/database.dart';
import '../multilingual/course_engine.dart';
import '../multilingual/course_speech.dart';
import 'guided_learning.dart';
import 'guided_screen.dart';

/// Choose a reviewed skill and curriculum scope without revealing the prompts.
class FocusedPracticePicker extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final String profileId, courseId;
  final String? initialLessonId, initialCategoryId;
  final GuidedFocusMode mode;
  final CourseSpeech? speechService;
  const FocusedPracticePicker({
    super.key,
    required this.engine,
    required this.database,
    required this.profileId,
    required this.courseId,
    this.initialLessonId,
    this.initialCategoryId,
    required this.mode,
    this.speechService,
  });

  @override
  State<FocusedPracticePicker> createState() => _FocusedPracticePickerState();
}

class _FocusedPracticePickerState extends State<FocusedPracticePicker> {
  late String _lesson = widget.initialLessonId ?? '';
  bool _saved = false, _due = false, _opening = false;
  late final _planner = GuidedPlanner(widget.engine, widget.courseId);
  GuidedFocus get _focus => GuidedFocus(
    widget.mode,
    lessonId: _lesson.isEmpty ? null : _lesson,
    categoryId: widget.initialCategoryId,
    savedOnly: _saved,
    dueOnly: _due,
  );
  GuidedLearning _learning(GuidedFocus focus) => GuidedLearning(
    database: widget.database,
    engine: widget.engine,
    profileId: widget.profileId,
    courseId: widget.courseId,
    focus: focus,
  );

  late Future<({GuidedLearning learning, GuidedSession? session, int count})>
  _load = _read();
  Future<({GuidedLearning learning, GuidedSession? session, int count})>
  _read() async {
    final focus = _focus;
    final learning = _learning(focus);
    final progress = await widget.database.courseProgress(
      widget.profileId,
      widget.courseId,
    );
    final saved = focus.savedOnly
        ? (await widget.database.savedSenses(
            widget.profileId,
            widget.courseId,
          )).toSet()
        : <String>{};
    final session = await learning.load();
    final count = _planner
        .focusedPlan(
          focus,
          progress: progress,
          saved: saved,
          now: learning.clock(),
          seed: 1,
        )
        .length;
    return (learning: learning, session: session, count: count);
  }

  void _change(VoidCallback callback) {
    if (_opening) return;
    setState(() {
      callback();
      _load = _read();
    });
  }

  Future<void> _open(GuidedLearning learning, bool next) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GuidedLearningScreen(
            learning: learning,
            speechService: widget.speechService,
            startNext: next,
          ),
        ),
      );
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
      appBar: AppBar(title: Text(guidedFocusTitle(context, widget.mode))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButton<String>(
              key: const ValueKey('focused-lesson'),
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
                  key: const ValueKey('focused-due'),
                  label: Text(l.courseDue),
                  selected: _due,
                  onSelected: _opening
                      ? null
                      : (value) => _change(() => _due = value),
                ),
                FilterChip(
                  key: const ValueKey('focused-saved'),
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
                final data = snapshot.data!;
                final resume = data.session != null && !data.session!.complete;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${l.ui142}: ${data.count}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (!resume && data.count == 0)
                      Text(l.guidedNoTasks)
                    else
                      FilledButton.icon(
                        key: ValueKey(
                          resume ? 'focused-resume' : 'focused-start',
                        ),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(resume ? l.guidedResume : l.practice),
                        onPressed: _opening
                            ? null
                            : () => _open(
                                data.learning,
                                data.session?.complete == true,
                              ),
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
