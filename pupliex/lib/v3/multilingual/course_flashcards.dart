import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../theme/haptic_prefs.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../theme/motion_prefs.dart';
import '../data/models.dart';
import '../guided/guided_screen.dart';
import 'course_engine.dart';
import 'language_rules.dart';

/// Flashcard order is independent of graded progress; only explicitly rated
/// study cards have a self-review due date.
List<CourseWord> planReviewedFlashcards(
  MultilingualEngine engine,
  String courseId, {
  required List<Json> reviews,
  required int now,
  String? lessonId,
  Set<String>? saved,
  bool dueOnly = false,
}) {
  Set<String>? scope;
  if (lessonId != null) {
    final lesson = engine.lessons[courseId]
        ?.where((item) => item.id == lessonId)
        .firstOrNull;
    requireData(lesson != null, 'Lesson not in available course');
    scope = lesson!.senseIds.toSet();
  }
  final history = {for (final row in reviews) row['sense_id']: row};
  final due = <({CourseWord word, int at, int rank})>[];
  final fresh = <CourseWord>[], later = <CourseWord>[];
  final words = engine.words(courseId);
  for (var i = 0; i < words.length; i++) {
    final word = words[i], id = word.senseId;
    if ((scope != null && !scope.contains(id)) ||
        (saved != null && !saved.contains(id))) {
      continue;
    }
    final row = history[id];
    if (row == null) {
      fresh.add(word);
    } else if ((row['due_at'] as int) <= now) {
      due.add((word: word, at: row['due_at'] as int, rank: i));
    } else {
      later.add(word);
    }
  }
  due.sort((a, b) {
    final order = a.at.compareTo(b.at);
    return order == 0 ? a.rank.compareTo(b.rank) : order;
  });
  return List.unmodifiable([
    for (final item in due) item.word,
    if (!dueOnly) ...fresh,
    if (!dueOnly) ...later,
  ]);
}

class CourseFlashcardsScreen extends StatefulWidget {
  final List<CourseWord> cards;
  final Map<String, CoursePicture> pictures;
  final Future<bool> Function(CourseWord, bool) onRate;
  final Future<void> Function(Lexeme)? onListen;
  final Future<void> Function()? onStop;
  const CourseFlashcardsScreen({
    super.key,
    required this.cards,
    required this.pictures,
    required this.onRate,
    this.onListen,
    this.onStop,
  });
  @override
  State<CourseFlashcardsScreen> createState() => _CourseFlashcardsState();
}

class _CourseFlashcardsState extends State<CourseFlashcardsScreen> {
  int _index = 0, _scheduled = 0;
  bool _flipped = false, _busy = false;

  Future<void> _rate(bool know) async {
    if (!_flipped || _busy || _index >= widget.cards.length) return;
    final card = widget.cards[_index];
    setState(() => _busy = true);
    _stopSpeaking();
    try {
      final updated = await widget.onRate(card, know);
      if (mounted) {
        HapticPrefs.play(
          context,
          updated ? PxHaptic.light : PxHaptic.selection,
        );
        setState(() {
          if (updated) _scheduled++;
          _index++;
          _flipped = false;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _stopSpeaking() {
    final stop = widget.onStop;
    if (stop != null) {
      unawaited(Future<void>.sync(stop).catchError((Object _) {}));
    }
  }

  void _flip() {
    if (_busy || _index >= widget.cards.length) return;
    HapticPrefs.play(context, PxHaptic.selection);
    setState(() => _flipped = !_flipped);
    if (!_flipped) _stopSpeaking();
    final listen = widget.onListen;
    if (_flipped &&
        listen != null &&
        MotionPrefs.visible(context) &&
        context.read<ProgressStore?>()?.autoSpeak == true) {
      // Only pronounce the target after an explicit reveal, never the hidden answer.
      unawaited(
        Future<void>.sync(() => listen(widget.cards[_index].target))
            .catchError((Object _) {}),
      );
    }
  }

  Widget _term(Lexeme word, TextStyle? style) => Text(
    word.headword,
    textAlign: TextAlign.center,
    locale: Locale(word.locale.split('-').first),
    textDirection: localeIsRtl(word.locale)
        ? TextDirection.rtl
        : TextDirection.ltr,
    style: style?.copyWith(
      fontFamilyFallback: const [
        'Noto Sans Bengali',
        'Noto Sans Arabic',
        'sans-serif',
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_index >= widget.cards.length) {
      return Scaffold(
        appBar: AppBar(title: const UiText('Flashcards')),
        body: Center(
          child: Column(
            key: const ValueKey('reviewed-flashcard-result'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.guidedComplete),
              Text('${l.courseExposed}: ${widget.cards.length}'),
              Text(switch (Localizations.localeOf(context).languageCode) {
                'bn' => 'পর্যালোচনার স্মরণিকা হালনাগাদ: $_scheduled',
                'es' => 'Recordatorios actualizados: $_scheduled',
                _ => 'Review reminders updated: $_scheduled',
              }),
              const UiText('Self-check only: no automatic grade or XP.'),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(l.guidedBack),
              ),
            ],
          ),
        ),
      );
    }
    final word = widget.cards[_index],
        picture = widget.pictures[word.senseId],
        theme = Theme.of(context);
    final term = _flipped ? word.target : word.source;
    return Scaffold(
      appBar: AppBar(title: const UiText('Flashcards')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l.guidedPosition(_index + 1, widget.cards.length),
              textAlign: TextAlign.center,
            ),
            LinearProgressIndicator(value: _index / widget.cards.length),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (picture != null)
                      VerifiedCoursePicture(
                        key: ValueKey(picture.sha256),
                        picture: picture,
                        height: 140,
                        onReady: (_) {},
                      ),
                    const SizedBox(height: 12),
                    AnimatedSwitcher(
                      duration: MotionPrefs.reduced(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      child: KeyedSubtree(
                        key: ValueKey((_index, _flipped)),
                        child: _term(term, theme.textTheme.headlineMedium),
                      ),
                    ),
                    if (widget.onListen != null)
                      IconButton(
                        tooltip: l.listen,
                        onPressed: () => widget.onListen!(term),
                        icon: const Icon(Icons.volume_up),
                      ),
                    TextButton(
                      key: const ValueKey('reviewed-flashcard-flip'),
                      onPressed: _busy ? null : _flip,
                      child: _flipped
                          ? Text(switch (Localizations.localeOf(context)
                                .languageCode) {
                              'bn' => 'মূল শব্দ দেখুন',
                              'es' => 'Ver palabra original',
                              _ => 'Show original word',
                            })
                          : Text(l.showAnswer),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_flipped) ...[
              FilledButton(
                key: const ValueKey('reviewed-flashcard-know'),
                onPressed: _busy ? null : () => _rate(true),
                child: const UiText('I know it'),
              ),
              OutlinedButton(
                key: const ValueKey('reviewed-flashcard-again'),
                onPressed: _busy ? null : () => _rate(false),
                child: const UiText('Practice again'),
              ),
              const UiText('Self-check only: no automatic grade or XP.'),
            ],
            if (_busy) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
