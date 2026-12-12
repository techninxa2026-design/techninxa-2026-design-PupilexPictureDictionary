import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/haptic_prefs.dart';

import 'package:provider/provider.dart';

import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';
import '../widgets/pip_mascot.dart';
import '../theme/px_text.dart';
import '../widgets/picture_crop.dart';
import '../v3/transition/reviewed_bindings.dart';

import '../illustrations/vector_art.dart';
import '../worlds/mesh_object.dart';
import 'flashcards_screen.dart';
import 'result_screen.dart';

class MatchTile {
  final Word word;
  final bool picture;
  const MatchTile(this.word, this.picture);
  bool matches(MatchTile other) =>
      word.id == other.word.id && picture != other.picture;
}

List<MatchTile> memoryDeck(
  Iterable<Word> words,
  Set<String> approved, {
  Random? random,
  bool meshOnly = false,
  Reviewed2DTransition? reviewed2D,
}) {
  final rng = random ?? Random();
  final List<Word> chosen;
  if (reviewed2D != null) {
    chosen = <Word>[];
    final seen = <String>{}, ids=<String>{}, text=<String>{};
    final shuffled = words.toList()..shuffle(rng);
    for(final w in shuffled) {
      final image=reviewed2D.wordImage(w.id,gradedCapability:'recognition');
      if(image==null || ids.contains(w.id) || text.contains(normalizedText(w.text))) {continue;}
      final keys={'asset:${image.id}', 'sense:${image.senseId}', 'master:${image.masterHash}', for(final v in image.variants.values) 'bytes:${v.hash}'};
      if(keys.any(seen.contains)) {continue;}
      ids.add(w.id);text.add(normalizedText(w.text));seen.addAll(keys);chosen.add(w);
      if(chosen.length==6) {break;}
    }
  } else {
    chosen = distinctPracticeWords(
    words.where(
      (w) =>
          (meshOnly ? hasMeshObject(w) : w.hasPic || hasVectorArt(w)) &&
          approved.contains(w.id),
    ),
    limit: 6,
    random: rng,
  );
  }
  if (chosen.length != 6) return [];
  return [
    for (final w in chosen) ...[MatchTile(w, true), MatchTile(w, false)],
  ]..shuffle(rng);
}

class MemoryMatchScreen extends StatefulWidget {
  final List<Word> words;
  final Set<String> approved;
  final bool meshOnly;
  const MemoryMatchScreen({
    super.key,
    required this.words,
    required this.approved,
    this.meshOnly = false,
  });
  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  late final ProgressStore store;
  late final Repository repo;
  late List<MatchTile> deck;
  final matched = <int>{}, loaded = <int, bool>{};
  final Stopwatch watch = Stopwatch();
  Timer? flipTimer, tick;
  int? first, second;
  int moves = 0, xp = 0, round = 0, startingLevel = 1;
  bool finishing = false;
  SessionSummary? summary;
  @override
  void initState() {
    super.initState();
    store = context.read<ProgressStore>();
    repo = context.read<Repository>();
    _reset();
  }

  void _reset() {
    flipTimer?.cancel();
    tick?.cancel();
    watch
      ..stop()
      ..reset();
    deck = memoryDeck(widget.words, widget.approved, meshOnly: widget.meshOnly, reviewed2D:context.read<Reviewed2DTransition?>());
    matched.clear();
    loaded.clear();
    first = null;
    second = null;
    moves = 0;
    xp = 0;
    startingLevel = store.level;
    round++;
    finishing = false;
    summary = null;
    if (deck.isNotEmpty) {
      tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && !finishing && watch.isRunning) setState(() {});
      });
    }
  }

  bool get ready =>
      deck.isNotEmpty &&
      deck
          .asMap()
          .entries
          .where((e) => e.value.picture)
          .every((e) => loaded[e.key] == true);
  bool get failed => loaded.values.contains(false);
  void _decoded(int i, bool ok, int generation) {
    if (!mounted || round != generation || loaded[i] == ok) return;
    setState(() => loaded[i] = ok);
  }

  void _pick(int i) {
    if (!ready ||
        failed ||
        finishing ||
        matched.contains(i) ||
        first == i ||
        second != null) {
      return;
    }
    if (!watch.isRunning) watch.start();
    if (first == null) {
      HapticPrefs.play(context, PxHaptic.selection, enabled: store.haptics);
      setState(() => first = i);
      return;
    }
    final a = first!;
    setState(() {
      second = i;
      moves++;
    });
    if (deck[a].matches(deck[i])) {
      HapticPrefs.play(context, PxHaptic.medium, enabled: store.haptics);
      matched.addAll([a, i]);
      xp += 10;
      store.recordAnswer(deck[i].word, true, mode: 'memory', earnedXp: 10);
      setState(() {
        first = null;
        second = null;
      });
      if (matched.length == deck.length) unawaited(_finish());
    } else {
      HapticPrefs.play(context, PxHaptic.selection, enabled: store.haptics);
      flipTimer = Timer(const Duration(milliseconds: 750), () {
        if (mounted) {
          setState(() {
            first = null;
            second = null;
          });
        }
      });
    }
  }

  Future<void> _finish() async {
    if (finishing) return;
    setState(() => finishing = true);
    watch.stop();
    tick?.cancel();
    flipTimer?.cancel();
    // Matching is recognition, not an independent first-attempt recall test.
    store.finishSession(perfect: false, memoryWin: true);
    final badges = store.checkBadges(repo: repo);
    // Persist completion immediately, even if the route closes during the final pulse.
    final reveal = Future<void>.delayed(
      MotionPrefs.movement(
        context,
        MotionPrefs.cardFlip + MotionPrefs.memoryMatch,
      ),
    );
    await store.flush();
    await reveal;
    if (!mounted) return;
    setState(
      () => summary = SessionSummary(
        planned: 6,
        attempted: 6,
        correct: 6,
        skipped: 0,
        recovered: 0,
        xp: xp,
        elapsedSeconds: watch.elapsed.inSeconds,
        badges: badges,
        saveFailed: store.saveError != null,
        memoryMoves: moves,
        levelBefore: startingLevel,
        levelAfter: store.level,
        levelFraction: store.levelFraction,
      ),
    );
  }

  @override
  void dispose() {
    flipTimer?.cancel();
    tick?.cancel();
    watch.stop();
    unawaited(store.flush());
    super.dispose();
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
    return Scaffold(
      appBar: AppBar(title: const Text('Memory match')),
      body: SafeArea(
        child: deck.isEmpty
            ? const Center(
                child: EmptyState(
                  emoji: '🧩',
                  title: 'Six reviewed pictures required',
                  message: 'Choose a topic with six distinct approved images.',
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(PxTokens.s16),
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _metric('Moves', '$moves'),
                      _metric('Time', '${watch.elapsed.inSeconds}s'),
                      _metric('Pairs', '${matched.length ~/ 2}/6'),
                    ],
                  ),
                  const SizedBox(height: PxTokens.s12),
                  if (failed)
                    const Text(
                      'An illustration failed to load. Leave this round and check the resource pack.',
                    )
                  else if (!ready)
                    const Text('Loading the six reviewed illustrations…')
                  else
                    const Text(
                      'Turn over two cards to match a picture with its word.',
                    ),
                  const SizedBox(height: PxTokens.s12),
                  LayoutBuilder(
                    builder: (context, c) {
                      const cols = 3;
                      final width = (c.maxWidth - 16) / cols;
                      var height = width / .8;
                      // Keep all twelve cards in the 3-column grid, growing the rows
                      // to fit the longest word at the actual accessibility text scale.
                      final style = DefaultTextStyle.of(context).style
                          .merge(const TextStyle(fontWeight: FontWeight.w800));
                      for (final tile in deck.where((tile) => !tile.picture)) {
                        final measure = TextPainter(
                          text: TextSpan(text: tile.word.display, style: style),
                          textDirection: Directionality.of(context),
                          textScaler: MediaQuery.textScalerOf(context),
                        )..layout(maxWidth: max(1.0, width - 12));
                        height = max(height, measure.height + 20);
                        measure.dispose();
                      }
                      return GridView.count(
                        crossAxisCount: cols,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: width / height,
                        children: [
                          for (var i = 0; i < deck.length; i++) _tile(i),
                        ],
                      );
                    },
                  ),
                  if (finishing)
                    const Center(child: CircularProgressIndicator()),
                ],
              ),
      ),
    );
  }

  Widget _metric(String label, String value) => Semantics(
    label: '$label $value',
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: PxText.label),
        Text(value, style: PxText.numeral.copyWith(fontSize: 24)),
      ],
    ),
  );
  Widget _tile(int i) {
    final t = deck[i],
        face = first == i || second == i || matched.contains(i),
        generation = round;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: matched.contains(i) ? 1 : 0),
      duration: MotionPrefs.movement(context, MotionPrefs.memoryMatch),
      builder: (context, v, child) {
        final pulse = reduceMotion(context) ? 0.0 : sin(pi * v) * .32;
        return Stack(
          fit: StackFit.expand,
          children: [
            child!,
            if (pulse > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: PxTokens.correct.withValues(alpha: pulse),
                      borderRadius: BorderRadius.circular(PxTokens.md),
                      border: Border.all(
                        color: PxTokens.correct,
                        width: 3 * pulse / .32,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: BouncyTap(
        key: ValueKey('memory:tile:$i'),
        onTap:
            ready &&
                !failed &&
                !finishing &&
                !matched.contains(i) &&
                second == null
            ? () => _pick(i)
            : null,
        semanticLabel: matched.contains(i)
            ? 'Matched card ${i + 1}, ${t.picture ? 'picture' : 'word'}'
            : face
            ? (t.picture ? 'Revealed picture' : 'Word ${t.word.text}')
            : 'Hidden card ${i + 1}',
        child: TweenAnimationBuilder<double>(
          key: ValueKey((round, i)),
          tween: Tween(begin: 0, end: face ? 1 : 0),
          duration: reduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 360),
          builder: (context, v, _) {
            final show = v >= .5;
            return AnimatedOpacity(
              opacity: matched.contains(i) && v >= 1 ? .50 : 1,
              duration: MotionPrefs.fade(context, MotionPrefs.memoryMatch),
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0012)
                  ..rotateY(pi * v),
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(show ? pi : 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: ExcludeSemantics(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Keep the image mounted and decode it even while hidden.
                          if (t.picture)
                            PictureCrop(
                              key: ValueKey((round, i, 'picture')),
                              topic: repo.topicOfWord(t.word),
                              word: t.word,
                              aspect: .8,
                              radius: 14,
                              meshOnly: widget.meshOnly,
                              onReady: (ok) => _decoded(i, ok, generation),
                            )
                          else
                            ExcludeSemantics(
                              excluding: !show,
                              child: ColoredBox(
                                color: context.cardColor,
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: Text(
                                      t.word.display,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (!show)
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: PxTokens.indigoGradient,
                              ),
                              child: Center(
                                child: PipMascot(size: 48, animate: false),
                              ),
                            ),
                          if (show && matched.contains(i))
                            Align(
                              alignment: Alignment.topRight,
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  color: PX.good,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
