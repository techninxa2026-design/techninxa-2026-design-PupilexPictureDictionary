import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../core/repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../pilot/pilot_widgets.dart';
import '../transition/generated_word_images.dart';
import 'private_scenes.dart';
import 'picture_study.dart';
import 'study_visual_catalog.dart';

/// Self-check activities over a validated private dictionary. No access to
/// ProgressStore, the graded engine, answer history, XP, badges or leaderboards.
enum StudyGame { picture, find, scene, lightning, memory }

class StudyGames extends StatefulWidget {
  const StudyGames({
    super.key,
    required this.game,
    required this.title,
    required this.images,
    required this.repo,
    required this.pool,
    required this.voice,
    this.initialDirection,
    this.onPracticed,
  });
  final StudyGame game;
  final String title;
  final GeneratedWordImages images;
  final Repository repo;
  final List<Word> pool;
  final Speaker voice;
  final String? initialDirection;
  final void Function(StudyDirection, String)? onPracticed;

  @override
  State<StudyGames> createState() => _StudyGamesState();
}

class _StudyGamesState extends State<StudyGames> with WidgetsBindingObserver {
  final random = Random();
  late StudyDirection direction = StudyVisualCatalog.directions.firstWhere(
    (mode) => mode.name == widget.initialDirection,
    orElse: () => StudyDirection.englishBengali,
  );
  late StudyVisualCatalog catalog = StudyVisualCatalog.build(
    widget.repo,
    widget.images,
    direction,
  );
  int round = 0, speechTicket = 0;
  late List<Word> deck, choices;
  late Word caption;
  int index = 0;
  bool shown = false;
  String? pick;
  int seconds = 60;
  Timer? clock;
  bool paused = false;
  bool get timed => widget.game == StudyGame.lightning;
  Word get word => deck[index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    restart();
  }

  void restart() {
    clock?.cancel();
    speechTicket++;
    round++;
    unawaited(widget.voice.stop());
    index = 0;
    final n = switch (widget.game) {
      StudyGame.memory => 6,
      StudyGame.lightning => 20,
      StudyGame.scene => 8,
      _ => 10,
    };
    deck = catalog.round(
      widget.pool,
      random,
      limit: n,
      requiresAlternatives:
          widget.game == StudyGame.picture ||
          widget.game == StudyGame.find ||
          widget.game == StudyGame.lightning,
      distinctTargets: widget.game == StudyGame.memory,
      unambiguousScene: widget.game == StudyGame.scene,
    );
    seconds = 60;
    paused = false;
    if (deck.isNotEmpty) prepare();
    if (timed && deck.isNotEmpty) {
      clock = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || seconds == 0 || index >= deck.length) {
          timer.cancel();
          return;
        }
        if (!paused && ModalRoute.of(context)?.isCurrent == true) {
          if (seconds == 1) {
            speechTicket++;
            unawaited(widget.voice.stop());
          }
          setState(() => seconds--);
        }
      });
    }
  }

  void prepare() {
    speechTicket++;
    shown = false;
    pick = null;
    choices = catalog.choices(word, random);
    final others = choices.where((w) => w.id != word.id).toList();
    caption = others.isEmpty || random.nextBool() ? word : others.first;
  }

  String label(Word word) => catalog.term(word.id)!.label;

  void chooseDirection(StudyDirection next) {
    if (next == direction) return;
    setState(() {
      direction = next;
      catalog = StudyVisualCatalog.build(widget.repo, widget.images, direction);
      restart();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      speechTicket++;
      unawaited(widget.voice.stop());
    }
    if (timed && state != AppLifecycleState.resumed && mounted && !paused) {
      setState(() => paused = true);
    }
  }

  @override
  void dispose() {
    clock?.cancel();
    speechTicket++;
    unawaited(widget.voice.stop());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> speak(bool slow) async {
    if (deck.isEmpty || index >= deck.length || paused || seconds == 0) return;
    final request = ++speechTicket;
    final language = direction.target!;
    bool ok;
    try {
      if (language == 'en') {
        await widget.voice.say(word.speech, slow: slow);
        ok = widget.voice.available;
      } else {
        ok = await widget.voice.sayTranslation(
          label(word),
          language,
          slow: slow,
        );
      }
    } catch (_) {
      ok = false;
    }
    if (!mounted || request != speechTicket || ok) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).voiceUnavailable)),
      );
  }

  void select(String? choice) {
    if (shown || paused || seconds == 0) return;
    if (choice != null) widget.onPracticed?.call(direction, word.id);
    setState(() {
      shown = true;
      pick = choice;
    });
  }

  Widget photo(Word w, {double size = 174}) => Center(
    child: Container(
      height: size,
      width: size,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: GeneratedWordImage(
        catalog: widget.images,
        word: w,
        cacheWidth: 440,
      ),
    ),
  );

  Widget answer(AppLocalizations l) {
    final pair = widget.images.glossary!.meaning(word.id)!;
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Card(
        key: const ValueKey('practice-comparison'),
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (pick != null) ...[
                Text(l.practiceYourChoice, style: theme.textTheme.labelLarge),
                Text(pick!, textAlign: TextAlign.center),
                const Divider(height: 24),
              ],
              Text(l.practiceCompare, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              photo(word, size: 112),
              Text(
                label(word),
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              Text(switch (direction.target) {
                'bn' => '${word.display} · ${pair.es}',
                'es' => '${word.display} · ${pair.bn}',
                _ => '${pair.bn} · ${pair.es}',
              }, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget prompt(AppLocalizations l) {
    final theme = Theme.of(context);
    final title = Text(
      label(word),
      textAlign: TextAlign.center,
      style: theme.textTheme.headlineSmall,
    );
    switch (widget.game) {
      case StudyGame.scene:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title,
            const SizedBox(height: 8),
            Text(l.practicePick, textAlign: TextAlign.center),
            const SizedBox(height: 10),
            _Hunt(
              key: ValueKey((round, word.id)),
              images: widget.images,
              word: word,
              shown: shown,
              onPick: (id) => select(catalog.term(id)?.label),
            ),
          ],
        );
      case StudyGame.picture:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            photo(word),
            const SizedBox(height: 12),
            if (!shown)
              for (final (i, w) in choices.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    key: ValueKey('practice-option:$i'),
                    onPressed: () => select(label(w)),
                    child: Text(label(w)),
                  ),
                ),
          ],
        );
      case StudyGame.find:
        return Column(
          children: [
            title,
            const SizedBox(height: 10),
            if (!shown)
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final (i, w) in choices.indexed)
                    Semantics(
                      label: '${l.practiceCard} ${i + 1}',
                      button: true,
                      child: Material(
                        color: Colors.white,
                        clipBehavior: Clip.antiAlias,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          key: ValueKey('practice-option:$i'),
                          onTap: () => select(label(w)),
                          child: SizedBox.square(
                            dimension: (MediaQuery.sizeOf(context).width * .39)
                                .clamp(96, 180)
                                .toDouble(),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: GeneratedWordImage(
                                    catalog: widget.images,
                                    word: w,
                                    cacheWidth: 360,
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  left: 4,
                                  child: CircleAvatar(
                                    radius: 12,
                                    child: Text('${i + 1}'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        );
      case StudyGame.lightning:
        return Column(
          children: [
            photo(word),
            const SizedBox(height: 10),
            Text(
              label(caption),
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            if (!shown)
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  for (final (i, value) in [l.ui242, l.ui243].indexed)
                    OutlinedButton(
                      key: ValueKey('practice-option:$i'),
                      onPressed: () => select(value),
                      child: Text(value),
                    ),
                ],
              ),
          ],
        );
      case StudyGame.memory:
        throw StateError('Memory has its own board');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final done = seconds == 0 || index == deck.length;
    return Scaffold(
      appBar: AppBar(
        title: UiText(widget.title),
        actions: [
          if (timed && !done) ...[
            Text('$seconds', style: Theme.of(context).textTheme.titleMedium),
            IconButton(
              key: const ValueKey('practice-clock'),
              tooltip: paused ? l.practicePlay : l.practicePause,
              icon: Icon(
                paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
              ),
              onPressed: () => setState(() => paused = !paused),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              key: ValueKey('practice:$round:$index:$done'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.previewLanguageNote,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(l.studyChooseDirection),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final mode in StudyVisualCatalog.directions)
                        ChoiceChip(
                          key: ValueKey('practice-direction:${mode.name}'),
                          label: Text(mode.title(l)),
                          selected: mode == direction,
                          onSelected: (_) => chooseDirection(mode),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (done) ...[
                    Icon(
                      Icons.auto_stories_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 72,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      deck.isEmpty
                          ? l.ui126
                          : seconds == 0
                          ? l.practiceTime
                          : l.practiceComplete,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () => setState(restart),
                      child: Text(l.studyRestart),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l.studyFinish),
                    ),
                  ] else if (widget.game == StudyGame.memory)
                    _Pairs(
                      key: ValueKey(round),
                      words: deck,
                      images: widget.images,
                      labels: {for (final w in deck) w.id: label(w)},
                      onMatch: (id) => widget.onPracticed?.call(direction, id),
                      onFinish: () => setState(() => index = deck.length),
                    )
                  else if (paused)
                    FilledButton(
                      onPressed: () => setState(() => paused = false),
                      child: Text(l.practicePlay),
                    )
                  else ...[
                    Text(l.studyPosition(index + 1, deck.length)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: timed
                          ? seconds / 60
                          : (index + (shown ? 1 : 0)) / deck.length,
                    ),
                    const SizedBox(height: 16),
                    if (shown ||
                        widget.game == StudyGame.find ||
                        widget.game == StudyGame.scene)
                      Wrap(
                        spacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final slow in [false, true])
                            TextButton.icon(
                              key: ValueKey(
                                slow ? 'practice-slow' : 'practice-listen',
                              ),
                              onPressed: () => speak(slow),
                              label: Text(slow ? l.slow : l.listen),
                              icon: Icon(
                                slow
                                    ? Icons.slow_motion_video
                                    : Icons.volume_up_rounded,
                              ),
                            ),
                        ],
                      ),
                    prompt(l),
                    const SizedBox(height: 10),
                    if (shown) ...[
                      answer(l),
                      const SizedBox(height: 10),
                      FilledButton(
                        key: const ValueKey('practice-advance'),
                        onPressed: () => setState(() {
                          speechTicket++;
                          unawaited(widget.voice.stop());
                          index++;
                          if (index < deck.length) prepare();
                        }),
                        child: Text(
                          index == deck.length - 1
                              ? l.studyFinish
                              : l.studyNext,
                        ),
                      ),
                    ] else
                      TextButton(
                        key: const ValueKey('practice-reveal'),
                        onPressed: () => select(null),
                        child: Text(l.showAnswer),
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

class _Hunt extends StatefulWidget {
  const _Hunt({
    super.key,
    required this.images,
    required this.word,
    required this.onPick,
    required this.shown,
  });
  final GeneratedWordImages images;
  final Word word;
  final bool shown;
  final ValueChanged<String> onPick;
  @override
  State<_Hunt> createState() => _HuntState();
}

class _HuntState extends State<_Hunt> {
  Future<(PreviewPage, Uint8List)> load() async {
    final page = (await widget.images.scenes)!.page(
      widget.word.topicId,
      widget.word.page,
    )!;
    return (page, await page.read());
  }

  late final content = load();
  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: content,
    builder: (context, snap) {
      if (snap.hasError) {
        return Text(AppLocalizations.of(context).previewUnavailable);
      }
      if (!snap.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final (page, bytes) = snap.data!;
      final geometry = page.geometry;
      final target = geometry.regions.firstWhere(
        (r) => r.senseId == widget.word.id,
      );
      return Column(
        children: [
          AspectRatio(
            aspectRatio: page.width / page.height,
            child: InteractiveViewer(
              key: ValueKey(widget.shown),
              maxScale: 6,
              child: LayoutBuilder(
                builder: (context, box) => GestureDetector(
                  excludeFromSemantics: true,
                  onTapUp: widget.shown
                      ? null
                      : (tap) {
                          final hit = geometry.hit(
                            Offset(
                              tap.localPosition.dx / box.maxWidth,
                              tap.localPosition.dy / box.maxHeight,
                            ),
                          );
                          if (hit != null) widget.onPick(hit.senseId);
                        },
                  child: CustomPaint(
                    foregroundPainter: SceneRegionPainter(
                      widget.shown ? [target] : geometry.regions,
                      widget.shown ? target.senseId : null,
                      Theme.of(context).colorScheme.primary,
                    ),
                    child: Image.memory(
                      bytes,
                      cacheWidth: min(1600, page.width),
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!widget.shown)
            Wrap(
              spacing: 6,
              children: [
                for (final r in geometry.regions)
                  ActionChip(
                    key: ValueKey('practice-region:${r.order}'),
                    label: Text('${r.order + 1}'),
                    onPressed: () => widget.onPick(r.senseId),
                  ),
              ],
            ),
        ],
      );
    },
  );
}

typedef _Face = ({Word word, bool picture});

class _Pairs extends StatefulWidget {
  const _Pairs({
    super.key,
    required this.words,
    required this.images,
    required this.labels,
    required this.onFinish,
    required this.onMatch,
  });
  final List<Word> words;
  final GeneratedWordImages images;
  final Map<String, String> labels;
  final VoidCallback onFinish;
  final ValueChanged<String> onMatch;
  @override
  State<_Pairs> createState() => _PairsState();
}

class _PairsState extends State<_Pairs> with WidgetsBindingObserver {
  int moves = 0, elapsed = 0;
  Timer? ticker;
  bool active = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  late final cards = <_Face>[
    for (final w in widget.words) ...[
      (word: w, picture: true),
      (word: w, picture: false),
    ],
  ]..shuffle();
  final kept = <String>{};
  int? first, second;
  void flip(int i) {
    if (second != null || first == i || kept.contains(cards[i].word.id)) return;
    ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (active && mounted && ModalRoute.of(context)?.isCurrent == true) {
        setState(() => elapsed++);
      }
    });
    setState(() {
      if (first == null) {
        first = i;
        return;
      }
      moves++;
      if (cards[first!].word.id == cards[i].word.id) {
        kept.add(cards[i].word.id);
        widget.onMatch(cards[i].word.id);
        if (kept.length == widget.words.length) ticker?.cancel();
        first = null;
      } else {
        second = i;
      }
    });
  }

  Widget face(int i, AppLocalizations l) {
    final card = cards[i];
    final paired = kept.contains(card.word.id);
    final visible = paired || first == i || second == i;
    final theme = Theme.of(context);
    final color = paired
        ? theme.colorScheme.secondaryContainer
        : visible
        ? theme.colorScheme.surfaceContainerHigh
        : theme.colorScheme.primaryContainer;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('practice-card:$i'),
        onTap: visible || second != null ? null : () => flip(i),
        child: Container(
          alignment: Alignment.center,
          constraints: const BoxConstraints(minHeight: 96),
          padding: const EdgeInsets.all(6),
          child: !visible
              ? Semantics(
                  label: '${l.practiceCard} ${i + 1}',
                  excludeSemantics: true,
                  child: Text('${i + 1}', style: theme.textTheme.titleLarge),
                )
              : card.picture
              ? Semantics(
                  label: card.word.display,
                  image: true,
                  child: Container(
                    height: 88,
                    color: Colors.white,
                    child: GeneratedWordImage(
                      catalog: widget.images,
                      word: card.word,
                      cacheWidth: 240,
                    ),
                  ),
                )
              : Text(widget.labels[card.word.id]!, textAlign: TextAlign.center),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.practicePair),
        Wrap(
          spacing: 16,
          children: [
            Text('${l.ui334}  $moves', key: const ValueKey('pair-moves')),
            Text(
              "${l.ui335}  ${elapsed ~/ 60}:${(elapsed % 60).toString().padLeft(2, '0')}",
            ),
            Text('${l.ui336}  ${kept.length}/${widget.words.length}'),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: kept.length / widget.words.length),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, box) {
            final columns = box.maxWidth >= 480
                ? 4
                : box.maxWidth >= 300 &&
                      MediaQuery.textScalerOf(context).scale(14) < 20
                ? 3
                : 2;
            final width = (box.maxWidth - 8 * (columns - 1)) / columns;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < cards.length; i++)
                  SizedBox(width: width, child: face(i, l)),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        if (second != null)
          FilledButton.tonal(
            key: const ValueKey('practice-retry-pair'),
            onPressed: () => setState(() {
              first = null;
              second = null;
            }),
            child: Text(l.practiceTry),
          ),
        if (kept.length == widget.words.length)
          FilledButton(
            key: const ValueKey('practice-end-pairs'),
            onPressed: widget.onFinish,
            child: Text(l.studyFinish),
          ),
      ],
    );
  }
}
