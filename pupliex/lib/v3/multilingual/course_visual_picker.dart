import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'course_engine.dart';
import 'course_badges.dart';
import 'course_speech.dart';
import 'course_visual_question.dart';
import 'course_visual_screen.dart';
import 'course_memory_screen.dart';
import 'course_lightning_screen.dart';
import 'course_result_celebration.dart';
import 'tts_locale_voice.dart';

enum ReviewedVisualActivity { all, questions, memory, lightning }

class CourseVisualPickerScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final String profileId, courseId;
  final String? initialLessonId, initialCategoryId;
  final ReviewedVisualMode initialMode;
  final ReviewedVisualActivity activity;
  final CourseSpeech? speechService;
  const CourseVisualPickerScreen({
    super.key,
    required this.engine,
    required this.database,
    required this.profileId,
    required this.courseId,
    this.initialLessonId,
    this.initialCategoryId,
    required this.initialMode,
    this.activity = ReviewedVisualActivity.all,
    this.speechService,
  });
  @override
  State<CourseVisualPickerScreen> createState() => _CourseVisualPickerState();
}

class _CourseVisualPickerState extends State<CourseVisualPickerScreen>
    with WidgetsBindingObserver {
  late final _planner = CourseVisualPlanner(widget.engine, widget.courseId);
  late final CourseSpeech _voice;
  final _visited = <String>{};
  late ReviewedVisualMode _mode = widget.initialMode;
  late String _lesson = widget.initialLessonId ?? '';
  bool _due = false, _saved = false, _opening = false;
  late Future<({List<Json> history, Set<String> saved})> _load = _read();
  final int _seed = Random.secure().nextInt(1 << 30);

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

  Future<({List<Json> history, Set<String> saved})> _read() async => (
    history: await widget.database.courseProgress(
      widget.profileId,
      widget.courseId,
    ),
    saved: (await widget.database.savedSenses(
      widget.profileId,
      widget.courseId,
    )).toSet(),
  );

  Future<void> _open(CourseVisualQuestion question) async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _visited.add(question.word.senseId);
    });
    try {
      final session =
          'visual-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}';
      int? time;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseVisualQuestionScreen(
            question: question,
            pictures: widget.engine.pictures[widget.courseId]!,
            onListen: () async {
              final ok = await _voice.say(
                question.word.target.headword,
                question.word.target.locale,
              );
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
            onRecord: (choice, ready) async {
              final recorded = await _planner.recordAnswer(
                widget.database,
                question: question,
                profileId: widget.profileId,
                selectedSenseId: choice,
                cuesReady: ready,
                eventId: session,
                sessionId: session,
                timestamp: time ??= DateTime.now().millisecondsSinceEpoch,
              );
              if (recorded) {
                unawaited(
                  CourseBadges.afterRecordedDrill(
                    widget.database,
                    widget.engine,
                    widget.profileId,
                    widget.courseId,
                  ),
                );
              }
              return recorded;
            },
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

  Future<void> _openLightning(List<CourseVisualQuestion> questions) async {
    if (_opening || questions.isEmpty) return;
    setState(() => _opening = true);
    try {
      final session =
          'lightning-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}';
      final times = <String, int>{};
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseLightningScreen(
            questions: questions,
            onDetails: () => CourseRoundDetails.load(
              widget.database,
              widget.engine,
              widget.profileId,
              widget.courseId,
              session,
              now: DateTime.now(),
            ),
            pictures: widget.engine.pictures[widget.courseId]!,
            onListen: (q) async {
              final ok = await _voice.say(
                q.word.target.headword,
                q.word.target.locale,
              );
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
            onAward: (ordinal, q, chosen, ready) =>
                _planner.recordLightningAnswer(
                  widget.database,
                  ordinal: ordinal,
                  question: q,
                  profileId: widget.profileId,
                  selectedSenseId: chosen,
                  cuesReady: ready,
                  eventId: '$session-${q.word.senseId}',
                  sessionId: session,
                  timestamp: times.putIfAbsent(
                    q.word.senseId,
                    () => DateTime.now().millisecondsSinceEpoch,
                  ),
                ),
            onSkip: (ordinal, q) async {
              await widget.database.recordReviewedLightningStep(
                profile: widget.profileId,
                course: widget.courseId,
                session: session,
                ordinal: ordinal,
                senseId: q.word.senseId,
                timestamp: times.putIfAbsent(
                  q.word.senseId,
                  () => DateTime.now().millisecondsSinceEpoch,
                ),
              );
            },
            onFinished: (timedOut) => widget.database.finishReviewedLightning(
              profile: widget.profileId,
              course: widget.courseId,
              session: session,
              planned: questions.length,
              timedOut: timedOut,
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

  Future<void> _openMemory(CourseMemoryDeck deck) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      final session =
          'memory-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}';
      final times = <String, int>{};
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseMemoryScreen(
            deck: deck,
            onDetails: () => CourseRoundDetails.load(
              widget.database,
              widget.engine,
              widget.profileId,
              widget.courseId,
              session,
              now: DateTime.now(),
            ),
            pictures: widget.engine.pictures[widget.courseId]!,
            onCompleted: (moves) async {
              await widget.database.recordReviewedMemoryCompletion(
                profile: widget.profileId,
                course: widget.courseId,
                session: session,
                moves: moves,
                timestamp: DateTime.now().millisecondsSinceEpoch,
              );
            },
            onMatch: (a, b, ready) {
              final sense = deck.tiles[a].word.senseId;
              return _planner.recordMemoryMatch(
                widget.database,
                deck: deck,
                first: a,
                second: b,
                allCuesReady: ready,
                profileId: widget.profileId,
                eventId: '$session-$sense',
                sessionId: session,
                timestamp: times.putIfAbsent(
                  sense,
                  () => DateTime.now().millisecondsSinceEpoch,
                ),
              );
            },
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
    final showQuestions =
        widget.activity == ReviewedVisualActivity.all ||
        widget.activity == ReviewedVisualActivity.questions;
    final showMemory =
        widget.activity == ReviewedVisualActivity.all ||
        widget.activity == ReviewedVisualActivity.memory;
    final showLightning =
        widget.activity == ReviewedVisualActivity.all ||
        widget.activity == ReviewedVisualActivity.lightning;
    return Scaffold(
      appBar: AppBar(
        title: widget.activity == ReviewedVisualActivity.memory
            ? const UiText('Memory match')
            : widget.activity == ReviewedVisualActivity.lightning
            ? Text(lightningTitle(context))
            : widget.activity == ReviewedVisualActivity.questions
            ? UiText(
                _mode == ReviewedVisualMode.pictureToWord
                    ? 'Picture quiz'
                    : 'Find the picture',
              )
            : Text(l.practice),
      ),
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
            final data = snapshot.data!;
            final questions = !showQuestions && !showMemory
                ? <CourseVisualQuestion>[]
                : _planner.reviewQuestions(
                    _mode,
                    progress: data.history,
                    now: DateTime.now().millisecondsSinceEpoch,
                    seed: _seed,
                    lessonId: _lesson.isEmpty ? null : _lesson,
                    categoryId: widget.initialCategoryId,
                    saved: _saved ? data.saved : null,
                    dueOnly: _due,
                  );
            final memoryScope = !showMemory
                ? <CourseVisualQuestion>[]
                : _mode == ReviewedVisualMode.wordToPicture
                ? questions
                : _planner.reviewQuestions(
                    ReviewedVisualMode.wordToPicture,
                    progress: data.history,
                    now: DateTime.now().millisecondsSinceEpoch,
                    seed: _seed,
                    lessonId: _lesson.isEmpty ? null : _lesson,
                    categoryId: widget.initialCategoryId,
                    saved: _saved ? data.saved : null,
                    dueOnly: _due,
                  );
            final deck = _planner.memoryDeck(memoryScope, Random(_seed));
            final lightning = !showLightning
                ? <CourseVisualQuestion>[]
                : _planner.lightningQuestions(
                    progress: data.history,
                    now: DateTime.now().millisecondsSinceEpoch,
                    seed: _seed,
                    lessonId: _lesson.isEmpty ? null : _lesson,
                    categoryId: widget.initialCategoryId,
                    saved: _saved ? data.saved : null,
                    dueOnly: _due,
                  );

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.activity == ReviewedVisualActivity.all)
                        DropdownButton<ReviewedVisualMode>(
                          key: const ValueKey('reviewed-visual-mode'),
                          isExpanded: true,
                          value: _mode,
                          items: const [
                            DropdownMenuItem(
                              value: ReviewedVisualMode.pictureToWord,
                              child: UiText('Picture quiz'),
                            ),
                            DropdownMenuItem(
                              value: ReviewedVisualMode.wordToPicture,
                              child: UiText('Find the picture'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              setState(() {
                                _mode = v;
                                _visited.clear();
                              });
                            }
                          },
                        ),
                      DropdownButton<String>(
                        key: const ValueKey('reviewed-visual-lesson'),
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
                          if (v != null) {
                            setState(() {
                              _lesson = v;
                              _visited.clear();
                            });
                          }
                        },
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilterChip(
                            key: const ValueKey('reviewed-visual-due'),
                            label: Text(l.courseDue),
                            selected: _due,
                            onSelected: (v) => setState(() {
                              _due = v;
                              _visited.clear();
                            }),
                          ),
                          FilterChip(
                            key: const ValueKey('reviewed-visual-saved'),
                            label: Text(l.courseSavedWords),
                            selected: _saved,
                            onSelected: (v) => setState(() {
                              _saved = v;
                              _visited.clear();
                            }),
                          ),
                        ],
                      ),
                      if (showQuestions)
                        Text('${l.courseRecognition}: ${questions.length}'),
                      if (!showQuestions && showMemory)
                        Text('${l.ui336}: ${deck == null ? 0 : 6}'),
                      if (!showQuestions && showLightning)
                        Text('60s · ${lightning.length}'),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (showQuestions) ...[
                          if (questions.isEmpty)
                            const UiText('No questions available')
                          else
                            FilledButton.icon(
                              key: const ValueKey('reviewed-visual-start'),
                              icon: const Icon(Icons.play_arrow),
                              label: Text(l.practice),
                              onPressed: _opening
                                  ? null
                                  : () {
                                      final next = questions
                                          .where(
                                            (q) => !_visited.contains(
                                              q.word.senseId,
                                            ),
                                          )
                                          .firstOrNull;
                                      if (next == null) _visited.clear();
                                      _open(next ?? questions.first);
                                    },
                            ),
                        ],
                        if (showMemory) ...[
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            key: const ValueKey('reviewed-memory-start'),
                            icon: const Icon(Icons.grid_view),
                            label: const UiText('Memory match'),
                            onPressed: _opening || deck == null
                                ? null
                                : () => _openMemory(
                                    _planner.memoryDeck(
                                          memoryScope,
                                          Random.secure(),
                                        ) ??
                                        deck,
                                  ),
                          ),
                        ],
                        if (showLightning) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            key: const ValueKey('reviewed-lightning-start'),
                            icon: const Icon(Icons.timer_outlined),
                            label: Text('${lightningTitle(context)} · 60s'),
                            onPressed: _opening || lightning.isEmpty
                                ? null
                                : () => _openLightning(lightning),
                          ),
                        ],
                        if (showMemory && deck == null)
                          const UiText(
                            'Memory match needs six distinct approved illustrations.',
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
