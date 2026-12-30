import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import '../transition/generated_word_images.dart';
import 'picture_study.dart';
import 'study_production.dart';
import 'study_review_schedule.dart';

const _directions = [
  StudyDirection.englishBengali,
  StudyDirection.bengaliEnglish,
  StudyDirection.englishSpanish,
];

/// Spaced learner-rated practice for the private dictionary. Actual graded
/// per-course skill mastery remains the responsibility of reviewed courses.
class StudyReview extends StatefulWidget {
  const StudyReview({
    super.key,
    required this.images,
    required this.pool,
    required this.voice,
    this.initialDirection,
    this.initialSkill = StudyReviewSkill.recognition,
    this.onPracticed,
  });
  final GeneratedWordImages images;
  final List<Word> pool;
  final Speaker voice;
  final String? initialDirection;
  final StudyReviewSkill initialSkill;
  final void Function(StudyDirection, String)? onPracticed;

  @override
  State<StudyReview> createState() => _StudyReviewState();
}

class _StudyReviewState extends State<StudyReview> with WidgetsBindingObserver {
  late StudyDirection direction = _directions.firstWhere(
    (d) => d.name == widget.initialDirection,
    orElse: () => StudyDirection.englishBengali,
  );
  late StudyReviewSkill skill = widget.initialSkill;
  StudyReviewSchedule? schedule;
  List<StudyProductionPrompt>? deck;
  final input = TextEditingController();
  int index = 0, ticket = 0;
  bool loading = true, saving = false, playing = false, failed = false;
  bool revealed = false, cueReady = false, voiceUnavailable = false;
  StudyProductionPrompt? get prompt =>
      deck != null && index < deck!.length ? deck![index] : null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  void _resetPrompt() {
    input.clear();
    revealed = false;
    cueReady = false;
    playing = false;
    voiceUnavailable = false;
  }

  Future<void> _load() async {
    final request = ++ticket;
    final d = direction, s = skill;
    setState(() {
      loading = true;
      failed = false;
      schedule = null;
      deck = null;
      index = 0;
      _resetPrompt();
    });
    try {
      await widget.voice.stop();
      final prefs = await SharedPreferences.getInstance();
      final prompts = StudyProductionCatalog.build(
        widget.pool,
        widget.images.glossary!,
        d,
        tiles: false,
      );
      final result = await StudyReviewSchedule.open(
        prefs,
        direction: d,
        skill: s,
        prompts: prompts,
      );
      if (mounted && request == ticket) {
        setState(() {
          schedule = result;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted && request == ticket) {
        setState(() {
          loading = false;
          failed = true;
        });
      }
    }
  }

  void _start(List<StudyProductionPrompt> prompts) {
    if (prompts.isEmpty || saving) return;
    ++ticket;
    unawaited(widget.voice.stop());
    setState(() {
      deck = List.unmodifiable(prompts.take(8));
      index = 0;
      _resetPrompt();
    });
  }

  Future<void> _listen({bool slow = false}) async {
    final p = prompt;
    if (p == null || playing || saving) return;
    final request = ++ticket;
    final target = direction.target!;
    setState(() {
      playing = true;
      voiceUnavailable = false;
    });
    bool ok;
    try {
      if (target == 'en') {
        await widget.voice.say(p.word.speech, slow: slow);
        ok = widget.voice.available;
      } else {
        ok = await widget.voice.sayTranslation(p.target, target, slow: slow);
      }
    } catch (_) {
      ok = false;
    }
    if (mounted && request == ticket) {
      setState(() {
        playing = false;
        voiceUnavailable = !ok;
        if (!revealed) cueReady = ok;
      });
    }
  }

  void _reveal() {
    if (revealed || playing || !input.value.composing.isCollapsed) return;
    FocusScope.of(context).unfocus();
    setState(() => revealed = true);
  }

  void _advance() {
    ++ticket;
    unawaited(widget.voice.stop());
    FocusScope.of(context).unfocus();
    setState(() {
      index++;
      if (index >= deck!.length) deck = null;
      _resetPrompt();
    });
  }

  Future<void> _rate(bool remembered) async {
    final p = prompt, data = schedule;
    if (saving ||
        p == null ||
        data == null ||
        !revealed ||
        skill == StudyReviewSkill.listening && !cueReady) {
      return;
    }
    setState(() => saving = true);
    final ok = await data.rate(p, remembered: remembered);
    if (!mounted) return;
    setState(() => saving = false);
    if (ok) {
      widget.onPracticed?.call(direction, p.word.id);
      _advance();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      // Refresh the due count on returning from a different app.
      setState(() {});
    } else {
      // Loading local reminder data need not be cancelled by backgrounding.
      if (!loading) ++ticket;
      unawaited(widget.voice.stop());
      setState(() {
        playing = false;
        if (!revealed) cueReady = false;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ++ticket;
    unawaited(widget.voice.stop());
    input.dispose();
    super.dispose();
  }

  String _skillLabel(AppLocalizations l, StudyReviewSkill s) => switch (s) {
    StudyReviewSkill.recognition => l.draftReviewRecognition,
    StudyReviewSkill.listening => l.draftReviewListening,
    StudyReviewSkill.production => l.draftReviewProduction,
    StudyReviewSkill.speech => l.draftReviewSpeech,
  };

  Widget _image(StudyProductionPrompt p) => Center(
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
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), theme = Theme.of(context);
    final data = schedule, p = prompt;
    final due = data?.due ?? const <StudyProductionPrompt>[];
    final fresh = data?.newWords ?? const <StudyProductionPrompt>[];
    final allowRate =
        !saving &&
        !playing &&
        (skill != StudyReviewSkill.listening || cueReady);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.draftReviewTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              key: ValueKey(
                'review-scroll:${direction.name}:${skill.name}:$index:${p != null}',
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.draftReviewNote, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 10),
                  Text(
                    l.studyChooseDirection,
                    style: theme.textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final d in _directions)
                        ChoiceChip(
                          key: ValueKey('review-direction:${d.name}'),
                          label: Text(d.title(l)),
                          selected: direction == d,
                          onSelected: loading || saving
                              ? null
                              : (_) {
                                  if (d == direction) return;
                                  FocusScope.of(context).unfocus();
                                  direction = d;
                                  unawaited(_load());
                                },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(l.draftReviewSkill, style: theme.textTheme.titleMedium),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final s in StudyReviewSkill.values)
                        ChoiceChip(
                          key: ValueKey('review-skill:${s.name}'),
                          label: Text(_skillLabel(l, s)),
                          selected: skill == s,
                          onSelected: loading || saving
                              ? null
                              : (_) {
                                  if (s == skill) return;
                                  FocusScope.of(context).unfocus();
                                  skill = s;
                                  unawaited(_load());
                                },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (loading)
                    const Center(child: CircularProgressIndicator())
                  else if (failed) ...[
                    Text(l.courseUnavailable, textAlign: TextAlign.center),
                    TextButton(onPressed: _load, child: Text(l.retry)),
                  ] else if (data != null) ...[
                    Text(
                      l.draftReviewCounts(
                        due.length,
                        fresh.length,
                        data.scheduledCount,
                      ),
                      key: const ValueKey('review-counts'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    if (p == null) ...[
                      if (due.isEmpty && fresh.isEmpty)
                        Text(
                          data.totalCount == 0
                              ? l.ui126
                              : l.draftReviewCaughtUp,
                          textAlign: TextAlign.center,
                        ),
                      FilledButton(
                        key: const ValueKey('review-due'),
                        onPressed: due.isEmpty ? null : () => _start(due),
                        child: Text(l.draftReviewDue),
                      ),
                      OutlinedButton(
                        key: const ValueKey('review-new'),
                        onPressed: fresh.isEmpty ? null : () => _start(fresh),
                        child: Text(l.draftReviewNew),
                      ),
                    ] else ...[
                      Text(l.guidedPosition(index + 1, deck!.length)),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: index / deck!.length),
                      const SizedBox(height: 12),
                      Text(switch (skill) {
                        StudyReviewSkill.recognition => l.draftReviewSource,
                        StudyReviewSkill.listening => l.guidedListening,
                        StudyReviewSkill.production => l.guidedProduction,
                        StudyReviewSkill.speech => l.speakingPrompt,
                      }, textAlign: TextAlign.center),
                      if (skill == StudyReviewSkill.production) ...[
                        _image(p),
                        Text(
                          p.source,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ] else if (skill != StudyReviewSkill.listening)
                        Text(
                          p.target,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                      const SizedBox(height: 8),
                      if (skill != StudyReviewSkill.production || revealed) ...[
                        OutlinedButton.icon(
                          key: const ValueKey('review-listen'),
                          onPressed: playing || saving ? null : () => _listen(),
                          icon: const Icon(Icons.volume_up),
                          label: Text(
                            '${l.listen} · ${uiLanguageName(direction.target!)}',
                          ),
                        ),
                        TextButton(
                          onPressed: playing || saving
                              ? null
                              : () => _listen(slow: true),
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
                      ],
                      if (!revealed) ...[
                        if (skill == StudyReviewSkill.production)
                          TextField(
                            key: const ValueKey('review-input'),
                            controller: input,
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
                          builder: (_, value, _) => FilledButton(
                            key: const ValueKey('review-reveal'),
                            onPressed: playing || !value.composing.isCollapsed
                                ? null
                                : _reveal,
                            child: Text(l.productionCompare),
                          ),
                        ),
                      ] else ...[
                        Card(
                          key: const ValueKey('review-reference'),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                if (skill != StudyReviewSkill.production)
                                  _image(p),
                                if (input.text.trim().isNotEmpty) ...[
                                  Text(l.studyYourAnswer),
                                  Text(input.text, textAlign: TextAlign.center),
                                  const Divider(),
                                ],
                                Text(p.source, textAlign: TextAlign.center),
                                Text(
                                  p.target,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (skill == StudyReviewSkill.listening && !cueReady)
                          Text(
                            l.draftReviewVoiceRequired,
                            textAlign: TextAlign.center,
                          ),
                        FilledButton(
                          key: const ValueKey('review-remembered'),
                          onPressed: allowRate ? () => _rate(true) : null,
                          child: Text(l.draftReviewRemembered),
                        ),
                        OutlinedButton(
                          key: const ValueKey('review-again'),
                          onPressed: allowRate ? () => _rate(false) : null,
                          child: Text(l.draftReviewAgain),
                        ),
                      ],
                      TextButton(
                        key: const ValueKey('review-skip'),
                        onPressed: saving ? null : _advance,
                        child: Text(l.ui67),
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
