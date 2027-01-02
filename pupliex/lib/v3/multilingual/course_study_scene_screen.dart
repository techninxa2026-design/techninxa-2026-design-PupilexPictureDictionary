import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../theme/motion_prefs.dart';
import '../../theme/haptic_prefs.dart';
import '../data/models.dart';
import '../pilot/pilot_catalog.dart';
import '../guided/guided_screen.dart';
import 'course_engine.dart';
import 'course_scene.dart';
import 'course_scene_image.dart';
import 'language_rules.dart';

String _pageTitle(BuildContext context, int index, int total) =>
    switch (Localizations.localeOf(context).languageCode) {
      'bn' => 'পৃষ্ঠা ${index + 1} / $total',
      'es' => 'Página ${index + 1} de $total',
      _ => 'Page ${index + 1} of $total',
    };

/// Select an actual reviewed picture dictionary page. Reference pages retain
/// their place in the dictionary instead of pretending to have graded words.
class CourseStudySceneList extends StatefulWidget {
  final MultilingualEngine engine;
  final String courseId;
  final String? initialLessonId, initialCategoryId;
  final Future<void> Function(BuildContext, CourseWord) onOpenWord;
  const CourseStudySceneList({
    super.key,
    required this.engine,
    required this.courseId,
    required this.onOpenWord,
    this.initialLessonId,
    this.initialCategoryId,
  });
  @override
  State<CourseStudySceneList> createState() => _CourseStudySceneListState();
}

class _CourseStudySceneListState extends State<CourseStudySceneList> {
  late final _scenes = widget.engine.studyScenes(widget.courseId);
  late final _course = widget.engine.courses[widget.courseId]!;
  late final _words = {
    for (final asset in _scenes)
      asset.scene.id: widget.engine.studySceneWords(widget.courseId, asset),
  };
  late final _index = {
    for (final asset in _scenes)
      asset.scene.id: (
        source: {
          for (final w in _words[asset.scene.id]!)
            for (final value in [
              w.source.headword,
              ...w.source.variants,
              if (w.source.plural != null) w.source.plural!,
              if (w.source.transliteration != null) w.source.transliteration!,
            ])
              searchKey(value, _course.sourceLocale),
        },
        target: {
          for (final w in _words[asset.scene.id]!)
            for (final value in [
              w.target.headword,
              ...w.target.variants,
              if (w.target.plural != null) w.target.plural!,
              if (w.target.transliteration != null) w.target.transliteration!,
            ])
              searchKey(value, _course.targetLocale),
        },
      ),
  };
  String _query = '';
  late String _lesson = widget.initialLessonId ?? '';
  String _all(BuildContext context) =>
      switch (Localizations.localeOf(context).languageCode) {
        'bn' => 'সব পাঠ',
        'es' => 'Todas las lecciones',
        _ => 'All lessons',
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final lessons = widget.engine.lessonsForScope(
      widget.courseId,
      categoryId: widget.initialCategoryId,
    );
    final scope = widget.engine.scopeIds(
      widget.courseId,
      lessonId: _lesson.isEmpty ? null : _lesson,
      categoryId: widget.initialCategoryId,
    );
    final sourceQuery = searchKey(_query, _course.sourceLocale),
        targetQuery = searchKey(_query, _course.targetLocale);
    final matches = <int>[];
    for (var i = 0; i < _scenes.length; i++) {
      final id = _scenes[i].scene.id, words = _words[id]!;
      if (scope != null && !words.any((w) => scope.contains(w.senseId))) {
        continue;
      }
      final terms = scope == null
          ? _index[id]!
          : (
              source: {
                for (final w in words.where((w) => scope.contains(w.senseId)))
                  for (final value in [
                    w.source.headword,
                    ...w.source.variants,
                    if (w.source.plural != null) w.source.plural!,
                    if (w.source.transliteration != null)
                      w.source.transliteration!,
                  ])
                    searchKey(value, _course.sourceLocale),
              },
              target: {
                for (final w in words.where((w) => scope.contains(w.senseId)))
                  for (final value in [
                    w.target.headword,
                    ...w.target.variants,
                    if (w.target.plural != null) w.target.plural!,
                    if (w.target.transliteration != null)
                      w.target.transliteration!,
                  ])
                    searchKey(value, _course.targetLocale),
              },
            );
      if ((sourceQuery.isNotEmpty || targetQuery.isNotEmpty) &&
          !terms.source.any(
            (word) => sourceQuery.isNotEmpty && word.contains(sourceQuery),
          ) &&
          !terms.target.any(
            (word) => targetQuery.isNotEmpty && word.contains(targetQuery),
          )) {
        continue;
      }
      matches.add(i);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.starterScenes)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: [
                  TextField(
                    key: const ValueKey('reviewed-dictionary-search'),
                    decoration: InputDecoration(
                      labelText: l.searchWords,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  DropdownButton<String>(
                    isExpanded: true,
                    key: const ValueKey('reviewed-dictionary-lesson'),
                    value: _lesson,
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(
                          widget.initialCategoryId == null
                              ? _all(context)
                              : uiText(
                                  context,
                                  widget.engine.categoryTitle(
                                    widget.courseId,
                                    widget.initialCategoryId!,
                                  ),
                                ),
                        ),
                      ),
                      for (final lesson in lessons)
                        DropdownMenuItem(
                          value: lesson.id,
                          child: Text(
                            lesson.objectives.first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _lesson = v);
                    },
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('${matches.length} / ${_scenes.length}'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: matches.isEmpty
                  ? const Center(child: UiText('No words available.'))
                  : ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, row) {
                        final i = matches[row],
                            asset = _scenes[i],
                            words = _words[asset.scene.id]!;
                        return ListTile(
                          key: ValueKey(
                            'reviewed-dictionary-page:${asset.scene.id}',
                          ),
                          leading: SizedBox(
                            width: 84,
                            height: 56,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: VerifiedCoursePicture(
                                key: ValueKey((asset.scene.id, asset.sha256)),
                                picture: CoursePicture(
                                  asset.path,
                                  asset.sha256,
                                  asset.bytes,
                                ),
                                onReady: (_) {},
                                height: 56,
                                cacheWidth: 224,
                              ),
                            ),
                          ),
                          title: Text(_pageTitle(context, i, _scenes.length)),
                          subtitle: asset.scene.referenceOnly
                              ? const UiText('Supplementary reference gallery')
                              : Text('${l.ui142}: ${words.length}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => CourseStudySceneScreen(
                                engine: widget.engine,
                                courseId: widget.courseId,
                                initialPage: i,
                                onOpenWord: widget.onOpenWord,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseStudySceneScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final String courseId;
  final int initialPage;
  final Future<void> Function(BuildContext, CourseWord) onOpenWord;
  const CourseStudySceneScreen({
    super.key,
    required this.engine,
    required this.courseId,
    required this.initialPage,
    required this.onOpenWord,
  });
  @override
  State<CourseStudySceneScreen> createState() => _CourseStudySceneState();
}

typedef _StudyViewState = ({
  String? selected,
  Matrix4 transform,
  Size? viewport,
});

class _CourseStudySceneState extends State<CourseStudySceneScreen>
    with SingleTickerProviderStateMixin {
  late final List<CourseSceneAsset> _scenes = widget.engine.studyScenes(
    widget.courseId,
  );
  late int _index = widget.initialPage;
  CourseSceneAsset get _asset => _scenes[_index];
  late Future<Uint8List> _bytes = readVerifiedCourseSceneBytes(_asset);
  final _zoom = TransformationController();
  final _scroll = ScrollController();
  final _viewport = GlobalKey();
  late final AnimationController _focus;
  Matrix4Tween? _tween;
  CourseWord? _selected;
  bool _frameReady = false, _opening = false;
  int _generation = 0;
  final _viewStates = <String, _StudyViewState>{};
  _StudyViewState? _pendingView;

  @override
  void initState() {
    super.initState();
    _focus =
        AnimationController(vsync: this, duration: MotionPrefs.hotspotSelect)
          ..addListener(() {
            final tween = _tween;
            if (tween != null) {
              _zoom.value = tween.transform(
                Curves.easeOutCubic.transform(_focus.value),
              );
            }
          });
  }

  @override
  void dispose() {
    _focus.dispose();
    _zoom.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Size? _viewportSize() {
    final box = _viewport.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize && !box.size.isEmpty
        ? box.size
        : null;
  }

  void _resetZoom() {
    _focus.stop();
    _tween = null;
    _pendingView = null;
    _zoom.value = Matrix4.identity();
  }

  void _rememberView() {
    _focus.stop();
    _tween = null;
    final previous = _viewStates[_asset.scene.id];
    final pending = _pendingView;
    _viewStates[_asset.scene.id] = (
      selected: _selected?.senseId,
      transform: Matrix4.copy(
        _frameReady
            ? _zoom.value
            : pending?.transform ?? previous?.transform ?? Matrix4.identity(),
      ),
      viewport: _frameReady
          ? _viewportSize()
          : pending?.viewport ?? previous?.viewport,
    );
  }

  void _restoreView() {
    final pending = _pendingView;
    _pendingView = null;
    if (pending == null) return;
    final matrix = Matrix4.copy(pending.transform);
    final original = pending.viewport, current = _viewportSize();
    if (original != null && current != null && original != current) {
      // Page dimensions may change with rotation or a different window size.
      // Keep the translation in proportional page coordinates.
      matrix.setEntry(
        0,
        3,
        matrix.entry(0, 3) * current.width / original.width,
      );
      matrix.setEntry(
        1,
        3,
        matrix.entry(1, 3) * current.height / original.height,
      );
    }
    _zoom.value = matrix;
  }

  void _page(int next) {
    if (next < 0 || next >= _scenes.length || next == _index) return;
    _rememberView();
    _resetZoom();
    setState(() {
      _generation++;
      _index = next;
      final saved = _viewStates[_asset.scene.id];
      _selected = widget.engine
          .studySceneWords(widget.courseId, _asset)
          .where((word) => word.senseId == saved?.selected)
          .firstOrNull;
      _pendingView = saved;
      _frameReady = false;
      _bytes = readVerifiedCourseSceneBytes(_asset);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _focusRegion(SceneRegion region) {
    if (!_frameReady) return;
    final box = _viewport.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return;
    final size = box.size, center = region.bounds.center;
    final scale = (.65 / region.bounds.longestSide).clamp(1.0, 4.0).toDouble();
    double offset(double edge, double c) =>
        (edge * (.5 - c * scale)).clamp(edge * (1 - scale), 0.0).toDouble();
    final target = Matrix4.identity()
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale)
      ..setEntry(0, 3, offset(size.width, center.dx))
      ..setEntry(1, 3, offset(size.height, center.dy));
    _focus.stop();
    _tween = null;
    if (MotionPrefs.reduced(context)) {
      _zoom.value = target;
    } else {
      _tween = Matrix4Tween(begin: Matrix4.copy(_zoom.value), end: target);
      _focus.forward(from: 0);
    }
  }

  void _select(CourseWord word, SceneRegion region) {
    _pendingView = null;
    HapticPrefs.play(context, PxHaptic.selection);
    setState(() => _selected = word);
    if (_scroll.hasClients && _scroll.offset > 1) {
      final generation = _generation;
      if (MotionPrefs.reduced(context)) {
        _scroll.jumpTo(0);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && generation == _generation) _focusRegion(region);
        });
      } else {
        _scroll
            .animateTo(
              0,
              duration: MotionPrefs.hotspotSelect,
              curve: Curves.easeOutCubic,
            )
            .then((_) {
              if (mounted && generation == _generation) _focusRegion(region);
            });
      }
    } else {
      _focusRegion(region);
    }
  }

  Future<void> _open() async {
    final word = _selected;
    if (word == null || _opening) return;
    setState(() => _opening = true);
    try {
      await widget.onOpenWord(context, word);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Widget _term(Lexeme word, {TextStyle? style}) => Text(
    word.headword,
    locale: Locale(word.locale.split('-').first),
    textDirection: localeIsRtl(word.locale)
        ? TextDirection.rtl
        : TextDirection.ltr,
    style:
        style?.copyWith(
          fontFamilyFallback: const [
            'Noto Sans Bengali',
            'Noto Sans Arabic',
            'sans-serif',
          ],
        ) ??
        const TextStyle(
          fontFamilyFallback: [
            'Noto Sans Bengali',
            'Noto Sans Arabic',
            'sans-serif',
          ],
        ),
  );

  Widget _marker(CourseWord word, SceneRegion region, int number) {
    final active = _selected?.senseId == word.senseId;
    final colors = Theme.of(context).colorScheme;
    final avatar = CircleAvatar(
      radius: 12,
      backgroundColor: active ? colors.primary : colors.surface,
      foregroundColor: active ? colors.onPrimary : colors.onSurface,
      child: Text('$number', style: const TextStyle(fontSize: 12)),
    );
    // One short attention cue on page entry or selection, never a perpetual
    // animation. Reduced-motion settings keep the exact same hit target.
    final pulse = MotionPrefs.reduced(context)
        ? avatar
        : KeyedSubtree(
            key: ValueKey((_generation, word.senseId, active)),
            child: TweenAnimationBuilder<double>(
              key: ValueKey('study-marker-pulse:${word.senseId}'),
              tween: Tween(
                begin: active || _selected == null ? 0.0 : 1.0,
                end: 1.0,
              ),
              duration: MotionPrefs.hotspotSelect,
              builder: (_, value, child) => Transform.scale(
                scale: 1 + (active ? .12 : .06) * math.sin(value * math.pi),
                child: child,
              ),
              child: avatar,
            ),
          );
    return Semantics(
      key: ValueKey('study-marker:${word.senseId}'),
      label: word.target.headword,
      button: true,
      child: GestureDetector(onTap: () => _select(word, region), child: pulse),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), asset = _asset;
    final words = widget.engine.studySceneWords(widget.courseId, asset);
    final byId = {for (final word in words) word.senseId: word};
    final regions = asset.scene.regions
        .where((r) => byId.containsKey(r.senseId))
        .toList();
    final selected = _selected, generation = _generation;
    return Scaffold(
      appBar: AppBar(title: Text(l.starterScenes)),
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  key: const ValueKey('study-previous-page'),
                  icon: const Icon(Icons.chevron_left),
                  tooltip: l.ui339,
                  onPressed: _index > 0 ? () => _page(_index - 1) : null,
                ),
                Expanded(
                  child: Text(
                    _pageTitle(context, _index, _scenes.length),
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  key: const ValueKey('study-next-page'),
                  icon: const Icon(Icons.chevron_right),
                  tooltip: l.ui340,
                  onPressed: _index + 1 < _scenes.length
                      ? () => _page(_index + 1)
                      : null,
                ),
              ],
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(12),
                children: [
                  if (asset.scene.referenceOnly)
                    const UiText(
                      'Supplementary reference gallery',
                      key: ValueKey('study-reference-only'),
                    )
                  else
                    const UiText(
                      'Select an object on the scene or in the list.',
                    ),
                  FutureBuilder(
                    future: _bytes,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const UiText(
                          'Reviewed scene unavailable. Vocabulary and audio remain available.',
                          key: ValueKey('study-scene-unavailable'),
                        );
                      }
                      if (snapshot.connectionState != ConnectionState.done ||
                          !snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final w = math.min(
                            constraints.maxWidth,
                            MediaQuery.sizeOf(context).height *
                                .44 *
                                asset.width /
                                asset.height,
                          );
                          final h = w * asset.height / asset.width;
                          return Center(
                            child: SizedBox(
                              key: _viewport,
                              width: w,
                              height: h,
                              child: InteractiveViewer(
                                transformationController: _zoom,
                                minScale: 1,
                                maxScale: 4,
                                onInteractionStart: (_) {
                                  _focus.stop();
                                  _tween = null;
                                  _pendingView = null;
                                },
                                child: GestureDetector(
                                  key: _frameReady
                                      ? const ValueKey('study-scene-image')
                                      : null,
                                  behavior: HitTestBehavior.opaque,
                                  excludeFromSemantics: true,
                                  onTapUp:
                                      _frameReady && !asset.scene.referenceOnly
                                      ? (event) {
                                          final region = asset.scene.hit(
                                            Offset(
                                              event.localPosition.dx / w,
                                              event.localPosition.dy / h,
                                            ),
                                          );
                                          final word = byId[region?.senseId];
                                          if (word != null && region != null) {
                                            _select(word, region);
                                          }
                                        }
                                      : null,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(
                                        snapshot.data!,
                                        fit: BoxFit.fill,
                                        excludeFromSemantics: true,
                                        frameBuilder:
                                            (context, child, frame, sync) {
                                              if ((sync || frame != null) &&
                                                  !_frameReady) {
                                                WidgetsBinding.instance
                                                    .addPostFrameCallback((_) {
                                                      if (mounted &&
                                                          generation ==
                                                              _generation &&
                                                          !_frameReady) {
                                                        setState(
                                                          () => _frameReady =
                                                              true,
                                                        );
                                                        _restoreView();
                                                      }
                                                    });
                                              }
                                              return child;
                                            },
                                        errorBuilder: (context, error, stack) {
                                          if (_frameReady) {
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                                  if (mounted &&
                                                      generation ==
                                                          _generation) {
                                                    setState(
                                                      () => _frameReady = false,
                                                    );
                                                  }
                                                });
                                          }
                                          return const UiText(
                                            'Reviewed scene unavailable. Vocabulary and audio remain available.',
                                          );
                                        },
                                      ),
                                      if (_frameReady)
                                        for (var i = 0; i < regions.length; i++)
                                          Positioned(
                                            left:
                                                (regions[i].bounds.center.dx *
                                                            w -
                                                        12)
                                                    .clamp(
                                                      0.0,
                                                      (w - 24).clamp(0.0, w),
                                                    ),
                                            top:
                                                (regions[i].bounds.center.dy *
                                                            h -
                                                        12)
                                                    .clamp(
                                                      0.0,
                                                      (h - 24).clamp(0.0, h),
                                                    ),
                                            child: _marker(
                                              byId[regions[i].senseId]!,
                                              regions[i],
                                              i + 1,
                                            ),
                                          ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  if (_frameReady)
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: l.ui344,
                        onPressed: _resetZoom,
                        icon: const Icon(Icons.zoom_out_map),
                      ),
                    ),
                  if (selected != null)
                    Card(
                      key: ValueKey('selected-study:${selected.senseId}'),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _term(
                              selected.target,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            _term(selected.source),
                            TextButton(
                              key: const ValueKey('open-study-word-card'),
                              onPressed: _opening ? null : _open,
                              child: Text(switch (Localizations.localeOf(
                                context,
                              ).languageCode) {
                                'bn' => 'শব্দ কার্ড খুলুন',
                                'es' => 'Abrir ficha de palabra',
                                _ => 'Open word card',
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  for (final region in regions)
                    ListTile(
                      key: ValueKey('study-region:${region.senseId}'),
                      selected: selected?.senseId == region.senseId,
                      leading: CircleAvatar(
                        child: Text('${regions.indexOf(region) + 1}'),
                      ),
                      title: _term(byId[region.senseId]!.target),
                      subtitle: _term(byId[region.senseId]!.source),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _select(byId[region.senseId]!, region),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
