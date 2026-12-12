import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';
import '../theme/px_text.dart';
import '../widgets/px_progress.dart';
import '../widgets/picture_crop.dart';
import '../v3/transition/reviewed_bindings.dart';

import '../illustrations/vector_art.dart';
import '../worlds/mesh_object.dart';
import 'result_screen.dart';

List<Word> distinctPracticeWords(
  Iterable<Word> words, {
  int limit = 10,
  math.Random? random,
}) {
  final pool = words.toList()..shuffle(random ?? math.Random());
  final ids = <String>{}, texts = <String>{}, out = <Word>[];
  for (final w in pool) {
    if (out.length >= limit) break;
    if (ids.contains(w.id) || texts.contains(normalizedText(w.text))) continue;
    ids.add(w.id);
    texts.add(normalizedText(w.text));
    out.add(w);
  }
  return out;
}

class FlashcardsScreen extends StatefulWidget {
  final List<Word> words;
  final Set<String> approved;
  final bool meshOnly;
  const FlashcardsScreen({
    super.key,
    required this.words,
    required this.approved,
    this.meshOnly = false,
  });
  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  late final ProgressStore store;
  late final Repository repo;
  late final Speaker speaker;
  late List<Word> deck;
  final missed = <Word>[];
  int index = 0,
      firstCount = 0,
      correct = 0,
      recovered = 0,
      xp = 0,
      combo = 0,
      skipped = 0,
      bestCombo = 0;
  bool flipped = false,
      ready = false,
      audioReady = false,
      busy = false,
      finishing = false,
      cueBeforeReveal = false;
  int round = 0, startingLevel = 1;
  double swipeOffset = 0;
  bool get canSwipe => !busy && !finishing && flipped && cueBeforeReveal;
  void _drag(double delta) {
    if (canSwipe) {
      setState(
        () =>
            swipeOffset = (swipeOffset + delta).clamp(-180.0, 180.0).toDouble(),
      );
    }
  }

  void _endDrag(double velocity) {
    if (!canSwipe) return;
    final distance = swipeOffset;
    final accepted = distance.abs() >= 72 || velocity.abs() > 300;
    setState(() => swipeOffset = 0);
    if (accepted) {
      unawaited(_rate(distance.abs() >= 72 ? distance > 0 : velocity > 0));
    }
  }

  late Stopwatch watch;
  SessionSummary? summary;
  @override
  void initState() {
    super.initState();
    store = context.read<ProgressStore>();
    repo = context.read<Repository>();
    speaker = context.read<Speaker>();
    _reset();
  }

  void _reset() {
    startingLevel = store.level;
    deck = distinctPracticeWords(widget.words);
    firstCount = deck.length;
    index = 0;
    correct = 0;
    recovered = 0;
    xp = 0;
    combo = 0;
    bestCombo = 0;
    missed.clear();
    skipped = 0;
    flipped = false;
    ready = false;
    audioReady = false;
    cueBeforeReveal = false;
    busy = false;
    finishing = false;
    summary = null;
    round++;
    swipeOffset = 0;
    watch = Stopwatch()..start();
  }

  bool get retry => index >= firstCount;
  Word get word => deck[index];
  bool get picture {
    final reviewed = context.read<Reviewed2DTransition?>();
    if (reviewed != null) {
      return reviewed.wordImage(word.id, gradedCapability:'recognition') != null;
    }
    return (widget.meshOnly
          ? hasMeshObject(word)
          : word.hasPic || hasVectorArt(word)) &&
      widget.approved.contains(word.id);
  }
  @override
  void dispose() {
    watch.stop();
    unawaited(speaker.stop());
    unawaited(store.flush());
    super.dispose();
  }

  Future<void> _hear({bool slow = false}) async {
    final w = word, id = w.id, turn = index, generation = round;
    await speaker.say(w.speech, slow: slow);
    if (!mounted ||
        summary != null ||
        round != generation ||
        index != turn ||
        word.id != id) {
      return;
    }
    setState(() => audioReady = speaker.available);
    if (!speaker.available) {
      showSnack(
        context,
        'English voice unavailable. Reveal the card to study it.',
      );
    }
  }

  void _flip() {
    if (busy || finishing) return;
    speaker.tap();
    setState(() {
      if (!flipped) cueBeforeReveal = cueBeforeReveal || ready || audioReady;
      flipped = !flipped;
    });
  }

  Future<void> _rate(bool known, {bool ungraded = false}) async {
    if (busy || !flipped || finishing || (!ungraded && !cueBeforeReveal)) {
      return;
    }
    setState(() {
      busy = true;
      swipeOffset = 0;
    });
    final w = word;
    // Self-rated recall is recorded once per original word; retries are practice only.
    if (ungraded) {
      store.markSeen(w);
      if (!retry) {
        skipped++;
        combo = 0;
      }
    } else if (!retry) {
      if (known) {
        correct++;
        combo++;
        bestCombo = math.max(bestCombo, combo);
        final gain = 10 + (combo % 3 == 0 ? 5 : 0);
        xp += gain;
        store.recordAnswer(w, true, mode: 'flashcard', earnedXp: gain);
      } else {
        combo = 0;
        missed.add(w);
        store.recordAnswer(w, false, mode: 'flashcard');
      }
    } else if (known) {
      recovered++;
    }
    if (index + 1 == firstCount) deck.addAll(missed);
    if (index + 1 >= deck.length) {
      finishing = true;
      watch.stop();
      final perfect = correct == firstCount,
          bonus = perfect && firstCount >= 5 ? 20 : 0;
      xp += bonus;
      if (firstCount > skipped) {
        store.finishSession(perfect: perfect, bonusXp: bonus);
      }
      final badges = store.checkBadges(repo: repo);
      await speaker.stop();
      await store.flush();
      if (!mounted) return;
      setState(
        () => summary = SessionSummary(
          planned: firstCount,
          attempted: firstCount - skipped,
          correct: correct,
          skipped: skipped,
          recovered: recovered,
          xp: xp,
          bestCombo: bestCombo,
          elapsedSeconds: watch.elapsed.inSeconds,
          badges: badges,
          saveFailed: store.saveError != null,
          levelBefore: startingLevel,
          levelAfter: store.level,
          levelFraction: store.levelFraction,
        ),
      );
      return;
    }
    await speaker.stop();
    if (!mounted) return;
    setState(() {
      index++;
      flipped = false;
      ready = false;
      audioReady = false;
      cueBeforeReveal = false;
      busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (summary != null) {
      return ResultScreen(
        key: ValueKey(round),
        summary: summary!,
        onAgain: () => setState(_reset),
        onDone: () => Navigator.pop(context),
      );
    }
    if (deck.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Flashcards')),
        body: const Center(
          child: EmptyState(
            emoji: '📚',
            title: 'No words available',
            message: 'Choose another topic.',
          ),
        ),
      );
    }
    final w = word, generation = round;
    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PxTokens.s20),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatPill(
                  emoji: '📚',
                  text: retry ? 'Mistake review' : '${index + 1}/$firstCount',
                ),
                StatPill(emoji: '⚡', text: '$xp XP'),
              ],
            ),
            const SizedBox(height: PxTokens.s12),
            PxProgressBar(
              value: (index / firstCount).clamp(0.0, 1.0).toDouble(),
            ),
            const SizedBox(height: PxTokens.s20),
            Text(
              flipped ? 'Did you remember it?' : 'Recall the word, then reveal',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 14),
            GestureDetector(
              key: const ValueKey('flashcard:swipe'),
              onHorizontalDragUpdate: canSwipe
                  ? (d) => _drag(d.delta.dx)
                  : null,
              onHorizontalDragEnd: canSwipe
                  ? (d) => _endDrag(d.primaryVelocity ?? 0)
                  : null,
              onHorizontalDragCancel: canSwipe
                  ? () => setState(() => swipeOffset = 0)
                  : null,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  for (var depth = 2; depth >= 1; depth--)
                    if (index + depth < deck.length)
                      Positioned.fill(
                        child: Transform.translate(
                          offset: Offset(0, depth * 14.0),
                          child: Transform.scale(
                            key: ValueKey('flashcard:depth:$depth'),
                            scale: 1 - depth * .06,
                            alignment: Alignment.topCenter,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: PxTokens.tonal(
                                  Theme.of(context).brightness,
                                ),
                                border: Border.all(
                                  color: PxTokens.outline(
                                    Theme.of(context).brightness,
                                  ),
                                ),
                                borderRadius: BorderRadius.circular(
                                  PxTokens.lg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: math.min(2, deck.length - index - 1) * 14.0,
                    ),
                    child: Transform.translate(
                      offset: Offset(
                        MotionPrefs.reduced(context) ? 0 : swipeOffset * .55,
                        0,
                      ),
                      child: Transform.rotate(
                        angle: MotionPrefs.reduced(context)
                            ? 0
                            : swipeOffset / 1800,
                        child: BouncyTap(
                          onTap: busy ? null : _flip,
                          semanticLabel: flipped
                              ? 'Hide answer'
                              : 'Reveal answer',
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey((round, index)),
                            tween: Tween(begin: 0, end: flipped ? math.pi : 0),
                            duration: MotionPrefs.movement(
                              context,
                              MotionPrefs.cardFlip,
                            ),
                            builder: (context, angle, _) {
                              final back = angle >= math.pi / 2;
                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, .0012)
                                  ..rotateY(angle),
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..rotateY(back ? math.pi : 0),
                                  child: PxCard(
                                    radius: 28,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minHeight: 210,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          if (back) ...[
                                            Text(
                                              w.display,
                                              textAlign: TextAlign.center,
                                              style: PxText.titleL,
                                            ),
                                            const SizedBox(height: PxTokens.s8),
                                            Text(
                                              w.kind,
                                              style: TextStyle(
                                                color: context.subtle,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: PxTokens.s12,
                                            ),
                                            Wrap(
                                              alignment: WrapAlignment.center,
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                IconButton.filledTonal(
                                                  tooltip: 'Hear pronunciation',
                                                  onPressed: busy
                                                      ? null
                                                      : () =>
                                                            unawaited(_hear()),
                                                  icon: const Icon(
                                                    Icons.volume_up_rounded,
                                                  ),
                                                ),
                                                IconButton.filledTonal(
                                                  tooltip: 'Slow pronunciation',
                                                  onPressed: busy
                                                      ? null
                                                      : () => unawaited(
                                                          _hear(slow: true),
                                                        ),
                                                  icon: const Icon(
                                                    Icons
                                                        .slow_motion_video_rounded,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ] else if (picture)
                                            Stack(
                                              children: [
                                                PictureCrop(
                                                  key: ValueKey(w.id),
                                                  topic: repo.topicOfWord(w),
                                                  word: w,
                                                  aspect: 1.5,
                                                  ring: true,
                                                  meshOnly: widget.meshOnly,
                                                  onReady: (ok) {
                                                    if (mounted &&
                                                        round == generation &&
                                                        index < deck.length &&
                                                        word.id == w.id &&
                                                        ready != ok) {
                                                      setState(
                                                        () => ready = ok,
                                                      );
                                                    }
                                                  },
                                                ),
                                                Positioned.fill(
                                                  child: IgnorePointer(
                                                    child: DecoratedBox(
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              PxTokens.md,
                                                            ),
                                                        border: Border.all(
                                                          color: PxTokens.coral,
                                                          width: 3,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            )
                                          else
                                            Icon(
                                              Icons.record_voice_over_rounded,
                                              size: 70,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                          const SizedBox(height: PxTokens.s12),
                                          Text(
                                            back
                                                ? 'Tap to hide'
                                                : 'Tap to reveal',
                                            style: TextStyle(
                                              color: context.subtle,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (swipeOffset.abs() > 12)
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 12,
                      child: IgnorePointer(
                        child: Semantics(
                          liveRegion: true,
                          child: Container(
                            padding: const EdgeInsets.all(PxTokens.s12),
                            decoration: BoxDecoration(
                              color: PxTokens.feedback(
                                Theme.of(context).brightness,
                                swipeOffset > 0,
                              ),
                              borderRadius: BorderRadius.circular(PxTokens.md),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  swipeOffset > 0
                                      ? Icons.check_rounded
                                      : Icons.refresh_rounded,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    swipeOffset > 0
                                        ? 'Got it'
                                        : 'Still learning',
                                    style: PxText.titleM,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: PxTokens.s12),
            if (!flipped)
              OutlinedButton.icon(
                onPressed: busy ? null : () => unawaited(_hear()),
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text('Hear pronunciation'),
              ),
            if (!picture && !audioReady && !flipped)
              const Text(
                'You can listen first, or reveal the word for self-study.',
                textAlign: TextAlign.center,
              ),
            if (flipped) ...[
              if (cueBeforeReveal) ...[
                const SizedBox(height: PxTokens.s8),
                const Text(
                  'Swipe left to practise again, right when you remember it.',
                  textAlign: TextAlign.center,
                  style: PxText.label,
                ),
                const SizedBox(height: PxTokens.s12),
                PxButton(
                  label: 'Still learning',
                  outlined: true,
                  onTap: busy ? null : () => unawaited(_rate(false)),
                ),
                const SizedBox(height: PxTokens.s8),
                PxButton(
                  label: 'Got it',
                  color: PX.good,
                  onTap: busy ? null : () => unawaited(_rate(true)),
                ),
              ] else ...[
                const Text(
                  'Self-study: no recall cue was available before revealing. No grade or XP will be recorded.',
                ),
                const SizedBox(height: PxTokens.s8),
                PxButton(
                  label: 'Next card',
                  onTap: busy
                      ? null
                      : () => unawaited(_rate(false, ungraded: true)),
                ),
              ],
            ],
            if (finishing) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
