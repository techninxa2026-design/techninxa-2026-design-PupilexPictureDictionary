import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import 'course_engine.dart';
import 'course_lightning_clock.dart';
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
  final Future<bool> Function(CourseVisualQuestion, String, bool) onRecord;
  final Future<void> Function(CourseVisualQuestion)? onListen;
  final Duration Function()? clockNow;
  const CourseLightningScreen({
    super.key,
    required this.questions,
    required this.pictures,
    required this.onRecord,
    this.onListen,
    this.clockNow,
  });
  @override
  State<CourseLightningScreen> createState() => _CourseLightningState();
}

class _CourseLightningState extends State<CourseLightningScreen>
    with WidgetsBindingObserver {
  final _clock = CourseLightningClock();
  final _monotonic = Stopwatch()..start();
  Timer? _tick, _advanceTimer;
  int _index = 0, _attempts = 0, _correct = 0, _skipped = 0, _xp = 0;
  bool _ready = false,
      _answered = false,
      _recording = false,
      _active = true,
      _finished = false,
      _timedOut = false;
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
    } else if (_ready && !_answered && !_recording && !_finished) {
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
    if (ready && _active && !_answered && !_recording) {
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
      final recorded = await widget.onRecord(q, choice, ready);
      if (mounted && !_finished && index == _index) {
        _answered = true;
        _attempts++;
        if (choice == q.word.senseId) {
          _correct++;
          if (recorded) _xp += 10;
        }
      }
      return recorded;
    } finally {
      _recording = false;
    }
  }

  void _resolved(int index) {
    if (_finished || index != _index || !_answered) return;
    _advanceTimer?.cancel();
    _advanceTimer = Timer(
      const Duration(milliseconds: 180),
      () => _advance(index),
    );
  }

  void _advance(int index, {bool skip = false}) {
    if (!mounted || _finished || index != _index || _recording) return;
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
  }

  @override
  Widget build(BuildContext context) {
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
        body: Center(
          child: Column(
            key: const ValueKey('lightning-result'),
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_timedOut)
                const UiText('Time is up!')
              else
                Text(l.guidedComplete),
              Text(l.guidedResult(_correct, _attempts, _skipped, _xp)),
              if (_timedOut)
                const UiText('Time limit reached. Earned progress is kept.'),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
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
          const SizedBox(height: 8),
        ],
      ),
      onReadyChanged: (ready) => _readyChanged(i, ready),
      onListen: widget.onListen == null ? null : () => widget.onListen!(q),
      onRecord: (chosen, ready) => _record(i, q, chosen, ready),
      onResolved: () => _resolved(i),
      onExit: () => _advance(i, skip: true),
    );
  }
}
