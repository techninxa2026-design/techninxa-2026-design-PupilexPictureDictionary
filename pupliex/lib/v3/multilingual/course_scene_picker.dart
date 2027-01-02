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
import 'course_scene_screen.dart';
import 'course_speech.dart';
import 'language_rules.dart';
import 'tts_locale_voice.dart';

/// Reviewed-only scene practice scope. A curriculum lesson is the available
/// topic unit; due and saved filters never create unapproved exercises.
class CourseScenePickerScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final String profileId, courseId;
  final String? initialLessonId, initialCategoryId;
  final CourseSpeech? speechService;
  const CourseScenePickerScreen({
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
  State<CourseScenePickerScreen> createState() => _CourseScenePickerState();
}

class _CourseScenePickerState extends State<CourseScenePickerScreen>
    with WidgetsBindingObserver {
  late final CourseSpeech _voice;
  late String _lesson = widget.initialLessonId ?? '';
  bool _due = false, _saved = false, _opening = false;
  late Future<({List<Json> progress, Set<String> saved})> _load = _read();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _voice =
        widget.speechService ??
        CourseSpeech(TtsLocaleVoice(context.read<ProgressStore>()));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_voice.stop());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_voice.stop());
    super.dispose();
  }

  Future<({List<Json> progress, Set<String> saved})> _read() async => (
    progress: await widget.database.courseProgress(
      widget.profileId,
      widget.courseId,
    ),
    saved: (await widget.database.savedSenses(
      widget.profileId,
      widget.courseId,
    )).toSet(),
  );

  Future<void> _open(CourseWord word) async {
    final prompt = widget.engine.sceneFor(widget.courseId, word.senseId);
    if (prompt == null || _opening) return;
    setState(() => _opening = true);
    try {
      final session =
          'scene-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 30)}';
      int? timestamp;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseScenePracticeScreen(
            prompt: prompt,
            onListen: () async {
              final ready = await _voice.say(
                word.target.headword,
                word.target.locale,
              );
              if (!ready && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context).voiceUnavailable,
                    ),
                  ),
                );
              }
            },
            onRecord: (point) async {
              final recorded = await widget.engine.recordScene(
                widget.database,
                profileId: widget.profileId,
                courseId: widget.courseId,
                senseId: word.senseId,
                eventId: session,
                sessionId: session,
                point: point,
                timestamp: timestamp ??= DateTime.now().millisecondsSinceEpoch,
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

  Widget _term(Lexeme word) => Text(
    word.headword,
    locale: Locale(word.locale.split('-').first),
    textDirection: localeIsRtl(word.locale)
        ? TextDirection.rtl
        : TextDirection.ltr,
    style: const TextStyle(
      fontFamilyFallback: [
        'Noto Sans Bengali',
        'Noto Sans Arabic',
        'sans-serif',
      ],
    ),
  );

  String _all(BuildContext context) =>
      switch (Localizations.localeOf(context).languageCode) {
        'bn' => 'সব পাঠ',
        'es' => 'Todas las lecciones',
        _ => 'All lessons',
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lessons = widget.engine.lessonsForScope(
      widget.courseId,
      categoryId: widget.initialCategoryId,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.courseScene)),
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
            final words = widget.engine.sceneReviewWords(
              widget.courseId,
              progress: data.progress,
              now: DateTime.now().millisecondsSinceEpoch,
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
                      DropdownButton<String>(
                        key: const ValueKey('course-scene-scope'),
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
                          for (final lesson in lessons)
                            DropdownMenuItem(
                              value: lesson.id,
                              child: Text(
                                lesson.objectives.first,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _lesson = value);
                        },
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilterChip(
                            key: const ValueKey('course-scene-due'),
                            label: Text(l.courseDue),
                            selected: _due,
                            onSelected: (v) => setState(() => _due = v),
                          ),
                          FilterChip(
                            key: const ValueKey('course-scene-saved'),
                            label: Text(l.courseSavedWords),
                            selected: _saved,
                            onSelected: (v) => setState(() => _saved = v),
                          ),
                        ],
                      ),
                      Text(
                        '${l.courseScene}: ${words.length}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: words.isEmpty
                      ? const Center(child: UiText('No questions available'))
                      : ListView.builder(
                          itemCount: words.length,
                          itemBuilder: (context, index) {
                            final word = words[index];
                            return ListTile(
                              key: ValueKey('scene-prompt:${word.senseId}'),
                              title: _term(word.target),
                              subtitle: _term(word.source),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: _opening ? null : () => _open(word),
                            );
                          },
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
