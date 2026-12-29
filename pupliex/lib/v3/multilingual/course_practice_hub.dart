import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../theme/haptic_prefs.dart';
import '../guided/guided_learning.dart';
import 'course_engine.dart';
import 'course_lightning_screen.dart';
import 'course_visual_question.dart';
import 'course_speech_picker.dart';

enum ReviewedPracticeMode {
  guided,
  mixed,
  flashcards,
  listening,
  tiles,
  typing,
  speaking,
  pictureQuiz,
  findPicture,
  scene,
  memory,
  lightning,
}

Map<ReviewedPracticeMode, int> reviewedPracticeCounts(
  MultilingualEngine engine,
  String courseId, {
  String? lessonId,
  String? categoryId,
}) {
  final courseWords = engine.words(courseId);
  final scope = engine.scopeIds(
    courseId,
    lessonId: lessonId,
    categoryId: categoryId,
  );
  final count = courseWords
      .where((w) => scope == null || scope.contains(w.senseId))
      .length;
  final planner = CourseVisualPlanner(engine, courseId);
  final guided = GuidedPlanner(engine, courseId);
  int focused(GuidedFocusMode mode) => guided
      .focusedPlan(
        GuidedFocus(mode, lessonId: lessonId, categoryId: categoryId),
        progress: const [],
        saved: const {},
        now: 0,
        seed: 1,
      )
      .length;
  final images = planner.reviewQuestions(
    ReviewedVisualMode.pictureToWord,
    progress: const [],
    now: 0,
    seed: 1,
    lessonId: lessonId,
    categoryId: categoryId,
  );
  final words = planner.reviewQuestions(
    ReviewedVisualMode.wordToPicture,
    progress: const [],
    now: 0,
    seed: 1,
    lessonId: lessonId,
    categoryId: categoryId,
  );
  final deck = planner.memoryDeck(words, Random(1));
  return Map.unmodifiable({
    ReviewedPracticeMode.guided: count,
    ReviewedPracticeMode.mixed: focused(GuidedFocusMode.mixed),
    ReviewedPracticeMode.flashcards: count,
    ReviewedPracticeMode.listening: focused(GuidedFocusMode.listening),
    ReviewedPracticeMode.tiles: focused(GuidedFocusMode.tiles),
    ReviewedPracticeMode.typing: focused(GuidedFocusMode.typing),
    ReviewedPracticeMode.speaking: reviewedSpeechWords(
      engine,
      courseId,
      progress: const [],
      now: 0,
      lessonId: lessonId,
      categoryId: categoryId,
    ).length,
    ReviewedPracticeMode.pictureQuiz: images.length,
    ReviewedPracticeMode.findPicture: words.length,
    ReviewedPracticeMode.scene: engine
        .sceneReviewWords(
          courseId,
          progress: const [],
          now: 0,
          lessonId: lessonId,
          categoryId: categoryId,
        )
        .length,
    ReviewedPracticeMode.memory: deck == null ? 0 : deck.tiles.length ~/ 2,
    ReviewedPracticeMode.lightning: min(
      20,
      {
        for (final q in [...images, ...words]) q.word.senseId,
      }.length,
    ),
  });
}

/// A single reviewed practice entry with actual counts, rather than an
/// expanding header of competing actions on the vocabulary screen.
class CoursePracticeHubScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final String courseId;
  final String? lessonId, categoryId;
  final Future<void> Function(BuildContext, ReviewedPracticeMode) onOpenMode;
  const CoursePracticeHubScreen({
    super.key,
    required this.engine,
    required this.courseId,
    required this.onOpenMode,
    this.lessonId,
    this.categoryId,
  });
  @override
  State<CoursePracticeHubScreen> createState() => _CoursePracticeHubState();
}

class _CoursePracticeHubState extends State<CoursePracticeHubScreen> {
  late final _counts = reviewedPracticeCounts(
    widget.engine,
    widget.courseId,
    lessonId: widget.lessonId,
    categoryId: widget.categoryId,
  );
  bool _opening = false;
  String _name(BuildContext context, ReviewedPracticeMode mode) {
    final l = AppLocalizations.of(context);
    return switch (mode) {
      ReviewedPracticeMode.guided => l.guidedPath,
      ReviewedPracticeMode.mixed => uiText(context, 'Mixed practice'),
      ReviewedPracticeMode.flashcards => uiText(context, 'Flashcards'),
      ReviewedPracticeMode.listening => uiText(context, 'Listen & pick'),
      ReviewedPracticeMode.tiles => uiText(context, 'Letter tiles'),
      ReviewedPracticeMode.typing => uiText(context, 'Type it'),
      ReviewedPracticeMode.speaking => uiText(context, 'Speak it'),
      ReviewedPracticeMode.pictureQuiz => uiText(context, 'Picture quiz'),
      ReviewedPracticeMode.findPicture => uiText(context, 'Find the picture'),
      ReviewedPracticeMode.scene => uiText(context, 'Scene hunt'),
      ReviewedPracticeMode.memory => uiText(context, 'Memory match'),
      ReviewedPracticeMode.lightning => lightningTitle(context),
    };
  }

  IconData _icon(ReviewedPracticeMode mode) => switch (mode) {
    ReviewedPracticeMode.guided => Icons.school_outlined,
    ReviewedPracticeMode.mixed => Icons.shuffle_outlined,
    ReviewedPracticeMode.flashcards => Icons.style_outlined,
    ReviewedPracticeMode.listening => Icons.headphones_outlined,
    ReviewedPracticeMode.tiles => Icons.abc,
    ReviewedPracticeMode.typing => Icons.keyboard_outlined,
    ReviewedPracticeMode.speaking => Icons.mic_outlined,
    ReviewedPracticeMode.pictureQuiz => Icons.photo_library_outlined,
    ReviewedPracticeMode.findPicture => Icons.image_search_outlined,
    ReviewedPracticeMode.scene => Icons.auto_stories_outlined,
    ReviewedPracticeMode.memory => Icons.grid_view_rounded,
    ReviewedPracticeMode.lightning => Icons.timer_outlined,
  };
  Future<void> _open(ReviewedPracticeMode mode) async {
    if (_opening || (_counts[mode] ?? 0) == 0) return;
    HapticPrefs.play(context, PxHaptic.selection);
    setState(() => _opening = true);
    try {
      await widget.onOpenMode(context, mode);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.practice)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.categoryId != null)
              Text(
                uiText(
                  context,
                  widget.engine.categoryTitle(
                    widget.courseId,
                    widget.categoryId!,
                  ),
                ),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            if (widget.lessonId != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  widget.engine.lessons[widget.courseId]!
                      .firstWhere((l) => l.id == widget.lessonId)
                      .objectives
                      .first,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            for (final mode in ReviewedPracticeMode.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    key: ValueKey('reviewed-mode:${mode.name}'),
                    leading: Icon(_icon(mode)),
                    title: Text(_name(context, mode)),
                    subtitle: Text(
                      (_counts[mode] ?? 0) == 0
                          ? l.courseSkillUnavailable
                          : mode == ReviewedPracticeMode.memory
                          ? '${l.ui336}: ${_counts[mode]}'
                          : mode == ReviewedPracticeMode.lightning
                          ? '60s · ${_counts[mode]}'
                          : '${l.ui142}: ${_counts[mode]}',
                    ),
                    trailing: (_counts[mode] ?? 0) > 0
                        ? const Icon(Icons.chevron_right)
                        : null,
                    onTap: (_counts[mode] ?? 0) == 0 || _opening
                        ? null
                        : () => _open(mode),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
