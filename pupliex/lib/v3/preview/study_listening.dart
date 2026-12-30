import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../core/repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import '../../l10n/ui_text.dart';
import '../multilingual/language_rules.dart';
import '../transition/generated_word_images.dart';
import 'picture_study.dart';
import 'private_glossary.dart';

const _directions = [
  StudyDirection.englishBengali,
  StudyDirection.bengaliEnglish,
  StudyDirection.englishSpanish,
];

typedef StudyListeningTerm = ({
  Word word,
  String source,
  String target,
  String cue,
  String sourceKey,
  String cueKey,
});
typedef StudyListeningQuestion = ({
  StudyListeningTerm answer,
  List<StudyListeningTerm> options,
});

/// An owner-local discovery catalog, not a reviewed or graded question bank.
/// Ambiguous heard terms stay available in the dictionary but are excluded
/// from multiple-choice listening. A prompt must have distinct source labels
/// and distinct audio cues, with no text/image of the answer before reveal.
class StudyListeningCatalog {
  final Map<String, StudyListeningTerm> _byId;
  final Set<String> eligibleWordIds;

  StudyListeningCatalog._(this._byId, this.eligibleWordIds);

  factory StudyListeningCatalog.build(
    Repository repo,
    PrivateGlossary glossary,
    StudyDirection direction,
  ) {
    if (!_directions.contains(direction)) {
      throw ArgumentError('Listening requires a language pair');
    }
    String term(Word word, DraftMeaning meanings, String language) =>
        switch (language) {
          'bn' => meanings.bn,
          'es' => meanings.es,
          _ => word.display,
        };
    final byId = <String, StudyListeningTerm>{};
    final cueSources = <String, Set<String>>{};
    final sourceKeys = <String>{};
    for (final word in repo.allWords) {
      final meanings = glossary.meaning(word.id);
      if (meanings == null) continue;
      final source = term(word, meanings, direction.source);
      final target = term(word, meanings, direction.target!);
      final cue = direction.target == 'en' ? word.speech : target;
      final sourceKey = answerKey(source);
      final cueKey = answerKey(cue);
      if (sourceKey.isEmpty || cueKey.isEmpty) continue;
      byId[word.id] = (
        word: word,
        source: source,
        target: target,
        cue: cue,
        sourceKey: sourceKey,
        cueKey: cueKey,
      );
      sourceKeys.add(sourceKey);
      (cueSources[cueKey] ??= {}).add(sourceKey);
    }
    return StudyListeningCatalog._(
      Map.unmodifiable(byId),
      Set.unmodifiable({
        if (sourceKeys.length > 1)
          for (final entry in byId.values)
            if (cueSources[entry.cueKey]!.length == 1) entry.word.id,
      }),
    );
  }

  List<StudyListeningQuestion> plan(Iterable<Word> pool, Random random) {
    final targets = pool
        .map((word) => _byId[word.id])
        .whereType<StudyListeningTerm>()
        .where((term) => eligibleWordIds.contains(term.word.id))
        .toList();
    targets.shuffle(random);
    final distractors = _byId.values.toList()..shuffle(random);
    final usedCues = <String>{};
    final questions = <StudyListeningQuestion>[];
    for (final answer in targets) {
      if (!usedCues.add(answer.cueKey)) continue;
      final sourceKeys = {answer.sourceKey};
      final cueKeys = {answer.cueKey};
      final options = [answer];
      for (final alternative in distractors) {
        if (sourceKeys.contains(alternative.sourceKey) ||
            cueKeys.contains(alternative.cueKey)) {
          continue;
        }
        sourceKeys.add(alternative.sourceKey);
        cueKeys.add(alternative.cueKey);
        options.add(alternative);
        if (options.length == 4) break;
      }
      if (options.length < 2) continue;
      options.shuffle(random);
      questions.add((answer: answer, options: List.unmodifiable(options)));
      if (questions.length == 10) break;
    }
    return List.unmodifiable(questions);
  }
}

/// Full-dictionary self-check practice. It cannot access the scoring engine,
/// progress store, SRS or course mastery. The source word choices are shown
/// only as an ungraded comparison with a draft dictionary meaning.
class StudyListening extends StatefulWidget {
  const StudyListening({
    super.key,
    required this.images,
    required this.repo,
    required this.pool,
    required this.voice,
    required this.autoSpeak,
    this.initialDirection,
    this.onPracticed,
  });

  final GeneratedWordImages images;
  final Repository repo;
  final List<Word> pool;
  final Speaker voice;
  final bool autoSpeak;
  final String? initialDirection;
  final void Function(StudyDirection, String)? onPracticed;

  @override
  State<StudyListening> createState() => _StudyListeningState();
}

class _StudyListeningState extends State<StudyListening>
    with WidgetsBindingObserver {
  final random = Random();
  late StudyDirection direction = _directions.firstWhere(
    (mode) => mode.name == widget.initialDirection,
    orElse: () => StudyDirection.englishBengali,
  );
  List<StudyListeningQuestion> questions = [];
  int index = 0, ticket = 0;
  bool playing = false, cueReady = false, unavailable = false, shown = false;
  StudyListeningTerm? selected;
  bool get done => index >= questions.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _newRound();
  }

  void _stop() {
    ticket++;
    playing = false;
    cueReady = false;
    unawaited(widget.voice.stop());
  }

  void _resetPrompt() {
    _stop();
    unavailable = false;
    shown = false;
    selected = null;
  }

  void _newRound() {
    _resetPrompt();
    index = 0;
    questions = StudyListeningCatalog.build(
      widget.repo,
      widget.images.glossary!,
      direction,
    ).plan(widget.pool, random);
    _autoplay();
  }

  void _autoplay() {
    if (done || !widget.autoSpeak) return;
    final request = ticket;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (!mounted ||
          request != ticket ||
          done ||
          shown ||
          (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
        return;
      }
      unawaited(_speak());
    });
  }

  Future<void> _speak({bool slow = false}) async {
    if (done || playing) return;
    final request = ++ticket;
    final answer = questions[index].answer;
    final language = direction.target!;
    setState(() {
      playing = true;
      cueReady = false;
      unavailable = false;
    });
    bool ok;
    try {
      if (language == 'en') {
        await widget.voice.say(answer.cue, slow: slow);
        ok = widget.voice.available;
      } else {
        ok = await widget.voice.sayTranslation(
          answer.cue,
          language,
          slow: slow,
        );
      }
    } catch (_) {
      ok = false;
    }
    if (!mounted || request != ticket) return;
    setState(() {
      playing = false;
      cueReady = ok;
      unavailable = !ok;
    });
  }

  void _reveal([StudyListeningTerm? choice]) {
    if (shown || (choice != null && (!cueReady || playing))) return;
    setState(() {
      _stop();
      selected = choice;
      if (choice != null) widget.onPracticed?.call(direction, questions[index].answer.word.id);
      shown = true;
      unavailable = false;
    });
  }

  void _next() {
    if (done) return;
    setState(() {
      index++;
      _resetPrompt();
    });
    _autoplay();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && mounted) {
      setState(_stop);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  Widget _comparison(AppLocalizations l, StudyListeningTerm answer) => Card(
    key: const ValueKey('listen-comparison'),
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          if (selected != null) ...[
            Text(l.practiceYourChoice),
            Text(selected!.source, textAlign: TextAlign.center),
            const Divider(),
          ],
          Text(l.practiceCompare),
          const SizedBox(height: 10),
          SizedBox.square(
            dimension: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: GeneratedWordImage(
                  catalog: widget.images,
                  word: answer.word,
                  cacheWidth: 360,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            answer.target,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          Text(answer.source, textAlign: TextAlign.center),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final question = done ? null : questions[index];
    return Scaffold(
      appBar: AppBar(title: const UiText('Listen & pick')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              key: ValueKey('listen:${direction.name}:$index'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.previewLanguageNote, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  Text(
                    l.studyChooseDirection,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final mode in _directions)
                        ChoiceChip(
                          key: ValueKey('listen-direction:${mode.name}'),
                          selected: direction == mode,
                          label: Text(mode.title(l)),
                          onSelected: (_) {
                            if (direction != mode) {
                              setState(() {
                                direction = mode;
                                _newRound();
                              });
                            }
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (questions.isEmpty)
                    Text(l.ui126, textAlign: TextAlign.center)
                  else if (question == null) ...[
                    Icon(
                      Icons.check_circle_outline,
                      size: 56,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l.practiceComplete,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () => setState(_newRound),
                      child: Text(l.studyRestart),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l.studyFinish),
                    ),
                  ] else ...[
                    Text(l.guidedPosition(index + 1, questions.length)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (index + (shown ? 1 : 0)) / questions.length,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l.guidedListening,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 14),
                    FilledButton.tonalIcon(
                      key: const ValueKey('listen-replay'),
                      onPressed: playing ? null : () => _speak(),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: Text(
                        '${l.listen} · ${uiLanguageName(direction.target!)}',
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('listen-slow'),
                      onPressed: playing ? null : () => _speak(slow: true),
                      icon: const Icon(Icons.slow_motion_video_outlined),
                      label: Text(l.slow),
                    ),
                    if (playing) const LinearProgressIndicator(),
                    if (unavailable)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          l.voiceUnavailable,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (!shown) ...[
                      for (final choice in question.options)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: OutlinedButton(
                            key: ValueKey('listen-option:${choice.word.id}'),
                            onPressed: cueReady && !playing
                                ? () => _reveal(choice)
                                : null,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(48, 52),
                            ),
                            child: Text(
                              choice.source,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      TextButton(
                        key: const ValueKey('listen-reveal'),
                        onPressed: () => _reveal(),
                        child: Text(l.showAnswer),
                      ),
                      TextButton(
                        key: const ValueKey('listen-skip'),
                        onPressed: _next,
                        child: Text(l.ui67),
                      ),
                    ] else ...[
                      _comparison(l, question.answer),
                      const SizedBox(height: 12),
                      FilledButton(
                        key: const ValueKey('listen-next'),
                        onPressed: _next,
                        child: index == questions.length - 1
                            ? Text(l.studyFinish)
                            : const UiText('Next'),
                      ),
                    ],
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
