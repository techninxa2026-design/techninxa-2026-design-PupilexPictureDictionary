import '../v3/preview/study_round.dart';
import '../v3/preview/study_round_screen.dart';
import '../v3/transition/generated_word_images.dart';
import '../l10n/ui_text.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/picture_crop.dart';
import '../v3/transition/reviewed_bindings.dart';
import 'topic_screen.dart';

/// A stable, short set: unseen words first, then less secure vocabulary.
/// Keep exact source IDs, deduplicate text and never mutate saved progress.
List<Word> planGuidedWords(Topic topic, ProgressStore store, {int count = 5}) {
  final words = topic.words.toList();
  final order = {for (var i = 0; i < words.length; i++) words[i].id: i};
  int rank(Word w) =>
      (store.progressOf(w.id)?.seen ?? 0) == 0 ? 0 : store.boxOf(w.id) + 1;
  words.sort((a, b) {
    final byRank = rank(a).compareTo(rank(b));
    return byRank != 0 ? byRank : order[a.id]!.compareTo(order[b.id]!);
  });
  final seen = <String>{};
  return List.unmodifiable(
    words
        .where((w) => seen.add(normalizedText(w.text)))
        .take(count.clamp(0, 10).toInt()),
  );
}

Topic? recommendedWorld(Repository repo, ProgressStore store) {
  final topics = repo.learnableTopics;
  if (topics.isEmpty) return null;
  final last = repo.topicOrNull(store.lastTopicId);
  final kitchen = repo.topicOrNull('t028');
  if (last == null && kitchen != null && kitchen.words.isNotEmpty) {
    return kitchen;
  }
  if (last != null &&
      last.words.isNotEmpty &&
      store.topicStats(last).mastered < last.words.length) {
    return last;
  }
  for (final t in topics) {
    if (store.topicStats(t).mastered < t.words.length) return t;
  }
  return last != null && last.words.isNotEmpty ? last : topics.first;
}

/// Both entry points follow the same course-specific checkpoint even
/// after a learner browses another topic or changes the language pair.
Topic? recommendedStudyWorld(Repository repo, ProgressStore store) {
  final history = store.studyHistory();
  final pending = repo.topicOrNull(history.currentLesson);
  if (pending != null && pending.words.isNotEmpty) return pending;
  final last = repo.topicOrNull(store.lastTopicId);
  final starter = repo.topicOrNull('t028');
  bool hasNew(Topic t) => t.words.any((w) => !history.practiced(w.id));
  if (last != null && hasNew(last)) return last;
  if (starter != null && hasNew(starter)) return starter;
  return repo.learnableTopics.where(hasNew).firstOrNull ??
      (last != null && last.words.isNotEmpty ? last : repo.learnableTopics.firstOrNull);
}

void openGuidedLesson(BuildContext context, Topic topic) {
  final store = context.read<ProgressStore>();
  final images = context.read<GeneratedWordImages?>();
  if (images?.glossary != null && context.read<Reviewed2DTransition?>() == null &&
      topic.words.isNotEmpty) {
    unawaited(context.read<Speaker>().stop());
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => StudyRoundScreen(
        kind: StudyRoundKind.lesson, images: images!, pool: topic.words, topic: topic,
      ),
    ));
    return;
  }
  final saved = store.guidedDiscovery(topic.id);
  final byId = {for (final word in topic.words) word.id: word};
  // Never resume an outdated deck against different or missing entries.
  final canResume = saved != null && saved.wordIds.every(byId.containsKey);
  final words = canResume
      ? saved.wordIds.map((id) => byId[id]!).toList(growable: false)
      : planGuidedWords(topic, store);
  final initialIndex = canResume ? saved.index : 0;
  if (words.isEmpty) {
    showSnack(context, 'There are no vocabulary entries in this world.');
    return;
  }
  store.openTopic(topic.id);
  store.saveGuidedDiscovery(
    topic.id,
    words.map((word) => word.id).toList(),
    initialIndex,
  );
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => GuidedLessonScreen(
        topic: topic,
        words: words,
        initialIndex: initialIndex,
        persistResume: true,
      ),
    ),
  );
}

/// Discovery precedes retrieval. The existing SessionScreen remains the only
/// scored practice runner, so no extra XP, streaks or mastery are awarded here.
class GuidedLessonScreen extends StatefulWidget {
  final Topic topic;
  final List<Word> words;
  final int initialIndex;
  final bool persistResume;
  const GuidedLessonScreen({
    super.key,
    required this.topic,
    required this.words,
    this.initialIndex = 0,
    this.persistResume = false,
  }) : assert(initialIndex >= 0);
  @override
  State<GuidedLessonScreen> createState() => _GuidedLessonScreenState();
}

class _GuidedLessonScreenState extends State<GuidedLessonScreen> {
  late final Speaker speaker;
  late int index = widget.initialIndex < widget.words.length
      ? widget.initialIndex
      : 0;
  int _ticket = 0;
  bool opening = false, voiceUnavailable = false;
  Word get word => widget.words[index];
  @override
  void initState() {
    super.initState();
    speaker = context.read<Speaker>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.words.isNotEmpty) _discover();
    });
  }

  void _discover() {
    final store = context.read<ProgressStore>();
    if (widget.persistResume) {
      store.saveGuidedDiscovery(
        widget.topic.id,
        widget.words.map((word) => word.id).toList(),
        index,
      );
    }
    store.markSeen(word);
    if (store.autoSpeak) unawaited(_say());
  }

  Future<void> _say({bool slow = false}) async {
    final ticket = ++_ticket, current = word;
    if (voiceUnavailable) setState(() => voiceUnavailable = false);
    await speaker.say(current.speech, slow: slow);
    if (!mounted || ticket != _ticket) return;
    if (!speaker.available) setState(() => voiceUnavailable = true);
  }

  void _change(int next) {
    if (opening || next < 0 || next >= widget.words.length) return;
    ++_ticket;
    setState(() {
      index = next;
      voiceUnavailable = false;
    });
    if (!context.read<ProgressStore>().autoSpeak) unawaited(speaker.stop());
    _discover();
  }

  Future<void> _practice() async {
    if (opening) return;
    setState(() => opening = true);
    ++_ticket;
    // The learner explicitly finished discovery. Practice remains a
    // separately managed activity; this never records a correct answer.
    if (widget.persistResume) {
      context.read<ProgressStore>().finishGuidedDiscovery(widget.topic.id);
    }
    try {
      await launchPractice(
        context,
        PracticeKind.mixed,
        topic: widget.topic,
        words: widget.words,
      );
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  @override
  void dispose() {
    ++_ticket;
    unawaited(speaker.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.topic.title)),
        body: const Center(child: UiText('No words available.')),
      );
    }
    final reviewed=context.watch<Reviewed2DTransition?>();
    final theme = Theme.of(context),
        scheme = theme.colorScheme,
        illustrated = reviewed?.wordImage(word.id) != null || context.watch<GeneratedWordImages?>()?.contains(word.id)==true;
    final last = index == widget.words.length - 1;
    final reduce = reduceMotion(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.topic.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: UiText(
                          'Discover',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${index + 1} / ${widget.words.length}',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  MotionProgress(
                    value: (index + 1) / widget.words.length,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 8),
                  UiText(
                    'Look, listen, then recall what you learned.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: context.subtle,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: AnimatedSwitcher(
                  duration: reduce
                      ? Duration.zero
                      : const Duration(milliseconds: 230),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(.035, 0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(word.id),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: ColoredBox(
                          color: const Color(0xffe7f2f8),
                          child: AspectRatio(
                            aspectRatio: 1.4,
                            child: illustrated
                                ? PictureCrop(topic: widget.topic, word: word, aspect: 1.4)
                                : const Center(
                                    child: Icon(
                                      Icons.graphic_eq_rounded,
                                      color: Color(0xff086b9b),
                                      size: 72,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        word.display,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        illustrated ? 'Listen and say the word aloud.' : 'Listen and read. Original word art is not available yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.subtle),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () => unawaited(_say()),
                              style: FilledButton.styleFrom(
                                enableFeedback: false,
                                minimumSize: const Size(48, 52),
                              ),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: const UiText('Listen'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => unawaited(_say(slow: true)),
                              style: OutlinedButton.styleFrom(
                                enableFeedback: false,
                              ),
                              icon: const Icon(Icons.hearing_rounded),
                              label: const UiText('Slow'),
                            ),
                          ),
                        ],
                      ),
                      if (voiceUnavailable)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: UiText(
                            'English voice unavailable. You can continue reading or retry the audio.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: context.subtle),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Column(
                children: [
                  PxButton(
                    label: last ? 'Practice these words' : 'Next word',
                    icon: last
                        ? Icons.play_arrow_rounded
                        : Icons.arrow_forward_rounded,
                    onTap: opening
                        ? null
                        : last
                        ? () => unawaited(_practice())
                        : () => _change(index + 1),
                  ),
                  if (index > 0)
                    TextButton(
                      onPressed: opening ? null : () => _change(index - 1),
                      child: const UiText('Previous word'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
