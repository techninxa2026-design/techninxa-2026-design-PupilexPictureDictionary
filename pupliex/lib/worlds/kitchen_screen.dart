import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/motion_prefs.dart';

import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/glass_bar.dart';
import '../widgets/px_button.dart';
import '../widgets/px_progress.dart';
import '../widgets/px_sheet.dart';
import '../screens/topic_screen.dart';
import '../screens/word_card.dart';
import 'world_hotspots.dart';
import 'kitchen_world.dart';
import 'mesh_world.dart';
import 'world_registry.dart';
import 'mesh_object.dart';
export 'world_registry.dart';

/// The new world route is independent of legacy flat art and graded quizzes.
/// All discovery and sound-based recall here are deliberately unscored.
class MeshWorldScreen extends StatefulWidget {
  final Topic topic;
  final Word? initialWord;
  final bool revealOnSelect;
  const MeshWorldScreen({
    super.key,
    required this.topic,
    this.initialWord,
    this.revealOnSelect = false,
  });
  @override
  State<MeshWorldScreen> createState() => _MeshWorldScreenState();
}

class KitchenWorldScreen extends MeshWorldScreen {
  const KitchenWorldScreen({
    super.key,
    required super.topic,
    super.initialWord,
  });
}

class _MeshWorldScreenState extends State<MeshWorldScreen>
    with SingleTickerProviderStateMixin {
  late final MeshWorld? mesh;
  bool showCollection = false;
  late bool revealOnSelect = widget.revealOnSelect;
  bool get collection => mesh == null || showCollection;
  late final Set<String> collectionIds;
  bool get hasSupplement =>
      mesh != null && collectionIds.any((id) => !mesh!.visibleIds.contains(id));
  Set<String> get visibleIds => collection ? collectionIds : mesh!.visibleIds;
  List<String> get recallIds => discovered.where(visibleIds.contains).toList();
  late final Speaker speaker;
  late final Map<String, Word> words;
  final discovered = <String>{};
  final transform = TransformationController();
  final panel = DraggableScrollableController();
  ScrollController? panelScroll;
  late final AnimationController focus = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );
  Matrix4Tween? zoom;
  Size viewport = Size.zero;
  Rect artRect = Rect.zero;
  int page = 0, section = 0, boardBatch = 0;
  static const boardSize = 6;
  bool get boardMode =>
      collection && widget.revealOnSelect && !recalling && !finished;
  Map<String, Offset> boardPoints = {};
  final _pageViews =
      <
        int,
        ({
          Matrix4 matrix,
          Word? word,
          bool reveal,
          int section,
          int batch,
          bool collection,
        })
      >{};
  void _warmPage() {
    // Native geometry replaces the removed source page images. Only prime a
    // bounded first viewport, never decode or load private dictionary scans.
    final current = page;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || page != current) return;
      for (final w
          in pageWords
              .where(hasMeshObject)
              .skip(boardBatch * boardSize)
              .take(boardSize)) {
        cachedObjectFaces(w);
      }
    });
  }

  void _rememberPage() {
    _pageViews[page] = (
      matrix: Matrix4.copy(transform.value),
      word: selected,
      reveal: reveal,
      section: section,
      batch: boardBatch,
      collection: showCollection,
    );
  }

  bool get paged => widget.topic.pages.length > 1;
  List<Word> get pageWords =>
      words.values.where((w) => !paged || w.page == page).toList();
  Map<String, int> get numbers => {
    for (var i = 0; i < widget.topic.words.length; i++)
      widget.topic.words[i].id: i + 1,
  };
  void _panelTop() {
    final scroll = panelScroll;
    if (scroll != null && scroll.hasClients) scroll.jumpTo(0);
  }

  void _snap(double size) {
    if (!panel.isAttached) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      panel.jumpTo(size);
    } else {
      unawaited(
        panel.animateTo(
          size,
          duration: MotionPrefs.feedbackSheet,
          curve: MotionPrefs.sheetCurve,
        ),
      );
    }
  }

  void _resetZoom() {
    focus.stop();
    zoom = null;
    transform.value = Matrix4.identity();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MotionPrefs.reduced(context) && focus.isAnimating) {
      focus.stop();
      final end = zoom?.end;
      if (end != null) transform.value = end;
    }
  }

  void _focus(String id) {
    final point = boardMode ? boardPoints[id] : mesh?.visiblePoint(id);
    if (point == null || viewport.isEmpty || artRect.isEmpty) return;
    final normalized = boardMode
        ? point
        : Offset(
            point.dx / MeshWorld.canvasSize.width,
            point.dy / MeshWorld.canvasSize.height,
          );
    final end = sceneFocusTransform(
      viewport,
      artRect,
      normalized.dx,
      normalized.dy,
      scale: 2.2,
    );
    focus.stop();
    if (MediaQuery.disableAnimationsOf(context)) {
      transform.value = end;
      return;
    }
    zoom = Matrix4Tween(begin: Matrix4.copy(transform.value), end: end);
    focus.forward(from: 0);
  }

  void _changePage(int value) {
    if (value == page) return;
    _rememberPage();
    _resetZoom();
    final saved = _pageViews[value];
    setState(() {
      page = value;
      selected = saved?.word;
      reveal = saved?.reveal ?? false;
      section = saved?.section ?? 0;
      boardBatch = saved?.batch ?? 0;
      showCollection = saved?.collection ?? false;
    });
    if (saved != null) transform.value = Matrix4.copy(saved.matrix);
    _warmPage();
  }

  Word? selected;
  List<Word> recall = const [];
  int round = 0, ticket = 0;
  bool reveal = false, voiceError = false, correct = false, finished = false;
  String? feedback;
  bool get recalling => recall.isNotEmpty && !finished;
  Word? get target => recalling ? recall[round] : null;
  @override
  void initState() {
    super.initState();
    speaker = context.read<Speaker>();
    mesh = meshForTopic(widget.topic.id);
    focus.addListener(() {
      final tween = zoom;
      if (tween != null) {
        transform.value = tween.transform(
          PxTokens.curveEnter.transform(focus.value),
        );
      }
    });
    words = {for (final w in widget.topic.words) w.id: w};
    collectionIds = words.values.where(hasMeshObject).map((w) => w.id).toSet();
    _warmPage();
    final initial = widget.initialWord;
    if (initial != null && words.containsKey(initial.id)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _choose(initial.id, userInitiated: false);
          setState(() => reveal = true);
        }
      });
    }
  }

  @override
  void dispose() {
    ticket++;
    focus.dispose();
    panel.dispose();
    transform.dispose();
    unawaited(speaker.stop());
    super.dispose();
  }

  Future<void> _say(Word w, {bool slow = false}) async {
    final current = ++ticket;
    if (voiceError) setState(() => voiceError = false);
    await speaker.say(w.speech, slow: slow);
    if (!mounted || current != ticket) return;
    if (!speaker.available) setState(() => voiceError = true);
  }

  void _choose(String id, {bool userInitiated = true}) {
    final w = words[id];
    if (w == null || finished) return;
    if (recalling) {
      if (correct) return;
      _panelTop();
      final hit = target?.id == id;
      setState(() {
        selected = w;
        correct = hit;
        feedback = hit ? 'You found it!' : 'Try another object.';
      });
      if (hit) {
        speaker.good();
      } else {
        speaker.bad();
      }
      return;
    }
    // A tap is an explicit pronunciation request. No competing click cue.
    final switchToBoard =
        hasSupplement &&
        !collection &&
        collectionIds.contains(id) &&
        !visibleIds.contains(id);
    final pageChanged = page != w.page;
    if (pageChanged) _rememberPage();
    if (switchToBoard) {
      showCollection = true;
    }
    final index = words.values
        .where(
          (entry) =>
              (!paged || entry.page == w.page) &&
              collectionIds.contains(entry.id),
        )
        .toList()
        .indexWhere((entry) => entry.id == id);
    final nextBatch = boardMode && index >= 0
        ? index ~/ boardSize
        : pageChanged
        ? 0
        : boardBatch;
    final needsLayout = pageChanged || switchToBoard || nextBatch != boardBatch;
    if (needsLayout) _resetZoom();
    setState(() {
      selected = w;
      reveal = revealOnSelect;
      feedback = null;
      section = 0;
      page = w.page;
      boardBatch = nextBatch;
      if (visibleIds.contains(id)) discovered.add(id);
    });
    _panelTop();
    _snap(.42);
    if (needsLayout) {
      _warmPage();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && selected?.id == id && (!collection || boardMode)) {
          _focus(id);
        }
      });
    } else if (!collection || boardMode) {
      _focus(id);
    }
    final store = context.read<ProgressStore>();
    store.markSeen(w);
    if (userInitiated && store.haptics) {
      unawaited(HapticFeedback.lightImpact().catchError((Object _) {}));
    }
    unawaited(_say(w));
  }

  void _beginRecall() {
    if (recallIds.length < 2) return;
    _panelTop();
    _resetZoom();
    _snap(.42);
    final pool = recallIds.map((id) => words[id]!).take(5).toList()..shuffle();
    setState(() {
      section = 0;
      recall = pool;
      round = 0;
      selected = null;
      reveal = false;
      correct = false;
      finished = false;
      feedback = null;
    });
    unawaited(_say(pool.first));
  }

  void _next() {
    if (!correct) return;
    _panelTop();
    if (round + 1 == recall.length) {
      setState(() {
        finished = true;
        selected = null;
        feedback = null;
      });
      speaker.celebrate();
      return;
    }
    setState(() {
      round++;
      selected = null;
      reveal = false;
      correct = false;
      feedback = null;
    });
    unawaited(_say(recall[round]));
  }

  void _explore() {
    ticket++;
    _panelTop();
    _resetZoom();
    _snap(.42);
    unawaited(speaker.stop());
    setState(() {
      recall = const [];
      round = 0;
      selected = null;
      reveal = false;
      correct = false;
      finished = false;
      feedback = null;
      voiceError = false;
    });
  }

  Future<void> _objectList() async {
    // Accessible alternative is opt-in and only available in discovery.
    final id = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('All vocabulary · ${widget.topic.title}'),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final w in words.values)
                    ListTile(
                      title: Text(w.display),
                      subtitle: collectionIds.contains(w.id)
                          ? null
                          : const Text('Audio and text · model not ready'),
                      leading: const Icon(Icons.volume_up_outlined),
                      onTap: () => Navigator.pop(sheet, w.id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (mounted && id != null) _choose(id);
  }

  /// A paginated board of genuine authored models, not a synthetic shared
  /// dictionary scene. All coordinates are calculated from displayed cells.
  Widget _board() {
    final items = pageWords.where((w) => collectionIds.contains(w.id)).toList();
    if (items.isEmpty) {
      return const Center(
        child: Text('No native models on this page. Browse the Words tab.'),
      );
    }
    final batches = (items.length + boardSize - 1) ~/ boardSize;
    final batch = boardBatch.clamp(0, batches - 1).toInt();
    final entries = items.skip(batch * boardSize).take(boardSize).toList();
    final p = context.watch<ProgressStore>();
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              viewport = Size(c.maxWidth, c.maxHeight);
              artRect = Offset.zero & viewport;
              final columns = entries.length == 1
                  ? 1
                  : entries.length <= 4
                  ? 2
                  : 3;
              final rows = (entries.length + columns - 1) ~/ columns;
              final width = c.maxWidth / columns, height = c.maxHeight / rows;
              boardPoints = {
                for (var i = 0; i < entries.length; i++)
                  entries[i].id: Offset(
                    (i % columns + .5) / columns,
                    (i ~/ columns + .78) / rows,
                  ),
              };
              return Stack(
                children: [
                  Positioned.fill(
                    child: InteractiveViewer(
                      key: const ValueKey('native-collection-viewer'),
                      transformationController: transform,
                      minScale: 1,
                      maxScale: 4,
                      onInteractionStart: (_) => focus.stop(),
                      child: Stack(
                        children: [
                          for (var i = 0; i < entries.length; i++)
                            Positioned(
                              left: i % columns * width,
                              top: i ~/ columns * height,
                              width: width,
                              height: height,
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Semantics(
                                  button: true,
                                  selected: selected?.id == entries[i].id,
                                  label: entries[i].display,
                                  child: Material(
                                    color: const Color(0xffedf4f8),
                                    borderRadius: BorderRadius.circular(
                                      PxTokens.md,
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      key: ValueKey('model:${entries[i].id}'),
                                      onTap: () => _choose(entries[i].id),
                                      child: Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 18,
                                        ),
                                        child: MeshObjectPreview(
                                          word: entries[i],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: WorldHotspots(
                      artRect: artRect,
                      points: boardPoints,
                      numbers: numbers,
                      mastered: boardPoints.keys
                          .where((id) => p.boxOf(id) >= 4)
                          .toSet(),
                      selected: selected?.id,
                      transform: transform,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (batches > 1)
          ColoredBox(
            color: const Color(0xffeaf1f3),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous model group',
                  onPressed: batch == 0 ? null : () => _changeBatch(batch - 1),
                  icon: const Icon(
                    Icons.chevron_left_rounded,
                    color: PxTokens.inkLight,
                  ),
                ),
                Expanded(
                  child: Text(
                    'Models ${batch + 1} / $batches',
                    textAlign: TextAlign.center,
                    style: PxText.label.copyWith(color: PxTokens.inkLight),
                  ),
                ),
                IconButton(
                  tooltip: 'Next model group',
                  onPressed: batch + 1 == batches
                      ? null
                      : () => _changeBatch(batch + 1),
                  icon: const Icon(
                    Icons.chevron_right_rounded,
                    color: PxTokens.inkLight,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _changeBatch(int value) {
    _resetZoom();
    setState(() {
      boardBatch = value;
      selected = null;
      reveal = false;
    });
    _warmPage();
  }

  Widget _collection() {
    if (boardMode) return _board();
    final items = (recalling ? words.values : pageWords)
        .where((w) => visibleIds.contains(w.id))
        .toList();
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 150,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final w = items[index],
            active = selected?.id == items[index].id,
            scheme = Theme.of(context).colorScheme;
        return Semantics(
          button: true,
          label: recalling ? 'Object ${index + 1}' : w.display,
          child: Material(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('model:${w.id}'),
              onTap: () => _choose(w.id),
              enableFeedback: false,
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: active ? scheme.primary : scheme.outlineVariant,
                    width: active ? 3 : 1,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: MeshObjectPreview(word: w),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _scene() => ColoredBox(
    color: const Color(0xffeaf1f3),
    child: LayoutBuilder(
      builder: (context, box) {
        viewport = Size(box.maxWidth, box.maxHeight);
        final fit = applyBoxFit(BoxFit.contain, MeshWorld.canvasSize, viewport);
        artRect = Alignment.center.inscribe(
          fit.destination,
          Offset.zero & viewport,
        );
        final markers = <String, Offset>{
          for (final w in pageWords)
            if (visibleIds.contains(w.id) && mesh!.visiblePoint(w.id) != null)
              w.id: Offset(
                mesh!.visiblePoint(w.id)!.dx / MeshWorld.canvasSize.width,
                mesh!.visiblePoint(w.id)!.dy / MeshWorld.canvasSize.height,
              ),
        };
        final p = context.watch<ProgressStore>();
        return Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: transform,
                minScale: 1,
                maxScale: 4,
                onInteractionStart: (_) => focus.stop(),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: MeshWorld.canvasSize.aspectRatio,
                    child: LayoutBuilder(
                      builder: (context, c) {
                        return Semantics(
                          label: 'Interactive 3D ${widget.topic.title}',
                          child: GestureDetector(
                            key: ValueKey(
                              widget.topic.id == kitchenTopicId
                                  ? 'kitchen-mesh'
                                  : '${widget.topic.id}-mesh',
                            ),
                            behavior: HitTestBehavior.opaque,
                            onTapUp: (details) {
                              final point = Offset(
                                details.localPosition.dx /
                                    c.maxWidth *
                                    MeshWorld.canvasSize.width,
                                details.localPosition.dy /
                                    c.maxHeight *
                                    MeshWorld.canvasSize.height,
                              );
                              final id = mesh!.pick(point);
                              if (id != null &&
                                  words.containsKey(id) &&
                                  (recalling ||
                                      !paged ||
                                      words[id]!.page == page)) {
                                _choose(id);
                                return;
                              }
                              // A tap just outside a small object may hit the displayed marker.
                              if (!recalling) {
                                String? nearest;
                                double distance = 24;
                                final screen = MatrixUtils.transformPoint(
                                  transform.value,
                                  artRect.topLeft + details.localPosition,
                                );
                                for (final e in markers.entries) {
                                  final at = MatrixUtils.transformPoint(
                                    transform.value,
                                    Offset(
                                      artRect.left + e.value.dx * artRect.width,
                                      artRect.top + e.value.dy * artRect.height,
                                    ),
                                  );
                                  final d = (at - screen).distance;
                                  if (d < distance) {
                                    distance = d;
                                    nearest = e.key;
                                  }
                                }
                                if (nearest != null) _choose(nearest);
                              }
                            },
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: WorldMeshPainter(
                                  mesh!,
                                  selected: selected?.id,
                                  pulse: 1,
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (!recalling && !finished)
              Positioned.fill(
                child: WorldHotspots(
                  artRect: artRect,
                  points: markers,
                  numbers: numbers,
                  mastered: markers.keys
                      .where((id) => p.boxOf(id) >= 4)
                      .toSet(),
                  selected: selected?.id,
                  transform: transform,
                ),
              ),
          ],
        );
      },
    ),
  );
  Widget _toolbar() {
    final b = Theme.of(context).brightness;
    return GlassBar(
      blur: true,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          Expanded(
            child: Text(
              widget.topic.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: PxText.titleM.copyWith(color: PxTokens.ink(b)),
            ),
          ),
          if (paged && !recalling && !finished)
            PopupMenuButton<int>(
              tooltip: 'Vocabulary page',
              onSelected: _changePage,
              itemBuilder: (_) => [
                for (var i = 0; i < widget.topic.pages.length; i++)
                  PopupMenuItem(
                    value: i,
                    child: Text('Vocabulary page ${i + 1}'),
                  ),
              ],
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                child: Center(
                  child: Text(
                    '${page + 1}/${widget.topic.pages.length}',
                    style: PxText.label.copyWith(color: PxTokens.ink(b)),
                  ),
                ),
              ),
            ),
          if (hasSupplement && !recalling && !finished)
            IconButton(
              key: const ValueKey('world-view-toggle'),
              tooltip: collection
                  ? 'Show interactive scene'
                  : 'Show all 3D models',
              onPressed: () {
                _resetZoom();
                setState(() {
                  showCollection = !showCollection;
                  selected = null;
                  reveal = false;
                  section = 0;
                  boardBatch = 0;
                });
                _warmPage();
              },
              icon: Icon(
                collection ? Icons.view_in_ar_rounded : Icons.grid_view_rounded,
              ),
            ),
          if (!recalling && !finished)
            IconButton(
              tooltip: 'All vocabulary',
              onPressed: () => unawaited(_objectList()),
              icon: const Icon(Icons.list_rounded),
            ),
        ],
      ),
    );
  }

  Widget _wordRail() {
    final entries = pageWords;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final w = entries[i];
          final active = selected?.id == w.id;
          return Semantics(
            label: w.display,
            selected: active,
            button: true,
            child: InkWell(
              key: ValueKey('hotspot:${w.id}'),
              borderRadius: BorderRadius.circular(24),
              enableFeedback: false,
              onTap: () => _choose(w.id),
              child: Container(
                width: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active
                      ? PxTokens.indigo
                      : PxTokens.tonal(Theme.of(context).brightness),
                ),
                child: Text(
                  '${numbers[w.id]}',
                  style: PxText.label.copyWith(
                    color: active
                        ? Colors.white
                        : PxTokens.ink(Theme.of(context).brightness),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _practice() => TopicPracticePanel(topic: widget.topic);
  Widget _panel(ScrollController scroll) {
    panelScroll = scroll;
    final b = Theme.of(context).brightness,
        ink = PxTokens.ink(b),
        cue = target ?? selected;
    final total = words.keys.where(visibleIds.contains).length;
    final progress = recalling
        ? (round + (correct ? 1 : 0)) / recall.length
        : total == 0
        ? 0.0
        : recallIds.length / total;
    return Material(
      color: PxTokens.surface(b),
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: ListView(
        controller: scroll,
        key: const ValueKey('world-panel'),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: PxTokens.secondary(b),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  finished
                      ? 'Sound recall complete'
                      : recalling
                      ? 'Listen to the clue'
                      : 'Discover by touch',
                  style: PxText.titleM.copyWith(color: ink),
                ),
              ),
              Text(
                recalling
                    ? '${round + 1}/${recall.length}'
                    : '${recallIds.length}/$total',
                style: PxText.label.copyWith(color: ink),
              ),
              IconButton(
                tooltip: 'Expand vocabulary panel',
                onPressed: () => _snap(.9),
                icon: const Icon(Icons.keyboard_arrow_up_rounded),
              ),
              IconButton(
                tooltip: 'Collapse vocabulary panel',
                onPressed: () => _snap(.18),
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
              ),
            ],
          ),
          PxProgressBar(value: progress, color: PxTokens.mint),
          const SizedBox(height: 8),
          if (finished) ...[
            Text(
              'You recognized ${recall.length} objects. This exploration does not award XP.',
              style: PxText.bodyM.copyWith(color: ink),
            ),
            const SizedBox(height: 8),
            PxButton(
              label: 'Explore again',
              icon: Icons.explore_outlined,
              onTap: _explore,
            ),
          ] else if (recalling) ...[
            if (feedback != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  feedback!,
                  style: PxText.titleM.copyWith(color: ink),
                ),
              ),
            if (correct)
              PxButton(
                label: 'Continue',
                icon: Icons.arrow_forward_rounded,
                onTap: _next,
              ),
            if (cue != null && !correct)
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => unawaited(_say(cue)),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text('Listen'),
                  ),
                  OutlinedButton(
                    onPressed: () => unawaited(_say(cue, slow: true)),
                    child: const Text('Slow'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => reveal = !reveal),
                    child: Text(reveal ? 'Hide word' : 'Show word'),
                  ),
                ],
              ),
            if (reveal && cue != null) Text(cue.display, style: PxText.titleM),
            TextButton(
              onPressed: _explore,
              child: const Text('Back to exploration'),
            ),
          ] else ...[
            if (cue != null) ...[
              if (!visibleIds.contains(cue.id))
                const Text('Audio and text only for this word.'),
              if (!reveal)
                Text(
                  'What is this object?',
                  style: PxText.titleM.copyWith(color: ink),
                ),
              Wrap(
                spacing: 8,
                children: [
                  if (!reveal)
                    OutlinedButton.icon(
                      onPressed: () => unawaited(_say(cue)),
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Listen'),
                    ),
                  if (!reveal)
                    OutlinedButton(
                      onPressed: () => unawaited(_say(cue, slow: true)),
                      child: const Text('Slow'),
                    ),
                  TextButton(
                    onPressed: () {
                      setState(() => reveal = !reveal);
                      if (reveal) _snap(.42);
                    },
                    child: Text(reveal ? 'Hide word' : 'Show word'),
                  ),
                  if (hasMeshObject(cue))
                    IconButton(
                      tooltip: 'Inspect 3D object',
                      onPressed: () =>
                          unawaited(inspectMeshObject(context, cue)),
                      icon: const Icon(Icons.threed_rotation_rounded),
                    ),
                ],
              ),
            ] else
              Text(
                collection
                    ? 'Tap a model to hear its name.'
                    : 'Tap a numbered object. Pinch to look closer.',
                style: PxText.bodyM.copyWith(color: ink),
              ),
            if (reveal && cue != null)
              WordCard(
                word: cue,
                onSpeak: () => unawaited(_say(cue)),
                onSlow: () => unawaited(_say(cue, slow: true)),
              ),
            const SizedBox(height: 4),
            PxButton(
              label: 'Find by sound',
              icon: Icons.hearing_rounded,
              onTap: recallIds.length >= 2 ? _beginRecall : null,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Reveal words on selection'),
              value: revealOnSelect,
              onChanged: (value) => setState(() => revealOnSelect = value),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    selected: section == 1,
                    child: TextButton(
                      onPressed: () {
                        setState(() => section = section == 1 ? 0 : 1);
                        if (section == 1) _snap(.9);
                      },
                      child: Text(section == 1 ? 'Hide words' : 'Words'),
                    ),
                  ),
                ),
                Expanded(
                  child: Semantics(
                    selected: section == 2,
                    child: TextButton(
                      onPressed: () {
                        setState(() => section = section == 2 ? 0 : 2);
                        if (section == 2) _snap(.9);
                      },
                      child: Text(section == 2 ? 'Hide practice' : 'Practice'),
                    ),
                  ),
                ),
              ],
            ),
            if (section == 1)
              for (final w in pageWords)
                VocabularyRow(
                  word: w,
                  topic: widget.topic,
                  onOpen: () {
                    _choose(w.id);
                    setState(() => reveal = true);
                  },
                ),
            if (section == 2) _practice(),
          ],
          if (voiceError)
            const Text('Voice unavailable. Show the word or retry listening.'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffeaf1f3),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            return Stack(
              children: [
                Positioned(
                  top: 60,
                  left: 0,
                  right: 0,
                  height: (c.maxHeight * .58 - 60)
                      .clamp(1.0, c.maxHeight)
                      .toDouble(),
                  child: collection ? _collection() : _scene(),
                ),
                Positioned(top: 0, left: 8, right: 8, child: _toolbar()),
                if (!collection || boardMode)
                  Positioned(
                    top: 66,
                    right: 8,
                    child: IconButton.filledTonal(
                      tooltip: 'Reset zoom',
                      onPressed: _resetZoom,
                      icon: const Icon(Icons.center_focus_strong_rounded),
                    ),
                  ),
                if (!recalling && !finished)
                  Positioned.fill(
                    key: const ValueKey('collapsed-word-rail'),
                    child: AnimatedBuilder(
                      animation: panel,
                      builder: (context, _) {
                        final extent = panel.isAttached ? panel.size : .42;
                        if (extent > .24) return const SizedBox.shrink();
                        return Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: EdgeInsets.only(
                              top: (c.maxHeight * (1 - extent) - 52)
                                  .clamp(0.0, c.maxHeight)
                                  .toDouble(),
                              left: 12,
                              right: 12,
                            ),
                            child: GlassBar(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: _wordRail(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                Positioned.fill(
                  key: const ValueKey('explorer-panel-host'),
                  child: PxSheet(
                    controller: panel,
                    initialSize: .42,
                    expand: true,
                    wrapSurface: false,
                    builder: (context, scroll) => _panel(scroll),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A quiet thumbnail reuses the exact same 3D geometry, never the old drawing.
class MeshWorldPreview extends StatelessWidget {
  final MeshWorld mesh;
  const MeshWorldPreview({super.key, required this.mesh});
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xffeaf1f3),
    child: Center(
      child: AspectRatio(
        aspectRatio: MeshWorld.canvasSize.width / MeshWorld.canvasSize.height,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: WorldMeshPainter(mesh),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

class KitchenWorldPreview extends StatelessWidget {
  const KitchenWorldPreview({super.key});
  @override
  Widget build(BuildContext context) => MeshWorldPreview(mesh: kitchenWorld);
}
