import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'course_engine.dart';
import 'course_flashcards.dart';
import 'course_speech.dart';
import 'tts_locale_voice.dart';

class CourseFlashcardPicker extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final String profileId, courseId;
  final String? initialLessonId, initialCategoryId;
  final CourseSpeech? speechService;
  const CourseFlashcardPicker({
    super.key,
    required this.engine,
    required this.database,
    required this.profileId,
    required this.courseId,
    this.initialLessonId,
    this.initialCategoryId,
    this.speechService,
  });
  @override
  State<CourseFlashcardPicker> createState() => _FlashcardPickerState();
}

class _FlashcardPickerState extends State<CourseFlashcardPicker>
    with WidgetsBindingObserver {
  late final CourseSpeech _voice;
  late String _lesson = widget.initialLessonId ?? '';
  bool _due = false, _saved = false, _opening = false;
  late Future<({List<Json> reviews, Set<String> saved})> _load = _read();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _voice =
        widget.speechService ??
        CourseSpeech(TtsLocaleVoice(context.read<ProgressStore>()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_voice.stop());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_voice.stop());
  }

  Future<({List<Json> reviews, Set<String> saved})> _read() async => (
    reviews: await widget.database.flashcardReviews(
      widget.profileId,
      widget.courseId,
    ),
    saved: (await widget.database.savedSenses(
      widget.profileId,
      widget.courseId,
    )).toSet(),
  );

  Future<void> _open(List<CourseWord> cards) async {
    if (_opening || cards.isEmpty) return;
    setState(() => _opening = true);
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseFlashcardsScreen(
            cards: cards,
            pictures: widget.engine.pictures[widget.courseId] ?? const {},
            onListen: (term) async {
              final ok = await _voice.say(term.headword, term.locale);
              if (!ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context).voiceUnavailable,
                    ),
                  ),
                );
              }
            },
            onStop: _voice.stop,
            onRate: (word, know) => widget.database.rateFlashcard(
              widget.profileId,
              widget.courseId,
              word.senseId,
              know: know,
              timestamp: DateTime.now().millisecondsSinceEpoch,
            ),
          ),
        ),
      );
    } finally {
      await _voice.stop();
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
      appBar: AppBar(title: const UiText('Flashcards')),
      body: SafeArea(
        child: FutureBuilder(
          future: _load,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(() => _load = _read()),
                  child: Text(l.retry),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snapshot.data!,
                now = DateTime.now().millisecondsSinceEpoch;
            final cards = planReviewedFlashcards(
              widget.engine,
              widget.courseId,
              reviews: data.reviews,
              now: now,
              lessonId: _lesson.isEmpty ? null : _lesson,
              categoryId: widget.initialCategoryId,
              saved: _saved ? data.saved : null,
              dueOnly: _due,
            );
            final shown = cards.take(20).toList();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const UiText('Recall, reveal, self-rate'),
                const UiText('Self-check only: no automatic grade or XP.'),
                DropdownButton<String>(
                  key: const ValueKey('reviewed-flashcard-lesson'),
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
                  onChanged: (v) {
                    if (v != null) setState(() => _lesson = v);
                  },
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    FilterChip(
                      key: const ValueKey('reviewed-flashcard-due'),
                      selected: _due,
                      label: Text(l.courseDue),
                      onSelected: (v) => setState(() => _due = v),
                    ),
                    FilterChip(
                      key: const ValueKey('reviewed-flashcard-saved'),
                      selected: _saved,
                      label: Text(l.courseSavedWords),
                      onSelected: (v) => setState(() => _saved = v),
                    ),
                  ],
                ),
                Text('${l.ui142}: ${cards.length}'),
                if (cards.isEmpty)
                  const UiText('No words available.')
                else
                  FilledButton.icon(
                    key: const ValueKey('reviewed-flashcard-start'),
                    icon: const Icon(Icons.play_arrow),
                    label: Text('${l.practice} (${shown.length})'),
                    onPressed: _opening ? null : () => _open(shown),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
