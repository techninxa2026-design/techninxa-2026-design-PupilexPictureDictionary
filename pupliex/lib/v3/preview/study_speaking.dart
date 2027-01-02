import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import '../../screens/speak_screen.dart'
    show SpeechRecognition, DeviceSpeechRecognition;
import '../multilingual/course_recognition.dart';
import '../transition/generated_word_images.dart';
import 'picture_study.dart';
import 'study_production.dart';

const _directions = [
  StudyDirection.englishBengali,
  StudyDirection.bengaliEnglish,
  StudyDirection.englishSpanish,
];

/// Practice from a draft dictionary is listen-and-repeat and transcript
/// comparison. It cannot record a learning event or pronunciation score.
class StudySpeaking extends StatefulWidget {
  const StudySpeaking({
    super.key,
    required this.images,
    required this.pool,
    required this.voice,
    this.recognition,
    this.initialDirection,
    this.onPracticed,
  });

  final GeneratedWordImages images;
  final List<Word> pool;
  final Speaker voice;
  final SpeechRecognition? recognition;
  final String? initialDirection;
  final void Function(StudyDirection, String)? onPracticed;

  @override
  State<StudySpeaking> createState() => _StudySpeakingState();
}

class _StudySpeakingState extends State<StudySpeaking>
    with WidgetsBindingObserver {
  final random = Random();
  final input = TextEditingController();
  late final recognition = CourseRecognition(
    widget.recognition ?? DeviceSpeechRecognition(),
  );
  late StudyDirection direction = _directions.firstWhere(
    (mode) => mode.name == widget.initialDirection,
    orElse: () => StudyDirection.englishBengali,
  );
  List<StudyProductionPrompt> prompts = [];
  int index = 0, ticket = 0;
  bool listening = false, playing = false, stopping = false;
  bool recognitionUnavailable = false, voiceUnavailable = false;
  String? transcript;
  bool typed = false;
  StudyProductionPrompt? get prompt =>
      index < prompts.length ? prompts[index] : null;
  bool get busy => listening || playing || stopping;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _round();
  }

  void _round() {
    prompts = StudyProductionCatalog.round(
      StudyProductionCatalog.build(
        widget.pool,
        widget.images.glossary!,
        direction,
        tiles: false,
      ),
      random,
    );
    index = 0;
    _reset();
  }

  void _reset() {
    input.clear();
    transcript = null;
    typed = false;
    recognitionUnavailable = false;
    voiceUnavailable = false;
  }

  // The next prompt is visible immediately, but cannot request the microphone
  // until both previous audio operations have finished cancelling.
  Future<void> _stopAnd(VoidCallback update) async {
    final request = ++ticket;
    FocusScope.of(context).unfocus();
    setState(() {
      stopping = true;
      listening = false;
      playing = false;
      update();
    });
    try {
      await Future.wait([recognition.cancel(), widget.voice.stop()]);
    } catch (_) {
      // Cancel failures do not transfer any old transcript to a new prompt.
    } finally {
      if (mounted && request == ticket) setState(() => stopping = false);
    }
  }

  Future<void> _listen({bool slow = false}) async {
    final p = prompt;
    if (busy || p == null) return;
    final request = ++ticket;
    final language = direction.target!;
    setState(() {
      playing = true;
      voiceUnavailable = false;
    });
    bool ok = false;
    try {
      if (language == 'en') {
        await widget.voice.say(p.word.speech, slow: slow);
        ok = widget.voice.available;
      } else {
        ok = await widget.voice.sayTranslation(p.target, language, slow: slow);
      }
    } catch (_) {
      ok = false;
    }
    if (mounted && request == ticket) {
      setState(() {
        playing = false;
        voiceUnavailable = !ok;
      });
    }
  }

  Future<void> _start() async {
    if (busy || prompt == null) return;
    FocusScope.of(context).unfocus();
    final request = ++ticket;
    final language = direction.target!;
    setState(() {
      listening = true;
      transcript = null;
      typed = false;
      recognitionUnavailable = false;
    });
    String? result;
    try {
      await widget.voice.stop();
      if (!mounted || request != ticket) return;
      result = await recognition.recognize(language);
    } catch (_) {
      result = null;
    }
    if (mounted && request == ticket) {
      setState(() {
        listening = false;
        transcript = result;
        if (result != null && result.trim().isNotEmpty) {
          widget.onPracticed?.call(direction, prompt!.word.id);
        }
        recognitionUnavailable = result == null;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && mounted) {
      unawaited(_stopAnd(() {}));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ++ticket;
    unawaited(recognition.cancel());
    unawaited(widget.voice.stop());
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = prompt;
    return Scaffold(
      appBar: AppBar(title: Text(l.ui276)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              key: ValueKey('speak-scroll:${direction.name}:$index'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.previewLanguageNote, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Text(l.recognitionNote, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  Text(
                    l.studyChooseDirection,
                    style: theme.textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final mode in _directions)
                        ChoiceChip(
                          key: ValueKey('speak-direction:${mode.name}'),
                          selected: direction == mode,
                          label: Text(mode.title(l)),
                          onSelected: stopping
                              ? null
                              : (_) {
                                  if (mode == direction) return;
                                  unawaited(
                                    _stopAnd(() {
                                      direction = mode;
                                      _round();
                                    }),
                                  );
                                },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (prompts.isEmpty)
                    Text(l.ui126, textAlign: TextAlign.center)
                  else if (p == null) ...[
                    Text(
                      l.practiceComplete,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    FilledButton(
                      onPressed: stopping
                          ? null
                          : () => unawaited(_stopAnd(_round)),
                      child: Text(l.studyRestart),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l.studyFinish),
                    ),
                  ] else ...[
                    Text(l.guidedPosition(index + 1, prompts.length)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: index / prompts.length),
                    const SizedBox(height: 10),
                    Text(l.speakingPrompt, textAlign: TextAlign.center),
                    Text(p.source, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox.square(
                        dimension: 110,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: GeneratedWordImage(
                              catalog: widget.images,
                              word: p.word,
                              cacheWidth: 330,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      uiLanguageName(direction.target!),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      p.target,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const ValueKey('speak-listen'),
                      onPressed: busy ? null : () => _listen(),
                      icon: const Icon(Icons.volume_up),
                      label: Text(l.listen),
                    ),
                    TextButton(
                      key: const ValueKey('speak-slow'),
                      onPressed: busy ? null : () => _listen(slow: true),
                      child: Text(l.slow),
                    ),
                    if (voiceUnavailable)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          l.voiceUnavailable,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    FilledButton.icon(
                      key: const ValueKey('speak-start'),
                      onPressed: playing || stopping
                          ? null
                          : listening
                          ? () => unawaited(_stopAnd(() {}))
                          : _start,
                      icon: Icon(listening ? Icons.stop : Icons.mic),
                      label: Text(
                        listening ? l.stopListening : l.startMicrophone,
                      ),
                    ),
                    if (recognitionUnavailable)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          l.recognitionUnavailable,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    if (transcript != null)
                      Card(
                        key: const ValueKey('speak-transcript'),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(
                                typed ? l.speakingTyped : l.speakingTranscript,
                              ),
                              Text(
                                transcript!,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleLarge,
                              ),
                              const Divider(),
                              Text(l.practiceCompare),
                              // The reference is displayed above: do not label a
                              // draft transcript correct/incorrect or assign a score.
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('speak-input'),
                      controller: input,
                      enabled: !busy,
                      hintLocales: [Locale(direction.target!)],
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: InputDecoration(
                        labelText: l.studyTryAnswer,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: input,
                      builder: (_, value, _) => TextButton(
                        key: const ValueKey('speak-compare'),
                        onPressed:
                            busy ||
                                !value.composing.isCollapsed ||
                                value.text.trim().isEmpty
                            ? null
                            : () => setState(() {
                                transcript = value.text.trim();
                                typed = true;
                                widget.onPracticed?.call(direction, p.word.id);
                              }),
                        child: Text(l.productionCompare),
                      ),
                    ),
                    FilledButton.tonal(
                      key: const ValueKey('speak-next'),
                      onPressed: stopping
                          ? null
                          : () => unawaited(
                              _stopAnd(() {
                                index++;
                                _reset();
                              }),
                            ),
                      child: Text(l.ui117),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
