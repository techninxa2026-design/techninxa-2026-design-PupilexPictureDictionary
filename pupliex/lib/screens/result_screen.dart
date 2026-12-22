import '../l10n/ui_text.dart';
import 'package:confetti/confetti.dart';

import '../theme/haptic_prefs.dart';

import 'package:flutter/physics.dart';
import 'package:provider/provider.dart';

import '../theme/motion_prefs.dart';
import '../widgets/px_progress.dart';

import 'package:material_ui/material_ui.dart';

import '../core/progress_store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/px_button.dart' as px;
import '../widgets/pip_mascot.dart';

/// Immutable snapshot; rendering results never awards XP or mutates progress.
class SessionSummary {
  final int planned,
      attempted,
      correct,
      skipped,
      recovered,
      xp,
      elapsedSeconds,
      bestCombo;
  final bool timedOut, saveFailed;
  final int? levelBefore, levelAfter, memoryMoves;
  final double? levelFraction;
  final List<BadgeDef> badges;
  SessionSummary({
    required this.planned,
    required this.attempted,
    required this.correct,
    required this.skipped,
    required this.recovered,
    required this.xp,
    required this.elapsedSeconds,
    this.bestCombo = 0,
    this.timedOut = false,
    this.saveFailed = false,
    this.levelBefore,
    this.levelAfter,
    this.levelFraction,
    this.memoryMoves,
    List<BadgeDef> badges = const [],
  }) : badges = List.unmodifiable(badges);
  bool get leveledUp =>
      levelBefore != null && levelAfter != null && levelAfter! > levelBefore!;
  int get wrong => attempted - correct;
  int get remaining =>
      (planned - attempted - skipped).clamp(0, planned).toInt();
  double get accuracy => attempted == 0 ? 0 : correct / attempted;
  int get stars => attempted == 0
      ? 0
      : accuracy >= .9
      ? 3
      : accuracy >= .6
      ? 2
      : 1;
  bool get perfect => memoryMoves == null && planned > 0 && correct == planned;
}

class ResultScreen extends StatefulWidget {
  final SessionSummary summary;
  final VoidCallback onAgain, onDone;
  const ResultScreen({
    super.key,
    required this.summary,
    required this.onAgain,
    required this.onDone,
  });
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with WidgetsBindingObserver {
  late final ConfettiController _confetti = ConfettiController(
    duration: widget.summary.leveledUp
        ? MotionPrefs.levelUp
        : PxTokens.celebrate,
  );
  bool _celebrated = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _confetti.stop();
  }

  final _playedStars = <int>{};
  final _playedRewards = <String>{};
  void _rewardHaptic(String id) {
    if (!mounted || !_playedRewards.add(id)) return;
    HapticPrefs.play(
      context,
      PxHaptic.medium,
      enabled: context.read<ProgressStore?>()?.haptics ?? false,
    );
  }

  void _starHaptic(int index) {
    if (!mounted || index >= widget.summary.stars || !_playedStars.add(index)) {
      return;
    }
    if (!reduceMotion(context)) {
      HapticPrefs.play(
        context,
        PxHaptic.light,
        enabled: context.read<ProgressStore?>()?.haptics ?? false,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_celebrated) {
      _celebrated = true;
      if ((widget.summary.leveledUp ||
              widget.summary.attempted > 0 && widget.summary.accuracy >= .6) &&
          !reduceMotion(context)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && MotionPrefs.canRepeat(context)) _confetti.play();
        });
      }
    }
    if (!MotionPrefs.canRepeat(context)) _confetti.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.summary, reduce = reduceMotion(context);
    final heading = s.memoryMoves != null
        ? 'All six pairs matched!'
        : s.attempted == 0
        ? 'No graded answers yet'
        : s.perfect
        ? 'Amazing work!'
        : s.timedOut
        ? 'Time is up!'
        : 'Great practice!';
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: UiText(
          s.memoryMoves != null ? 'Memory match results' : 'Session results',
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(PxTokens.s20),
              children: [
                const SizedBox(height: PxTokens.s8),
                Center(
                  child: PipMascot(
                    mood: s.accuracy >= .6 ? PipMood.cheer : PipMood.encourage,
                    size: 64,
                    animate: false,
                  ),
                ),
                Semantics(
                  label: uiArgs(context,'{a} out of 3 stars',[s.stars]),
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: reduce ? 1 : 0, end: 1),
                              duration: MotionPrefs.movement(
                                context,
                                MotionPrefs.resultStar +
                                    MotionPrefs.resultStarStagger * i,
                              ),
                              curve: Interval(
                                i * 150 / (450 + i * 150),
                                1,
                                curve: const _ResultStarSpring(),
                              ),
                              onEnd: () => _starHaptic(i),
                              builder: (context, value, child) =>
                                  Transform.scale(scale: value, child: child),
                              child: Icon(
                                i < s.stars
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: i < s.stars
                                    ? PX.sun
                                    : Theme.of(context).colorScheme.outline,
                                size: 40,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: PxTokens.s20),
                UiText(
                  heading,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: PxTokens.s8),
                UiText(
                  s.attempted == 0
                      ? 'Try a mode with available learning resources.'
                      : s.memoryMoves != null
                      ? 'You matched every picture with its word.'
                      : s.perfect
                      ? 'You remembered every word on your first try.'
                      : 'Every attempt helps build your vocabulary.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: PxTokens.s20),
                if (s.memoryMoves == null)
                      StatPill(
                        icon: Icons.track_changes_rounded,
                        text: uiArgs(context,'{a}% accuracy',[(s.accuracy*100).round()]),
                        color: PX.accent,
                      ),
                    StatPill(
                      icon: Icons.check_circle_outline_rounded,
                      text: s.memoryMoves != null
                          ? '6 pairs matched'
                          : uiArgs(context,'{a}/{b} correct',[s.correct,s.attempted]),
                      color: PX.good,
                    ),
                    StatPill(
                      icon: Icons.menu_book_rounded,
                      text: uiArgs(context,'{a} words practised',[s.attempted]),
                      color: PX.accent,
                    ),
                    StatPill(
                      icon: Icons.local_fire_department_rounded,
                      text: uiArgs(context,'{a} best combo',[s.bestCombo]),
                      color: PX.coral,
                    ),
                    StatPill(
                      icon: Icons.timer_outlined,
                      text: '${s.elapsedSeconds}s',
                      color: PX.sun,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (s.memoryMoves == null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UiText(
                        'Session breakdown',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      _line('First-attempt mistakes', s.wrong),
                      _line('Words recovered on retry', s.recovered),
                      _line('Resource skips (ungraded)', s.skipped),
                      _line('Unanswered questions', s.remaining),
                      if (s.timedOut)
                        const Padding(
                          padding: EdgeInsets.only(top: PxTokens.s8),
                          child: UiText(
                            'Time limit reached. Earned progress is kept.',
                          ),
                        ),
                    ],
                  ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(PxTokens.s24),
                  decoration: const BoxDecoration(
                    gradient: PxTokens.indigoGradient,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                      bottom: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    children: [
                      const UiText(
                        'Experience earned',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: PxTokens.s8),
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: reduce ? s.xp : 0, end: s.xp),
                        duration: reduce
                            ? Duration.zero
                            : const Duration(milliseconds: 800),
                        builder: (context, value, _) => FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '+$value XP',
                            style: PxText.numeral.copyWith(color: Colors.white),
                          ),
                        ),
                      ),
                      if (s.levelFraction != null && s.levelAfter != null) ...[
                        const SizedBox(height: PxTokens.s12),
                        PxRing(
                          value: s.levelFraction!,
                          color: PxTokens.sun,
                          size: 60,
                          trackColor: Colors.white.withValues(alpha: .68),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: FittedBox(
                              child: Text(
                                '${s.levelAfter}',
                                style: PxText.titleL.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: PxTokens.s4),
                        Text(
                          uiArgs(context,'Level {a}',[s.levelAfter]),
                          style: PxText.bodyM.copyWith(color: Colors.white),
                        ),
                      ],
                    ],
                  ),
                ),
                if (s.leveledUp) ...[
                  const SizedBox(height: PxTokens.s12),
                  _RewardReveal(
                    duration: MotionPrefs.levelUp,
                    onEnd: () => _rewardHaptic('level'),
                    child: Container(
                      padding: const EdgeInsets.all(PxTokens.s16),
                      decoration: BoxDecoration(
                        color: PxTokens.tonal(Theme.of(context).brightness),
                        borderRadius: BorderRadius.circular(PxTokens.md),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.trending_up_rounded,
                            color: PxTokens.mint,
                          ),
                          const SizedBox(width: PxTokens.s8),
                          Expanded(
                            child: Text(
                              uiArgs(context,'Level up! Level {a}',[s.levelAfter]),
                              style: PxText.titleM,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    if (s.memoryMoves != null)
                      StatPill(
                        icon: Icons.touch_app_rounded,
                        text: uiArgs(context,'{a} moves',[s.memoryMoves]),
                        color: PX.accent,
                      ),
                    if (s.badges.isNotEmpty) ...[
                  const SectionTitle('New achievements'),
                  for (final (index, b) in s.badges.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: PxTokens.s8),
                      child: _RewardReveal(
                        duration: MotionPrefs.badgeUnlock,
                        delay: Duration(milliseconds: index * 90),
                        onEnd: () => _rewardHaptic(b.id),
                        child: PxCard(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                b.emoji,
                                style: const TextStyle(fontSize: 30),
                                textScaler: TextScaler.noScaling,
                              ),
                              const SizedBox(width: PxTokens.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    UiText(b.title, style: PxText.titleM),
                                    UiText(b.desc),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
                if (s.saveFailed)
                  const Padding(
                    padding: EdgeInsets.only(top: PxTokens.s12),
                    child: UiText(
                      'Progress could not be confirmed saved. Check device storage.',
                    ),
                  ),
                const SizedBox(height: PxTokens.s20),
                px.PxButton(
                  label: s.memoryMoves != null
                      ? 'Play again'
                      : 'Practice again',
                  variant: px.PxButtonVariant.tonal,
                  icon: Icons.replay_rounded,
                  onTap: widget.onAgain,
                ),
                const SizedBox(height: PxTokens.s8),
                px.PxButton(label: 'Done', onTap: widget.onDone),
              ],
            ),
            if (!reduce)
              Align(
                alignment: Alignment.topCenter,
                child: IgnorePointer(
                  child: ConfettiWidget(
                    confettiController: _confetti,
                    blastDirectionality: BlastDirectionality.explosive,
                    numberOfParticles: 18,
                    emissionFrequency: .04,
                    gravity: .15,
                    shouldLoop: false,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, int value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: UiText(label)),
        Text('$value', style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

class _RewardReveal extends StatelessWidget {
  final Duration duration, delay;
  final Widget child;
  final VoidCallback? onEnd;
  const _RewardReveal({
    required this.duration,
    required this.child,
    this.delay = Duration.zero,
    this.onEnd,
  });
  @override
  Widget build(BuildContext context) {
    final reduced = MotionPrefs.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1 : 0, end: 1),
      duration: MotionPrefs.movement(context, duration + delay),
      curve: Interval(
        delay.inMilliseconds / (duration + delay).inMilliseconds,
        1,
      ),
      onEnd: onEnd,
      builder: (context, v, c) {
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - v)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PxTokens.md),
              child: Stack(
                children: [
                  c!,
                  if (!reduced && v < 1)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: FractionallySizedBox(
                          alignment: Alignment(-1 + 2 * v, 0),
                          widthFactor: .24,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.white.withValues(alpha: .24),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _ResultStarSpring extends Curve {
  const _ResultStarSpring();
  static final _simulation = SpringSimulation(PxTokens.springBouncy, 0, 1, 0);
  @override
  double transformInternal(double t) =>
      _simulation.x(t * .45) / _simulation.x(.45);
}
