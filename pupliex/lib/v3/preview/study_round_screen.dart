import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import '../../l10n/ui_text.dart';
import '../transition/generated_word_images.dart';
import 'picture_study.dart';
import 'study_production.dart';
import 'study_review_schedule.dart';
import 'study_review_stats.dart';
import 'study_round.dart';

Future<bool> playStudyTarget(
  Speaker voice,
  StudyProductionPrompt prompt,
  StudyDirection direction, {
  bool slow = false,
}) async {
  try {
    if (direction.target == 'en') {
      await voice.say(prompt.word.speech, slow: slow);
      return voice.available;
    }
    return await voice.sayTranslation(
      prompt.target,
      direction.target!,
      slow: slow,
    );
  } catch (_) {
    return false;
  }
}

class StudyRoundScreen extends StatefulWidget {
  const StudyRoundScreen({
    super.key,
    required this.kind,
    required this.images,
    required this.pool,
    this.topic,
  });

  final StudyRoundKind kind;
  final GeneratedWordImages images;
  final List<Word> pool;
  final Topic? topic;

  @override
  State<StudyRoundScreen> createState() => _StudyRoundScreenState();
}

class _StudyRoundScreenState extends State<StudyRoundScreen>
    with WidgetsBindingObserver {
  late final store = context.read<ProgressStore>();
  late final direction = draftCourseDirection(store.studyCourse);
  late final Speaker voice;
  final input = TextEditingController();
  StudyRound? round;
  bool loading = true, busy = false, failed = false;
  bool revealed = false,
      playing = false,
      heard = false,
      textCue = false,
      unavailable = false;
  int epoch = 0;
  bool get guided => widget.kind == StudyRoundKind.lesson;
  bool get daily => widget.kind == StudyRoundKind.daily;

  @override
  void initState() {
    super.initState();
    voice = context.read<Speaker>();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  Future<void> _open() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final plan = await StudyRound.open(
        kind: widget.kind,
        history: store.studyHistory(direction.name),
        direction: direction,
        prompts: StudyProductionCatalog.build(
          widget.pool,
          widget.images.glossary!,
          direction,
          tiles: false,
        ),
        topic: widget.topic?.id,
      );
      if (!mounted) return;
      if (!await plan.checkpoint()) throw StateError('Checkpoint save failed');
      if (!mounted) return;
      setState(() {
        round = plan;
        loading = false;
      });
      _autoPlay();
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          loading = false;
        });
      }
    }
  }

  void _autoPlay() {
    final token = epoch;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          token != epoch ||
          round!.complete ||
          !store.autoSpeak ||
          ModalRoute.of(context)?.isCurrent != true ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      if (round!.teaching ||
          round!.current.skill == StudyReviewSkill.listening) {
        unawaited(_play());
      }
    });
  }

  Future<void> _play({bool slow = false}) async {
    if (busy || playing || round!.complete) return;
    final request = ++epoch;
    setState(() {
      playing = true;
      unavailable = false;
    });
    final ok = await playStudyTarget(
      voice,
      round!.current.prompt,
      direction,
      slow: slow,
    );
    if (!mounted || request != epoch) return;
    setState(() {
      playing = false;
      unavailable = !ok;
      if (!revealed && !textCue && ok) heard = true;
      if (!ok && !heard && !revealed) textCue = true;
    });
  }

  void _stop() {
    ++epoch;
    unawaited(voice.stop());
    playing = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) setState(_stop);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    input.dispose();
    super.dispose();
  }

  Future<void> _advance([bool? remembered]) async {
    if (busy || round == null || round!.complete) return;
    setState(() {
      busy = true;
      _stop();
    });
    final ok = await round!.advance(
      remembered: remembered,
      heard: heard && !textCue,
    );
    if (!mounted) return;
    setState(() {
      busy = false;
      if (ok) {
        input.clear();
        revealed = heard = unavailable = textCue = false;
      }
    });
    if (ok) {
      _autoPlay();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = switch (widget.kind) {
      StudyRoundKind.lesson => widget.topic!.title,
      StudyRoundKind.daily => uiText(context, 'Daily challenge'),
      StudyRoundKind.cards => uiText(context, 'Flashcards'),
      StudyRoundKind.mixed => uiText(context, 'Mixed practice'),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title, overflow: TextOverflow.ellipsis)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: loading
                ? const CircularProgressIndicator()
                : failed
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l.saveFailed),
                      TextButton(onPressed: _open, child: Text(l.retry)),
                    ],
                  )
                : round!.complete
                ? _finish(l)
                : _card(l, round!),
          ),
        ),
      ),
    );
  }

  Widget _finish(AppLocalizations l) {
    final done = round!.history.completedDaily(round!.day);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_stories_rounded,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            daily && done
                ? l.offlineTodayDone
                : round!.tasks.isEmpty
                ? l.courseSkillUnavailable
                : guided
                ? l.guidedComplete
                : l.practiceComplete,
            key: const ValueKey('course-round-finished'),
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(direction.title(l)),
          const SizedBox(height: 8),
          Text(l.draftReviewNote, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          if (guided && widget.pool.any((w) => !round!.history.practiced(w.id)))
            FilledButton.icon(
              onPressed: _open,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(l.guidedNextLesson),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.studyFinish),
          ),
        ],
      ),
    );
  }

  Widget _card(AppLocalizations l, StudyRound plan) {
    final theme = Theme.of(context);
    final prompt = plan.current.prompt;
    final skill = plan.current.skill;
    final listening =
        !plan.teaching && skill == StudyReviewSkill.listening && !textCue;
    final typing = !plan.teaching && skill == StudyReviewSkill.production;
    final show = plan.teaching || revealed;
    final last = plan.index + 1 == plan.total;
    final heading = plan.teaching
        ? l.guidedTeach
        : plan.retrying
        ? l.guidedRetry
        : listening
        ? l.draftReviewListening
        : typing
        ? l.guidedProduction
        : l.draftReviewSource;
    return SingleChildScrollView(
      key: ValueKey((plan.teaching, plan.index, prompt.word.id)),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Text(direction.title(l), style: theme.textTheme.titleSmall),
              Text(l.guidedPosition(plan.index + 1, plan.total)),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (plan.index + 1) / plan.total,
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 12),
          if (!guided && plan.tasks.length < 10 && plan.index == 0)
            Text(
              l.shortMixedQuiz(plan.tasks.length, 10),
              style: theme.textTheme.bodySmall,
            ),
          Text(
            heading,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          if (!listening || show) ...[
            Container(
              height: (MediaQuery.sizeOf(context).height * .22).clamp(
                96.0,
                192.0,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.all(12),
              child: GeneratedWordImage(
                catalog: widget.images,
                word: prompt.word,
                cacheWidth: 560,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              prompt.source,
              key: const ValueKey('course-round-source'),
              locale: Locale(direction.source),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
          ],
          if (show) ...[
            if (input.text.trim().isNotEmpty) ...[
              Text(l.studyYourAnswer, textAlign: TextAlign.center),
              Text(input.text, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Text(
                prompt.target,
                key: const ValueKey('course-round-target'),
                locale: Locale(direction.target!),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
          if (show || listening)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                IconButton.filledTonal(
                  key: const ValueKey('course-round-voice'),
                  tooltip: '${l.listen} · ${uiLanguageName(direction.target!)}',
                  onPressed: playing || busy ? null : () => _play(),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
                IconButton(
                  tooltip: l.slow,
                  onPressed: playing || busy ? null : () => _play(slow: true),
                  icon: const Icon(Icons.slow_motion_video_rounded),
                ),
              ],
            ),
          if (unavailable)
            Text(l.voiceUnavailable, textAlign: TextAlign.center),
          if (!show && listening && !heard)
            TextButton(
              key: const ValueKey('course-round-text'),
              onPressed: () => setState(() {
                _stop();
                textCue = true;
              }),
              child: Text(l.offlineTryText),
            ),
          const SizedBox(height: 12),
          if (plan.teaching || plan.retrying && revealed)
            FilledButton(
              key: const ValueKey('course-round-next'),
              onPressed: busy ? null : () => _advance(),
              child: Text(
                last
                    ? (plan.teaching ? l.practice : l.studyFinish)
                    : uiText(context, 'Continue'),
              ),
            ),
          if (!show) ...[
            if (typing) ...[
              TextField(
                key: const ValueKey('course-round-input'),
                controller: input,
                hintLocales: [Locale(direction.target!)],
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  labelText: l.answer,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: input,
              builder: (_, value, _) => FilledButton(
                key: const ValueKey('course-round-reveal'),
                onPressed:
                    busy ||
                        playing ||
                        (listening && !heard) ||
                        !value.composing.isCollapsed
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        setState(() {
                          _stop();
                          revealed = true;
                        });
                      },
                child: Text(l.productionCompare),
              ),
            ),
          ],
          if (revealed && !plan.retrying) ...[
            FilledButton.icon(
              key: const ValueKey('course-round-remembered'),
              onPressed: busy ? null : () => _advance(true),
              icon: const Icon(Icons.check_rounded),
              label: Text(l.draftReviewRemembered),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('course-round-again'),
              onPressed: busy ? null : () => _advance(false),
              icon: const Icon(Icons.replay_rounded),
              label: Text(l.draftReviewAgain),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            l.draftReviewNote,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
