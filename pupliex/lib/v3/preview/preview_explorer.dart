import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../core/progress_store.dart';
import '../../theme/motion_prefs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../pilot/pilot_catalog.dart';
import '../pilot/pilot_widgets.dart';
import '../transition/generated_word_images.dart';
import 'picture_study.dart';
import 'private_scenes.dart';
import 'translation_panel.dart';

/// Used only on the topic and reference routes. No score/progress callbacks.
class PreviewExplorer extends StatelessWidget {
  const PreviewExplorer({
    super.key,
    required this.images,
    required this.topic,
    required this.page,
    this.onOpenWord,
    this.focusWordId,
  });
  final GeneratedWordImages images;
  final Topic topic;
  final int page;
  final ValueChanged<Word>? onOpenWord;
  final String? focusWordId;

  @override
  Widget build(BuildContext context) => FutureBuilder<PrivateScenes?>(
    future: images.scenes,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const _Loading();
      }
      final draft = snapshot.data?.page(topic.id, page);
      if (draft == null) return const UiText('Scene unavailable');
      return _ExplorePage(
        key: ValueKey((draft, focusWordId)),
        focusWordId: focusWordId,
        images: images,
        topicTitle: topic.title,
        page: draft,
        words: {for (final word in topic.wordsOnPage(page)) word.id: word},
        onOpenWord: onOpenWord,
      );
    },
  );
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(24),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _ExplorePage extends StatefulWidget {
  const _ExplorePage({
    super.key,
    required this.page,
    required this.words,
    required this.onOpenWord,
    required this.images,
    required this.topicTitle,
    required this.focusWordId,
  });
  final PreviewPage page;
  final GeneratedWordImages images;
  final String topicTitle;
  final String? focusWordId;
  final Map<String, Word> words;
  final ValueChanged<Word>? onOpenWord;

  @override
  State<_ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<_ExplorePage>
    with SingleTickerProviderStateMixin {
  late final Future<Uint8List> bytes = widget.page.read();
  final zoom = TransformationController();
  late final AnimationController _focusAnimation;
  Matrix4Tween? _focusTween;

  @override
  void initState() {
    super.initState();
    _focusAnimation =
        AnimationController(vsync: this, duration: MotionPrefs.hotspotSelect)
          ..addListener(() {
            final tween = _focusTween;
            if (tween != null) {
              zoom.value = tween.transform(
                Curves.easeOutCubic.transform(_focusAnimation.value),
              );
            }
          });
  }

  void _stopFocus() {
    _focusAnimation.stop();
    _focusTween = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPrefs.reduced(context) && _focusTween != null) {
      final target = Matrix4.copy(_focusTween!.end!);
      _stopFocus();
      zoom.value = target;
    }
  }

  final viewport = GlobalKey();
  SceneRegion? selected;
  PreviewGroup? group;
  bool numbers = true;
  bool _initialFocusScheduled = false;

  @override
  void dispose() {
    _focusAnimation.dispose();
    zoom.dispose();
    super.dispose();
  }

  void study() {
    final ids =
        group?.wordIds ??
        widget.page.geometry.regions.map((region) => region.senseId);
    final voice = context.read<Speaker>();
    final study = PictureStudy(
      words: List.unmodifiable(ids.map((id) => widget.words[id]!)),
      images: widget.images,
      heading: group?.label ?? widget.topicTitle,
      voice: voice,
    );
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => Provider<Speaker>.value(value: voice, child: study),
      ),
    );
  }

  void reset() {
    _stopFocus();
    zoom.value = Matrix4.identity();
    setState(() {
      selected = null;
      group = null;
    });
  }

  void selectGroup(int index) {
    if (index < 0) {
      reset();
      return;
    }
    final next = widget.page.groups[index];
    final bounds = widget.page.geometry.regions
        .where((region) => next.wordIds.contains(region.senseId))
        .map((region) => region.bounds)
        .reduce((a, b) => a.expandToInclude(b));
    setState(() {
      group = next;
      selected = null;
    });
    focusBounds(bounds, .86);
  }

  void select(SceneRegion region) {
    setState(() {
      selected = region;
      // After a pan the user can select a picture outside the filter.
      if (group != null && !group!.wordIds.contains(region.senseId)) {
        group = widget.page.groups.firstWhere(
          (g) => g.wordIds.contains(region.senseId),
        );
      }
    });
    focusBounds(region.bounds, .68);
  }

  void focusBounds(Rect bounds, double fraction) {
    final box = viewport.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return;
    final size = box.size;
    final s = (fraction / bounds.longestSide).clamp(1.0, 5.0).toDouble();
    final center = bounds.center;
    double offset(double edge, double c) =>
        (edge * (.5 - c * s)).clamp(edge * (1 - s), 0.0).toDouble();
    final target = Matrix4.identity()
      ..setEntry(0, 0, s)
      ..setEntry(1, 1, s)
      ..setEntry(0, 3, offset(size.width, center.dx))
      ..setEntry(1, 3, offset(size.height, center.dy));
    _stopFocus();
    if (MotionPrefs.reduced(context)) {
      zoom.value = target;
    } else {
      _focusTween = Matrix4Tween(begin: Matrix4.copy(zoom.value), end: target);
      _focusAnimation.forward(from: 0);
    }
    Scrollable.ensureVisible(viewport.currentContext!, alignment: .1);
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page, scene = page.geometry;
    final theme = Theme.of(context);
    final choice = selected;
    final labels = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    final title = switch (page.kind) {
      'topic-map' => 'Topic map preview',
      'study-board' => 'Study board preview',
      'reference-gallery' => 'Reference preview',
      _ => 'Scene preview',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: UiText(title, style: theme.textTheme.titleMedium)),
            if (page.kind == 'context-scene')
              IconButton(
                key: const ValueKey('scene-numbers'),
                isSelected: numbers,
                tooltip: numbers
                    ? labels?.studyHideNumbers ?? 'Hide picture numbers'
                    : labels?.studyShowNumbers ?? 'Show picture numbers',
                icon: const Icon(Icons.format_list_numbered_rounded),
                onPressed: () => setState(() => numbers = !numbers),
              ),
            IconButton(
              tooltip: uiText(context, 'Reset scene zoom'),
              icon: const Icon(Icons.zoom_out_map),
              onPressed: reset,
            ),
          ],
        ),
        const UiText('Unreviewed artwork. No scores.'),
        const SizedBox(height: 8),
        FutureBuilder<Uint8List>(
          future: bytes,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const _Loading();
            }
            if (!snapshot.hasData) return const UiText('Picture unavailable');
            final ratio = page.width / page.height;
            final width = math
                .min(page.width, (1600 * math.min(1.0, ratio)).round())
                .clamp(1, 1600);
            return Image.memory(
              snapshot.data!,
              cacheWidth: width,
              fit: BoxFit.fill,
              semanticLabel: page.alt,
              errorBuilder: (_, error, stack) =>
                  const UiText('Picture unavailable'),
              frameBuilder: (context, image, frame, sync) {
                if (frame == null && !sync) return const _Loading();
                if (!_initialFocusScheduled && widget.focusWordId != null) {
                  _initialFocusScheduled = true;
                  for (final region in scene.regions) {
                    if (region.senseId == widget.focusWordId) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && selected == null) select(region);
                      });
                      break;
                    }
                  }
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * .48,
                        ),
                        child: AspectRatio(
                          key: viewport,
                          aspectRatio: ratio,
                          child: InteractiveViewer(
                            transformationController: zoom,
                            maxScale: 5,
                            onInteractionStart: (_) => _stopFocus(),
                            child: LayoutBuilder(
                              builder: (context, limits) => GestureDetector(
                                key: ValueKey('draft-image:${scene.id}'),
                                excludeFromSemantics: true,
                                behavior: HitTestBehavior.opaque,
                                onTapUp: (event) {
                                  final pos = event.localPosition;
                                  final region = scene.hit(
                                    Offset(
                                      pos.dx / limits.maxWidth,
                                      pos.dy / limits.maxHeight,
                                    ),
                                  );
                                  if (region != null) select(region);
                                },
                                child: CustomPaint(
                                  foregroundPainter: SceneRegionPainter(
                                    !numbers
                                        ? const []
                                        : choice != null
                                        ? [choice]
                                        : page.kind == 'study-board' ||
                                              page.groups.isNotEmpty
                                        ? const []
                                        : scene.regions,
                                    choice?.senseId,
                                    theme.colorScheme.primary,
                                  ),
                                  child: image,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (scene.regions.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      if (page.groups.isNotEmpty) ...[
                        _GroupMenu(
                          groups: page.groups,
                          group: group,
                          onSelect: selectGroup,
                        ),
                        const SizedBox(height: 8),
                      ],
                      AnimatedSwitcher(
                        duration: MotionPrefs.fade(
                          context,
                          MotionPrefs.imageReveal,
                        ),
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topCenter,
                          children: [
                            for (final child in previous)
                              IgnorePointer(
                                child: ExcludeSemantics(child: child),
                              ),
                            if (current != null) current,
                          ],
                        ),
                        child: choice == null
                            ? const UiText(
                                'Select an object on the scene or in the list.',
                                key: ValueKey('draft-reveal-empty'),
                              )
                            : _PreviewWordReveal(
                                key: ValueKey('draft-reveal:${choice.senseId}'),
                                word: widget.words[choice.senseId]!,
                                images: widget.images,
                                onOpen: widget.onOpenWord,
                              ),
                      ),
                      if (widget.images.glossary != null) ...[
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          key: const ValueKey('study-launch'),
                          onPressed: study,
                          icon: const Icon(Icons.style_outlined),
                          label: Text(
                            group == null
                                ? AppLocalizations.of(context).studyPage
                                : AppLocalizations.of(context).studyGroup,
                          ),
                        ),
                      ],
                      const Divider(height: 24),
                      for (final region in scene.regions)
                        if (group == null ||
                            group!.wordIds.contains(region.senseId))
                          ListTile(
                            key: ValueKey('draft-list:${region.senseId}'),
                            minTileHeight: 48,
                            selected: choice == region,
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              child: Text('${region.order + 1}'),
                            ),
                            title: Text(widget.words[region.senseId]!.display),
                            subtitle:
                                group != null ||
                                    region.label ==
                                        widget.words[region.senseId]!.text
                                ? null
                                : Text(region.label),
                            onTap: () => select(region),
                          ),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

/// Instant study detail for the highlighted region. Selecting or listening
/// does not mark a word seen, award XP, or grant graded eligibility.
class _PreviewWordReveal extends StatelessWidget {
  const _PreviewWordReveal({
    super.key,
    required this.word,
    required this.images,
    required this.onOpen,
  });
  final Word word;
  final GeneratedWordImages images;
  final ValueChanged<Word>? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final speaker = context.read<Speaker?>();
    final store = context.watch<ProgressStore?>();
    final glossary = images.glossary;
    final labels = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    final meaning = glossary?.meaning(word.id);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            header: true,
            child: Text(word.display, style: theme.textTheme.titleLarge),
          ),
          if (speaker != null || store != null)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (speaker != null) ...[
                  OutlinedButton.icon(
                    onPressed: () => speaker.say(word.speech),
                    icon: const Icon(Icons.volume_up_outlined),
                    label: const UiText('Speak'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => speaker.say(word.speech, slow: true),
                    icon: const Icon(Icons.slow_motion_video_outlined),
                    label: const UiText('Slow'),
                  ),
                ],
                if (store != null)
                  OutlinedButton.icon(
                    onPressed: () => store.toggleStar(word),
                    icon: Icon(
                      store.isStarred(word.id)
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                    ),
                    label: UiText(store.isStarred(word.id) ? 'Saved' : 'Save'),
                  ),
              ],
            ),
          if (glossary != null && labels != null && speaker != null)
            TranslationPanel(wordId: word.id, glossary: glossary)
          else if (meaning != null) ...[
            const SizedBox(height: 8),
            Text(labels?.glossaryDraft ?? 'Draft translations'),
            Text('বাংলা · ${meaning.bn}', locale: const Locale('bn')),
            Text('Español · ${meaning.es}', locale: const Locale('es')),
          ] else if (glossary?.unresolved(word.id) == true)
            Text(
              labels?.glossaryUnknown ?? 'This English entry needs review. Translations are unavailable.',
            ),
          if (onOpen != null) ...[
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const ValueKey('open-draft-word'),
              onPressed: () => onOpen!(word),
              label: Text(word.display),
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupMenu extends StatelessWidget {
  const _GroupMenu({
    required this.groups,
    required this.group,
    required this.onSelect,
  });
  final List<PreviewGroup> groups;
  final PreviewGroup? group;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final index = group == null ? -1 : groups.indexOf(group!);
    String title(int i) => i < 0
        ? uiText(context, 'All picture groups')
        : '${String.fromCharCode(65 + i)} · ${groups[i].label}';
    return PopupMenuButton<int>(
      key: const ValueKey('map-menu'),
      initialValue: index,
      tooltip: uiText(context, 'Choose a picture group'),
      onSelected: onSelect,
      itemBuilder: (context) => [
        for (var i = -1; i < groups.length; i++)
          PopupMenuItem(
            key: ValueKey('map-group:$i'),
            value: i,
            child: Text(title(i)),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.filter_list_rounded, color: colors.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title(index),
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: colors.onSecondaryContainer),
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.expand_more_rounded, color: colors.onSecondaryContainer),
          ],
        ),
      ),
    );
  }
}
