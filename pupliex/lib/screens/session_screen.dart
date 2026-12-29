import '../l10n/ui_text.dart';
import '../l10n/generated/app_localizations.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/haptic_prefs.dart';

import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/quiz.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';
import '../theme/px_text.dart';
import '../widgets/px_button.dart' as px;
import '../widgets/px_progress.dart';
import '../widgets/pip_mascot.dart';
import 'question_views.dart';
import 'result_screen.dart';

/// Creates a new immutable question list for every replay. Use the same
/// approved-picture and audio policy as the engine that generated the questions.
typedef QuestionFactory = List<Question> Function();

class SessionScreen extends StatefulWidget {
  final SessionBuilder builder;
  final QuestionFactory questions;
  final String title;
  final bool timed;
  final Duration timeLimit;
  final DateTime Function()? clock;
  final int? requestedQuestions;
  const SessionScreen({
    super.key,
    required this.builder,
    required this.questions,
    this.title = 'Practice',
    this.timed = false,
    this.timeLimit = const Duration(seconds: 60),
    this.clock,
    this.requestedQuestions,
  });
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen>
    with WidgetsBindingObserver {
  late SessionRun run;
  late DateTime started;
  late Speaker speaker;
  final scroll = ScrollController();
  Timer? timer, autoAdvance;
  SessionSummary? summary;
  bool? feedback;
  int lastGain = 0, round = 0, seconds = 0, bestCombo = 0, startingLevel = 1;
  bool finishing = false, leaving = false, exitDialog = false;
  DateTime get now => widget.clock?.call() ?? DateTime.now();
  bool get expired =>
      widget.timed && !now.isBefore(started.add(widget.timeLimit));
  bool get accepting =>
      !finishing && !leaving && summary == null && !run.done && !run.answered;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    speaker = context.read<Speaker>();
    _reset();
  }

  void _reset() {
    timer?.cancel();
    autoAdvance?.cancel();
    bestCombo = 0;
    startingLevel = widget.builder.store.level;
    run = SessionRun(
      widget.builder.store,
      widget.builder.repo,
      widget.questions(),
    );
    started = now;
    seconds = widget.timeLimit.inSeconds.clamp(0, 86400).toInt();
    summary = null;
    feedback = null;
    lastGain = 0;
    finishing = false;
    round++;
    if (widget.timed && !run.done) {
      timer = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
    }
  }

  void _tick() {
    if (!widget.timed || !mounted || finishing || summary != null || leaving) {
      return;
    }
    if (expired) {
      unawaited(_finish(timedOut: true));
      return;
    }
    final remaining =
        (started.add(widget.timeLimit).difference(now).inMilliseconds / 1000)
            .ceil()
            .clamp(0, 86400)
            .toInt();
    if (remaining != seconds) setState(() => seconds = remaining);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _tick();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(speaker.stop());
      unawaited(widget.builder.store.flush());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    autoAdvance?.cancel();
    scroll.dispose();
    unawaited(speaker.stop());
    unawaited(widget.builder.store.flush());
    super.dispose();
  }

  void _answer(bool correct) {
    if (!accepting) return;
    if (expired) {
      unawaited(_finish(timedOut: true));
      return;
    }
    final before = run.earnedXp;
    if (!run.answer(correct)) return;
    if (correct && run.combo >= 3) {
      HapticPrefs.play(
        context,
        PxHaptic.selection,
        enabled: widget.builder.store.haptics,
      );
    }
    setState(() {
      feedback = correct;
      lastGain = run.earnedXp - before;
      bestCombo = math.max(bestCombo, run.combo);
    });
    if (widget.builder.store.autoSpeak) {
      unawaited(speaker.say(run.current!.word.speech));
    }
    if (widget.timed) {
      autoAdvance?.cancel();
      autoAdvance = Timer(const Duration(milliseconds: 800), () {
        if (mounted && !exitDialog) _continue();
      });
    }
  }

  void _skip() {
    if (!accepting) return;
    if (expired) {
      unawaited(_finish(timedOut: true));
      return;
    }
    if (!run.skip()) return;
    unawaited(speaker.stop());
    _nextView();
  }

  void _continue() {
    if (finishing || summary != null || leaving) return;
    if (expired) {
      unawaited(_finish(timedOut: true));
      return;
    }
    if (!run.advance()) return;
    autoAdvance?.cancel();
    unawaited(speaker.stop());
    _nextView();
  }

  void _nextView() {
    setState(() {
      feedback = null;
      lastGain = 0;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
    if (run.done) unawaited(_finish());
  }

  Future<void> _finish({bool timedOut = false}) async {
    if (finishing || leaving || summary != null) return;
    setState(() => finishing = true);
    timer?.cancel();
    autoAdvance?.cancel();
    final badges = run.finish(
      timed: widget.timed,
      timedSuccess: widget.timed && !timedOut,
    );
    final elapsed = now
        .difference(started)
        .inSeconds
        .clamp(
          0,
          widget.timed
              ? widget.timeLimit.inSeconds.clamp(0, 2147483647).toInt()
              : 2147483647,
        )
        .toInt();
    await speaker.stop();
    await widget.builder.store.flush();
    if (!mounted || leaving) return;
    final value = SessionSummary(
      planned: run.initialCount,
      attempted: run.attempted,
      correct: run.correctFirst,
      skipped: run.skippedInitial,
      recovered: run.retryCorrect,
      xp: run.earnedXp,
      elapsedSeconds: elapsed,
      bestCombo: bestCombo,
      timedOut: timedOut,
      saveFailed: widget.builder.store.saveError != null,
      badges: badges,
      levelBefore: startingLevel,
      levelAfter: widget.builder.store.level,
      levelFraction: widget.builder.store.levelFraction,
    );
    setState(() => summary = value);
    if (value.perfect && !value.leveledUp && badges.isEmpty) {
      speaker.celebrate();
    }
  }

  void _again() {
    if (summary == null || leaving) return;
    setState(_reset);
  }

  Future<void> _leave() async {
    if (leaving || exitDialog) return;
    if (summary == null && !run.done && !finishing) {
      exitDialog = true;
      final yes = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const UiText('Keep going?'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PipMascot(mood: PipMood.encourage, size: 72, animate: false),
              UiText(
                'Your recorded answers and earned XP are kept. This session will end.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const UiText('Keep learning'),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const UiText('Leave'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      exitDialog = false;
      if (yes != true) {
        if (widget.timed && feedback != null) _continue();
        return;
      }
    }
    setState(() => leaving = true);
    timer?.cancel();
    autoAdvance?.cancel();
    await speaker.stop();
    await widget.builder.store.flush();
    if (!mounted) return;
    // Allow PopScope to rebuild before requesting the route pop.
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final content = s != null
        ? ResultScreen(
            key: ValueKey(round),
            summary: s,
            onAgain: _again,
            onDone: () => unawaited(_leave()),
          )
        : Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s12,
                      PxTokens.s8,
                      PxTokens.s20,
                      6,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: uiText(context,'Close practice'),
                          style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => unawaited(_leave()),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        const SizedBox(width: PxTokens.s8),
                        Expanded(
                          child: PxProgressBar(
                            value: run.initialCount == 0
                                ? 0
                                : run.initialResolved / run.initialCount,
                            combo: run.combo,
                          ),
                        ),
                        const SizedBox(width: PxTokens.s12),
                        if (widget.timed)
                          Text(
                            '${seconds}s',
                            semanticsLabel: '$seconds seconds remaining',
                            style: PxText.numeral.copyWith(
                              fontSize: 20,
                              color: seconds < 10
                                  ? PxTokens.coral
                                  : PxTokens.ink(Theme.of(context).brightness),
                            ),
                          )
                        else if (run.combo >= 3)
                          TweenAnimationBuilder<double>(
                            key: ValueKey(run.combo),
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: MotionPrefs.movement(
                              context,
                              MotionPrefs.comboPop,
                            ),
                            builder: (context, v, child) => Transform.scale(
                              scale:
                                  1 +
                                  (reduceMotion(context)
                                      ? 0
                                      : .3 * math.sin(math.pi * v)),
                              child: child,
                            ),
                            child: Semantics(
                              label: uiArgs(context,'{a} correct in a row',[run.combo]),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: PxTokens.coral,
                                  ),
                                  Text('${run.combo}', style: PxText.titleM),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s20,
                      0,
                      PxTokens.s20,
                      PxTokens.s8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            run.isRetry
                                ? 'Mistake review'
                                : '${widget.title} · ${run.initialResolved}/${run.initialCount}',
                            style: PxText.label,
                          ),
                        ),
                        Text('${run.earnedXp} XP', style: PxText.label),
                      ],
                    ),
                  ),
                  if (widget.requestedQuestions != null &&
                      run.initialCount > 0 &&
                      run.initialCount < widget.requestedQuestions!)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: PxTokens.s20, vertical: 4),
                      child: Text(
                        AppLocalizations.of(context).shortMixedQuiz(
                          run.initialCount, widget.requestedQuestions!,
                        ),
                        key: const ValueKey('short-mixed-quiz'),
                        style: Theme.of(context).textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Expanded(
                    child: finishing
                        ? const Center(child: CircularProgressIndicator())
                        : run.current == null
                        ? Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(PxTokens.s20),
                              child: Column(
                                children: [
                                  const EmptyState(
                                    emoji: '📘',
                                    title: 'No questions available',
                                    message: 'Choose a different topic or enable the required learning resources.',
                                  ),
                                  PxButton(
                                    label: 'Done',
                                    onTap: () => unawaited(_leave()),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            controller: scroll,
                            padding: const EdgeInsets.fromLTRB(
                              PxTokens.s20,
                              PxTokens.s12,
                              PxTokens.s20,
                              PxTokens.s20,
                            ),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            child: AnimatedSwitcher(
                              duration: MotionPrefs.fade(
                                context,
                                const Duration(milliseconds: 320),
                              ),
                              reverseDuration: MotionPrefs.fade(
                                context,
                                const Duration(milliseconds: 200),
                              ),
                              switchInCurve: PxTokens.curveEnter,
                              switchOutCurve: Curves.easeIn,
                              layoutBuilder: (current, previous) => Stack(
                                alignment: Alignment.topCenter,
                                children: [
                                  for (final old in previous)
                                    IgnorePointer(
                                      child: ExcludeSemantics(child: old),
                                    ),
                                  if (current != null) current,
                                ],
                              ),
                              transitionBuilder: (child, animation) =>
                                  AnimatedBuilder(
                                    animation: animation,
                                    child: child,
                                    builder: (context, c) {
                                      final v = animation.value
                                          .clamp(0.0, 1.0)
                                          .toDouble();
                                      final direction =
                                          animation.status ==
                                              AnimationStatus.reverse
                                          ? -1.0
                                          : 1.0;
                                      return Opacity(
                                        opacity: v,
                                        child: Transform.translate(
                                          offset: Offset(
                                            MotionPrefs.reduced(context)
                                                ? 0
                                                : direction * 32 * (1 - v),
                                            0,
                                          ),
                                          child: c,
                                        ),
                                      );
                                    },
                                  ),
                              child: Stack(
                                key: ValueKey((round, run.index)),
                                children: [
                                  buildQuestionView(
                                    run.current!,
                                    _answer,
                                    builder: widget.builder,
                                    onUnavailable: _skip,
                                    attemptKey: (round, run.index),
                                    enabled: accepting,
                                  ),
                                  if (lastGain > 0 && !reduceMotion(context))
                                    Positioned(
                                      top: 12,
                                      right: 8,
                                      child: IgnorePointer(
                                        child: ExcludeSemantics(
                                          child: _FloatingXp(
                                            key: ValueKey((round, run.index)),
                                            gain: lastGain,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                  ),
                  if (feedback != null && !finishing && run.current != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * .48,
                      ),
                      child: SingleChildScrollView(
                        child: _FeedbackPanel(
                          correct: feedback!,
                          word: run.current!.word.display,
                          speech: run.current!.word.speech,
                          gain: lastGain,
                          retry: run.isRetry,
                          onContinue: _continue,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
    return PopScope(
      canPop: leaving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_leave());
      },
      child: content,
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  final bool correct, retry;
  final String word, speech;
  final int gain;
  final VoidCallback onContinue;
  const _FeedbackPanel({
    required this.correct,
    required this.word,
    required this.speech,
    required this.gain,
    required this.retry,
    required this.onContinue,
  });
  @override
  Widget build(BuildContext context) {
    final color = correct ? PxTokens.correct : PxTokens.wrong;
    final b = Theme.of(context).brightness;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
      duration: MotionPrefs.fade(context, MotionPrefs.feedbackSheet),
      builder: (context, v, child) {
        final progress = reduceMotion(context)
            ? 1.0
            : MotionPrefs.sheetCurve.transform(v);
        final opacity = reduceMotion(context)
            ? 1.0
            : ((v * 280 - 80) / 200).clamp(0.0, 1.0).toDouble();
        return FractionalTranslation(
          key: const ValueKey('feedback:slide'),
          translation: Offset(0, 1 - progress),
          child: Material(
            color: PxTokens.feedback(b, correct),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(PxTokens.lg),
              ),
            ),
            child: Opacity(
              key: const ValueKey('feedback:content'),
              opacity: opacity,
              alwaysIncludeSemantics: true,
              child: IgnorePointer(ignoring: opacity == 0, child: child),
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          PxTokens.s20,
          PxTokens.s12,
          PxTokens.s20,
          PxTokens.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                PipMascot(
                  mood: correct ? PipMood.cheer : PipMood.encourage,
                  size: 48,
                  animate: false,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: UiText(
                      correct ? (retry ? 'Recovered!' : 'Nice!') : 'Not quite',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                if (gain > 0)
                  Text(
                    '+$gain XP',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    correct ? word : uiArgs(context,'Correct answer: {a}',[word]),
                    style: PxText.titleM.copyWith(color: PxTokens.ink(b)),
                  ),
                ),
                SpeakerButton(text: speech, color: PX.primary),
              ],
            ),
            if (!correct && !retry)
              const Align(
                alignment: Alignment.centerLeft,
                child: UiText('You will practice this word again at the end.'),
              ),
            const SizedBox(height: PxTokens.s8),
            SizedBox(
              width: double.infinity,
              child: px.PxButton(
                label: 'Continue',
                color: color,
                onTap: onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingXp extends StatelessWidget {
  final int gain;
  const _FloatingXp({super.key, required this.gain});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MotionPrefs.movement(context, MotionPrefs.xpGain),
    builder: (context, v, child) => Opacity(
      opacity: 1 - v,
      child: Transform.translate(offset: Offset(0, -24 * v), child: child),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: PxTokens.feedback(Theme.of(context).brightness, true),
        borderRadius: BorderRadius.circular(PxTokens.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PxTokens.s12,
          vertical: PxTokens.s4,
        ),
        child: Text(
          '+$gain XP',
          style: PxText.label.copyWith(
            color: PxTokens.ink(Theme.of(context).brightness),
          ),
        ),
      ),
    ),
  );
}
