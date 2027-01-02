import '../v3/transition/generated_word_images.dart';
import '../l10n/ui_text.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../widgets/common.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/pip_mascot.dart';
import '../widgets/px_progress.dart';
import '../widgets/picture_crop.dart';
import '../v3/transition/reviewed_bindings.dart';

import 'flashcards_screen.dart';
import 'result_screen.dart';

String speechText(String text) =>
    normalizedText(text)
        .replaceAll(RegExp(r"[^a-z0-9 ]"), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
double speechSimilarity(String expected, String recognized) {
  final a = speechText(expected), b = speechText(recognized);
  if (a.isEmpty || b.isEmpty) return 0;
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final next = List<int>.filled(b.length + 1, 0);
    next[0] = i;
    for (var j = 1; j <= b.length; j++) {
      next[j] = math.min(
        math.min(next[j - 1] + 1, previous[j] + 1),
        previous[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
      );
    }
    previous = next;
  }
  return 1 - previous.last / math.max(a.length, b.length);
}

bool speechPasses(String expected, String recognized) =>
    speechSimilarity(expected, recognized) >= .8;

/// The plugin is a singleton. Its initialize callbacks are installed once and
/// routed to the active screen, avoiding a disposed State callback on replay.
abstract interface class SpeechRecognition {
  Future<bool> initialize(void Function(String) onError);
  Future<List<String>> locales();
  Future<void> listen(
    String locale, {
    required void Function(double) onLevel,
    required void Function(String, bool) onResult,
  });
  Future<void> cancel();
}

/// Android's generic recognizer may ignore EXTRA_PREFER_OFFLINE. The native
/// bridge uses only the dedicated on-device recognizer (Android 12+); an
/// unavailable model, permission, service or platform fails closed.
class DeviceSpeechRecognition implements SpeechRecognition {
  static const _channel = MethodChannel('pupilex/local_speech');
  static DeviceSpeechRecognition? _active;
  static int _sequence = 0;
  int? _attempt;
  int _generation = 0;
  bool _ready = false;
  void Function(String)? _error;
  void Function(double)? _level;
  void Function(String, bool)? _result;

  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> _event(MethodCall call) async {
    if (call.method != 'event' || call.arguments is! Map) return;
    final args = call.arguments as Map;
    final active = _active;
    if (active == null || active._attempt != args['attempt']) return;
    final value = args['value'];
    switch (args['kind']) {
      case 'level':
        if (value is num) active._level?.call(value.toDouble());
      case 'partial':
        if (value is String) active._result?.call(value, false);
      case 'final':
        final callback = active._result;
        active._attempt = null;
        _active = null;
        if (value is String) callback?.call(value, true);
      case 'error':
        final error = active._error;
        active._attempt = null;
        _active = null;
        error?.call('recognition_unavailable');
    }
  }

  @override
  Future<bool> initialize(void Function(String) onError) async {
    _error = onError;
    if (!_supported) return false;
    _channel.setMethodCallHandler(_event);
    try {
      _ready = await _channel.invokeMethod<bool>('initialize') == true;
    } catch (_) {
      _ready = false;
    }
    return _ready;
  }

  @override
  Future<List<String>> locales() async {
    if (!_supported) return const [];
    try {
      return await _channel.invokeListMethod<String>('locales') ?? const [];
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> listen(
    String locale, {
    required void Function(double) onLevel,
    required void Function(String, bool) onResult,
  }) async {
    if (!_supported || !_ready) {
      _error?.call('recognition_unavailable');
      return;
    }
    final generation = ++_generation;
    final previous = _active;
    if (identical(previous, this)) {
      await _cancelActive();
    } else {
      await previous?.cancel();
    }
    if (generation != _generation) return;
    final attempt = ++_sequence;
    _active = this;
    _attempt = attempt;
    _level = onLevel;
    _result = onResult;
    try {
      final started = await _channel.invokeMethod<bool>('listen', {
        'attempt': attempt,
        'locale': locale,
      });
      if (started != true && _attempt == attempt) {
        await cancel();
        _error?.call('recognition_unavailable');
      }
    } catch (_) {
      if (_attempt == attempt) {
        await cancel();
        _error?.call('recognition_unavailable');
      }
    }
  }

  @override
  Future<void> cancel() async {
    ++_generation;
    await _cancelActive();
  }

  Future<void> _cancelActive() async {
    final attempt = _attempt;
    _attempt = null;
    if (identical(_active, this)) _active = null;
    _level = null;
    _result = null;
    if (attempt != null) {
      try {
        await _channel.invokeMethod<void>('cancel', attempt);
      } catch (_) {}
    }
  }
}

class SpeakScreen extends StatefulWidget {
  final List<Word> words;
  final SpeechRecognition? recognition;
  const SpeakScreen({super.key, required this.words, this.recognition});
  @override
  State<SpeakScreen> createState() => _SpeakScreenState();
}

class _SpeakScreenState extends State<SpeakScreen> with WidgetsBindingObserver {
  late final ProgressStore store;
  late final Repository repo;
  late final Speaker speaker;
  late final SpeechRecognition recognition =
      widget.recognition ?? DeviceSpeechRecognition();
  late List<Word> deck;
  final missed = <Word>[];
  final Stopwatch watch = Stopwatch();
  Timer? timeout;
  int index = 0,
      initial = 0,
      attempted = 0,
      correct = 0,
      recovered = 0,
      skipped = 0,
      xp = 0,
      combo = 0,
      round = 0,
      ticket = 0;
  bool busy = false, listening = false, finishing = false;
  bool? feedback;
  String transcript = '', notice = '';
  double? similarity;
  final soundLevel = ValueNotifier<double>(0);
  int startingLevel = 1;
  SessionSummary? summary;
  Word get word => deck[index];
  bool get retry => index >= initial;
  @override
  void initState() {
    super.initState();
    store = context.read<ProgressStore>();
    repo = context.read<Repository>();
    speaker = context.read<Speaker>();
    WidgetsBinding.instance.addObserver(this);
    _reset();
  }

  void _reset() {
    startingLevel = store.level;
    deck = distinctPracticeWords(
      widget.words.where(
        (w) =>
            RegExp(r"^[a-zA-Z]+(?:[ '-][a-zA-Z]+)*$").hasMatch(w.text.trim()),
      ),
      limit: 10,
    );
    initial = deck.length;
    index = 0;
    attempted = 0;
    correct = 0;
    recovered = 0;
    skipped = 0;
    xp = 0;
    combo = 0;
    missed.clear();
    round++;
    feedback = null;
    similarity = null;
    transcript = '';
    notice = '';
    busy = false;
    listening = false;
    finishing = false;
    summary = null;
    watch
      ..stop()
      ..reset()
      ..start();
  }

  void _error(String message) {
    if (!mounted || (!busy && !listening) || finishing) return;
    timeout?.cancel();
    ticket++;
    setState(() {
      busy = false;
      listening = false;
      notice = 'On-device English recognition is unavailable or no speech was detected. Try again or use listen and repeat.';
    });
    soundLevel.value = 0;
    unawaited(recognition.cancel().catchError((Object _) {}));
  }

  Future<void> _start() async {
    if (busy || listening || feedback != null || finishing) return;
    setState(() {
      busy = true;
      notice = '';
      transcript = '';
      similarity = null;
    });
    final t = ++ticket;
    try {
      await speaker.stop();
      if (!mounted || ticket != t) return;
      final ok = await recognition
          .initialize((message) {
            if (mounted && ticket == t) _error(message);
          })
          .timeout(const Duration(seconds: 15));
      if (!mounted || ticket != t) return;
      if (!ok) {
        _error('unavailable');
        return;
      }
      final locales = await recognition.locales().timeout(
        const Duration(seconds: 5),
      );
      if (!mounted || ticket != t) return;
      final english = locales
          .where((l) => l.toLowerCase().startsWith('en'))
          .toList();
      if (english.isEmpty) {
        _error('English unavailable');
        return;
      }
      final locale = english.firstWhere(
        (l) => l.replaceAll('-', '_').toLowerCase() == 'en_us',
        orElse: () => english.first,
      );
      soundLevel.value = 0;
      setState(() {
        busy = false;
        listening = true;
      });
      timeout = Timer(const Duration(seconds: 12), () {
        if (mounted && ticket == t) _error('timeout');
      });
      await recognition.listen(
        locale,
        onLevel: (level) {
          if (mounted && ticket == t && listening) {
            soundLevel.value = level.isFinite ? level : 0;
          }
        },
        onResult: (heard, finalResult) {
          if (!mounted || ticket != t || !listening) return;
          setState(() => transcript = heard);
          if (finalResult) {
            timeout?.cancel();
            ticket++;
            soundLevel.value = 0;
            setState(() => listening = false);
            if (speechText(transcript).isEmpty) {
              setState(() => notice = 'Nothing recognized. Try again or skip.');
              return;
            }
            _grade(transcript);
          }
        },
      );
    } catch (_) {
      if (mounted && ticket == t) _error('failed');
    }
  }

  void _grade(String text) {
    if (feedback != null || finishing) return;
    final score = speechSimilarity(word.text, text), ok = score >= .8;
    setState(() {
      similarity = score;
      feedback = ok;
    });
    if (ok) {
      speaker.good();
    } else {
      speaker.bad();
    }
    if (!retry) {
      attempted++;
      if (ok) {
        correct++;
        combo++;
        final gain = 10 + (combo % 3 == 0 ? 5 : 0);
        xp += gain;
        store.recordAnswer(word, true, mode: 'speak', earnedXp: gain);
      } else {
        combo = 0;
        missed.add(word);
        store.recordAnswer(word, false, mode: 'speak');
      }
    } else if (ok) {
      recovered++;
    }
  }

  Future<void> _cancel() async {
    timeout?.cancel();
    ticket++;
    if (mounted) {
      soundLevel.value = 0;
      setState(() {
        busy = false;
        listening = false;
      });
    }
    try {
      await recognition.cancel();
    } catch (_) {}
  }

  Future<void> _advance({bool skip = false}) async {
    if (finishing || busy || listening || (!skip && feedback == null)) return;
    if (skip && feedback != null) return;
    if (skip && !retry) {
      skipped++;
      combo = 0;
    }
    if (index + 1 == initial) deck.addAll(missed);
    if (index + 1 >= deck.length) {
      setState(() => finishing = true);
      watch.stop();
      await _cancel();
      final perfect = correct == initial && skipped == 0,
          bonus = perfect && initial >= 5 ? 20 : 0;
      xp += bonus;
      if (attempted > 0) store.finishSession(perfect: perfect, bonusXp: bonus);
      final badges = store.checkBadges(repo: repo);
      await store.flush();
      if (!mounted) return;
      setState(
        () => summary = SessionSummary(
          planned: initial,
          attempted: attempted,
          correct: correct,
          skipped: skipped,
          recovered: recovered,
          xp: xp,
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
    setState(() {
      index++;
      feedback = null;
      similarity = null;
      transcript = '';
      notice = '';
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
            state == AppLifecycleState.detached ||
            state == AppLifecycleState.hidden) &&
        (listening || busy)) {
      unawaited(_cancel());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timeout?.cancel();
    ticket++;
    watch.stop();
    unawaited(recognition.cancel().catchError((Object _) {}));
    soundLevel.dispose();
    unawaited(speaker.stop());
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
    if (deck.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const UiText('Speak it')),
        body: const Center(
          child: EmptyState(
            emoji: '🎙️',
            title: 'No eligible words',
            message: 'Choose a different topic.',
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const UiText('Speak it')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PxTokens.s20),
          children: [
            Wrap(
              spacing: 8,
              children: [
                StatPill(
                  emoji: '🎙️',
                  text: retry ? 'Mistake review' : '${index + 1}/$initial',
                ),
                StatPill(emoji: '⚡', text: '$xp XP'),
              ],
            ),
            const SizedBox(height: PxTokens.s12),
            const UiText(
              'Say the displayed English word. The check compares recognized text, not pronunciation quality.',
            ),
            const SizedBox(height: PxTokens.s12),
            PxProgressBar(
              value: initial == 0
                  ? 0
                  : (index / initial).clamp(0.0, 1.0).toDouble(),
            ),
            const SizedBox(height: PxTokens.s16),
            Column(
              children: [
                if (context.watch<Reviewed2DTransition?>() != null ||
                    context.watch<GeneratedWordImages?>()?.contains(word.id) ==
                        true)
                  PictureCrop(
                    topic: repo.topicOfWord(word),
                    word: word,
                    aspect: 1.6,
                  ),
                Text(
                  word.display,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: busy || listening
                      ? null
                      : () => unawaited(speaker.say(word.speech)),
                  icon: const Icon(Icons.volume_up),
                  label: const UiText('Listen to example'),
                ),
                const SizedBox(height: PxTokens.s12),
                SizedBox.square(
                  dimension: 122,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: ValueListenableBuilder<double>(
                            valueListenable: soundLevel,
                            builder: (context, level, _) => CustomPaint(
                              painter: _MicRing(
                                active: listening,
                                level: reduceMotion(context) ? 0 : level,
                                color: PxTokens.mint,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox.square(
                        key: const ValueKey('speak:mic'),
                        dimension: 96,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: PxTokens.indigoDeep,
                            borderRadius: BorderRadius.circular(48),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(
                              bottom: PxTokens.keycap,
                            ),
                            child: IconButton.filled(
                              tooltip: listening
                                  ? 'Stop listening'
                                  : 'Start microphone',
                              style: IconButton.styleFrom(
                                backgroundColor: PxTokens.indigo,
                                foregroundColor: Colors.white,
                                shape: const CircleBorder(),
                                minimumSize: const Size.square(48),
                              ),
                              onPressed: busy || feedback != null || finishing
                                  ? null
                                  : listening
                                  ? () => unawaited(_cancel())
                                  : () => unawaited(_start()),
                              icon: Icon(
                                listening
                                    ? Icons.stop_rounded
                                    : Icons.mic_rounded,
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PxTokens.s8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    busy
                        ? 'Preparing microphone…'
                        : listening
                        ? 'Listening on device…'
                        : 'Tap the microphone',
                  ),
                ),
                if (transcript.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: PxTokens.s12),
                    child: Text(
                      uiArgs(context, 'Recognized: {a}', [transcript]),
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (notice.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: UiText(notice, textAlign: TextAlign.center),
                  ),
              ],
            ),
            if (feedback != null) ...[
              const SizedBox(height: PxTokens.s12),
              Text(
                feedback! ? 'Text match accepted' : 'Text match below 80%',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                uiArgs(context, 'Similarity: {a}%', [
                  (similarity! * 100).round(),
                ]),
                style: PxText.titleM,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(
                      i <
                              (similarity! >= .9
                                  ? 3
                                  : similarity! >= .6
                                  ? 2
                                  : 1)
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: PxTokens.sun,
                      size: 32,
                    ),
                ],
              ),
              _TranscriptComparison(expected: word.text, heard: transcript),
              const SizedBox(height: PxTokens.s12),
              PxButton(
                label: 'Continue',
                onTap: finishing ? null : () => unawaited(_advance()),
              ),
            ] else ...[
              if (notice.isNotEmpty && !busy && !listening) ...[
                const Center(
                  child: PipMascot(
                    mood: PipMood.encourage,
                    size: 72,
                    animate: false,
                  ),
                ),
                const UiText(
                  'Listen and repeat',
                  style: PxText.titleL,
                  textAlign: TextAlign.center,
                ),
                const UiText('Self-check only: no automatic grade or XP.'),
                TextButton.icon(
                  onPressed: () =>
                      unawaited(speaker.say(word.speech, slow: true)),
                  icon: const Icon(Icons.volume_up_rounded),
                  label: const UiText('Listen slowly'),
                ),
                PxButton(
                  label: 'I repeated it',
                  onTap: () {
                    store.markSeen(word);
                    unawaited(_advance(skip: true));
                  },
                ),
                PxButton(
                  label: 'Still learning',
                  outlined: true,
                  onTap: () {
                    store.markSeen(word);
                    unawaited(_advance(skip: true));
                  },
                ),
                TextButton(
                  onPressed: () => unawaited(_start()),
                  child: const UiText('Try recognition again'),
                ),
              ],
              if (notice.isEmpty && !busy && !listening)
                TextButton(
                  onPressed: () => setState(
                    () => notice = 'Use self-check without the microphone.',
                  ),
                  child: const UiText('Listen and repeat instead'),
                ),
              const SizedBox(height: PxTokens.s16),
              PxButton(
                label: 'Skip without penalty',
                outlined: true,
                onTap: busy || listening || finishing
                    ? null
                    : () => unawaited(_advance(skip: true)),
              ),
            ],
            if (finishing) const Center(child: CircularProgressIndicator()),
            const SizedBox(height: PxTokens.s12),
            const UiText(
              'Microphone access and installed offline English recognition are required. No recording is stored by Pupilex.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _MicRing extends CustomPainter {
  final bool active;
  final double level;
  final Color color;
  const _MicRing({
    required this.active,
    required this.level,
    required this.color,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero), r = size.shortestSide * .43;
    final amplitude = active
        ? ((level + 2) / 12).clamp(.12, 1.0).toDouble()
        : 0.0;
    final p = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: active ? 1 : .22);
    for (var i = 0; i < 36; i++) {
      final a = i * math.pi / 18,
          d = 4 + amplitude * (3 + 4 * math.sin(i * 1.7).abs());
      final v = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + v * r, c + v * (r + d), p);
    }
  }

  @override
  bool shouldRepaint(covariant _MicRing old) =>
      active != old.active || level != old.level || color != old.color;
}

class _TranscriptComparison extends StatelessWidget {
  final String expected, heard;
  const _TranscriptComparison({required this.expected, required this.heard});
  @override
  Widget build(BuildContext context) {
    final target = speechText(expected).split(' '),
        actual = speechText(heard).split(' ');
    final b = Theme.of(context).brightness;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(uiArgs(context, 'Target: {a}', [expected]), style: PxText.bodyM),
        const SizedBox(height: PxTokens.s8),
        const UiText('Heard:', style: PxText.label),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < actual.length; i++)
              Container(
                padding: const EdgeInsets.all(PxTokens.s8),
                decoration: BoxDecoration(
                  color: PxTokens.feedback(
                    b,
                    i < target.length && actual[i] == target[i],
                  ),
                  borderRadius: BorderRadius.circular(PxTokens.sm),
                ),
                child: Semantics(
                  label:
                      '${actual[i]}, ${i < target.length && actual[i] == target[i] ? 'matches' : 'different'}',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        i < target.length && actual[i] == target[i]
                            ? Icons.check_rounded
                            : Icons.close_rounded,
                        size: 16,
                      ),
                      const SizedBox(width: PxTokens.s4),
                      Flexible(
                        child: Text(
                          actual[i],
                          style: PxText.bodyM.copyWith(color: PxTokens.ink(b)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
