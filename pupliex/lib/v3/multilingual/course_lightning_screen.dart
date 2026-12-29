import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import 'course_engine.dart';
import 'course_lightning_clock.dart';
import 'course_session_exit.dart';
import 'course_result_celebration.dart';
import 'course_visual_question.dart';
import 'course_visual_screen.dart';

String lightningTitle(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'bn' => 'বিদ্যুৎগতির অনুশীলন',
      'es' => 'Ronda relámpago',
      _ => 'Lightning',
    };

class CourseLightningScreen extends StatefulWidget {
  final List<CourseVisualQuestion> questions;
  final Map<String, CoursePicture> pictures;
  final Future<bool> Function(CourseVisualQuestion, String, bool)? onRecord;
  final Future<({bool recorded, int combo, int bonus})> Function(
    int,
    CourseVisualQuestion,
    String,
    bool,
  )?
  onAward;
  final Future<void> Function(int, CourseVisualQuestion)? onSkip;
  final Future<int> Function(bool)? onFinished;
  final Future<CourseRoundDetails> Function()? onDetails;
  final Future<void> Function(CourseVisualQuestion)? onListen;
  final Duration Function()? clockNow;
  const CourseLightningScreen({
    super.key,
    required this.questions,
    required this.pictures,
    this.onRecord,
    this.onAward,
    this.onSkip,
    this.onFinished,
    this.onDetails,
    this.onListen,
    this.clockNow,
  }) : assert(onRecord != null || onAward != null);
  @override
  State<CourseLightningScreen> createState() => _CourseLightningState();
}

class _CourseLightningState extends State<CourseLightningScreen>
    with WidgetsBindingObserver {
  final _clock = CourseLightningClock();
  final _monotonic = Stopwatch()..start();
  Timer? _tick, _advanceTimer;
  int _index = 0,
      _attempts = 0,
      _correct = 0,
      _skipped = 0,
      _xp = 0,
      _combo = 0;
  bool _ready = false,
      _answered = false,
      _recording = false,
      _active = true,
      _finished = false,
      _timedOut = false,
      _finalizing = false,
      _rewardComplete = false,
      _confirming = false;
  Future<CourseRoundDetails>? _details;
  void _loadDetails() {
    final load = widget.onDetails;
    if (load != null) _details = CourseRoundDetails.observe(load());
  }

  Duration get _now => widget.clockNow?.call() ?? _monotonic.elapsed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tick = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _finished || !_clock.running) return;
      if (_clock.remaining(_now) == Duration.zero) {
        _finish(timedOut: true);
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    _advanceTimer?.cancel();
    _monotonic.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (!_finished && _clock.remaining(_now) == Duration.zero) {
      _finish(timedOut: true);
      return;
    }
    if (!_active) {
      _clock.pause(_now);
    } else if (_ready &&
        !_answered &&
        !_recording &&
        !_finished &&
        !_confirming) {
      _clock.resume(_now);
    }
  }

  void _readyChanged(int index, bool ready) {
    if (!mounted || _finished || index != _index) return;
    _ready = ready;
    if (_clock.remaining(_now) == Duration.zero) {
      _finish(timedOut: true);
      return;
    }
    if (ready && _active && !_answered && !_recording && !_confirming) {
      _clock.resume(_now);
    } else {
      _clock.pause(_now);
    }
    setState(() {});
  }

  Future<bool> _record(
    int index,
    CourseVisualQuestion q,
    String choice,
    bool ready,
  ) async {
    if (_finished ||
        index != _index ||
        _answered ||
        _recording ||
        _confirming ||
        !ready ||
        !_active) {
      return false;
    }
    if (_clock.remaining(_now) == Duration.zero) {
      _finish(timedOut: true);
      return false;
    }
    _clock.pause(_now);
    _recording = true;
    try {
      final award = widget.onAward == null
          ? (
              recorded: await widget.onRecord!(q, choice, ready),
              combo: 0,
              bonus: 0,
            )
          : await widget.onAward!(index, q, choice, ready);
      final recorded = award.recorded;
      if (mounted && !_finished && index == _index) {
        _answered = true;
        _combo = award.combo;
        _xp += award.bonus;
        if (recorded) {
          _attempts++;
          if (choice == q.word.senseId) {
            _correct++;
            _xp += 10;
          }
        } else {
          _skipped++;
        }
      }
      return recorded;
    } finally {
      _recording = false;
    }
  }

  void _resolved(int index) {
    if (_finished || index != _index || !_answered || _confirming) return;
    _advanceTimer?.cancel();
    _advanceTimer = Timer(
      const Duration(milliseconds: 180),
      () => _advance(index),
    );
  }

  Future<void> _skip(int index) async {
    if (!mounted || _finished || index != _index || _recording || _confirming) {
      return;
    }
    if (_answered) {
      _advance(index);
      return;
    }
    _clock.pause(_now);
    setState(() => _recording = true);
    try {
      await widget.onSkip?.call(index, widget.questions[index]);
      if (!mounted) return;
      _recording = false;
      _combo = 0;
      _advance(index, skip: true);
    } catch (_) {
      if (mounted) {
        setState(() => _recording = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    }
  }

  void _advance(int index, {bool skip = false}) {
    if (!mounted || _finished || index != _index || _recording || _confirming) {
      return;
    }
    _advanceTimer?.cancel();
    _clock.pause(_now);
    if (skip && !_answered) _skipped++;
    if (_clock.remaining(_now) == Duration.zero) {
      _finish(timedOut: true);
      return;
    }
    if (_index + 1 >= widget.questions.length) {
      _finish(timedOut: false);
      return;
    }
    setState(() {
      _index++;
      _ready = false;
      _answered = false;
    });
  }

  void _finish({required bool timedOut}) {
    if (!mounted || _finished) return;
    _clock.pause(_now);
    _tick?.cancel();
    _advanceTimer?.cancel();
    setState(() {
      _finished = true;
      _timedOut = timedOut;
    });
    unawaited(_completeReward());
  }

  Future<void> _completeReward() async {
    if (_finalizing || _rewardComplete) return;
    setState(() => _finalizing = true);
    try {
      final bonus = await widget.onFinished?.call(_timedOut) ?? 0;
      if (mounted) {
        setState(() {
          _xp += bonus;
          _rewardComplete = true;
          _loadDetails();
        });
      }
    } catch (_) {
      // Retry the same persisted round, never award a local estimate.
    } finally {
      if (mounted) setState(() => _finalizing = false);
    }
  }

  Future<void> _leave() async {
    if (_confirming || _recording || _finalizing) return;
    _clock.pause(_now);
    _advanceTimer?.cancel();
    setState(() => _confirming = true);
    final leave = await confirmReviewedSessionExit(context);
    if (!mounted) return;
    setState(() => _confirming = false);
    if (leave) {
      Navigator.of(context).pop();
      return;
    }
    if (!_finished) {
      if (_answered) {
        _resolved(_index);
      } else if (_active && _ready) {
        _clock.resume(_now);
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: widget.questions.isEmpty || (_finished && _rewardComplete),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_leave());
    },
    child: _content(context),
  );

  Widget _content(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(lightningTitle(context))),
        body: const Center(child: UiText('No questions available')),
      );
    }
    if (_finished) {
      return Scaffold(
        appBar: AppBar(title: Text(lightningTitle(context))),
        body: SafeArea(
          child: ListView(
            key: const ValueKey('lightning-result'),
            padding: const EdgeInsets.all(20),
            children: [
              if (_timedOut)
                const UiText('Time is up!')
              else
                Text(l.guidedComplete),
              Text(l.guidedResult(_correct, _attempts, _skipped, _xp)),
              if (_timedOut)
                Text(
                  '${uiText(context, "Unanswered questions")}: ${widget.questions.length - _attempts - _skipped}',
                ),
              if (_rewardComplete)
                CourseRoundDetailsPanel(
                  correct: _correct,
                  attempted: _attempts,
                  details: _details,
                  retry: () => setState(_loadDetails),
                ),
              if (_finalizing) const CircularProgressIndicator(),
              if (!_finalizing && !_rewardComplete) ...[
                Text(l.saveFailed),
                TextButton(onPressed: _completeReward, child: Text(l.retry)),
              ],
              if (_timedOut)
                const UiText('Time limit reached. Earned progress is kept.'),
              TextButton(
                onPressed: _rewardComplete
                    ? () => Navigator.of(context).maybePop()
                    : null,
                child: Text(l.guidedBack),
              ),
            ],
          ),
        ),
      );
    }
    final q = widget.questions[_index], i = _index;
    final remain = _clock.remaining(_now);
    final seconds = (remain.inMilliseconds / 1000).ceil();
    return CourseVisualQuestionScreen(
      key: ValueKey('lightning-question:$i'),
      question: q,
      pictures: widget.pictures,
      title: Text(lightningTitle(context)),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$seconds s',
            key: const ValueKey('lightning-seconds'),
            textAlign: TextAlign.center,
          ),
          LinearProgressIndicator(
            value: remain.inMilliseconds / _clock.limit.inMilliseconds,
          ),
          if (_combo > 0) Center(child: Text('×$_combo')),
          const SizedBox(height: 8),
        ],
      ),
      onReadyChanged: (ready) => _readyChanged(i, ready),
      onListen: widget.onListen == null ? null : () => widget.onListen!(q),
      onRecord: (chosen, ready) => _record(i, q, chosen, ready),
      onResolved: () => _resolved(i),
      onExit: () => unawaited(_skip(i)),
    );
  }
}
