import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'pilot_catalog.dart';

enum PilotImageState { loading, ready, unavailable }

/// Local contained 2D image. No network fallback or generated vocabulary art.
/// A failed asset stays explicitly unavailable; it never becomes a graded cue.
class PilotImage extends StatefulWidget {
  final PilotCatalog catalog;
  final PilotAsset asset;
  final ImageRole role;
  final bool answerFree;
  final VoidCallback? onUnavailable;
  final ValueChanged<PilotImageState>? onStateChanged;
  const PilotImage({
    super.key,
    required this.catalog,
    required this.asset,
    this.role = ImageRole.normal,
    this.answerFree = false,
    this.onUnavailable,
    this.onStateChanged,
  });
  @override
  State<PilotImage> createState() => _PilotImageState();
}

class _PilotImageState extends State<PilotImage> {
  late Future<Uint8List> bytes;
  int _generation = 0;
  PilotImageState? _reported;
  void _report(PilotImageState next) {
    if (_reported == next) {
      return;
    }
    _reported = next;
    final generation = _generation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _generation) {
        return;
      }
      widget.onStateChanged?.call(next);
      if (next == PilotImageState.unavailable) {
        widget.onUnavailable?.call();
      }
    });
  }

  PilotVariant get variant =>
      widget.asset.variants[widget.role] ??
      widget.asset.variants[ImageRole.low]!;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(PilotImage old) {
    super.didUpdateWidget(old);
    if (old.catalog != widget.catalog ||
        old.asset != widget.asset ||
        old.role != widget.role) {
      _load();
    }
  }

  void _load() {
    ++_generation;
    _reported = null;
    bytes = widget.catalog.read(variant);
    // Error state is surfaced through FutureBuilder; caller may disable grading.
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: widget.answerFree ? 'Picture clue' : widget.asset.description,
    child: AspectRatio(
      aspectRatio: variant.width / variant.height,
      child: FutureBuilder<Uint8List>(
        future: bytes,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            _report(PilotImageState.loading);
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            _report(PilotImageState.unavailable);
            return const Center(
              child: Text(
                'Picture unavailable — skip without penalty',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ExcludeSemantics(
            child: Image.memory(
              snapshot.data!,
              fit: BoxFit.contain,
              cacheWidth: variant.width,
              cacheHeight: variant.height,
              gaplessPlayback: false,
              frameBuilder: (context, child, frame, synchronous) {
                _report(
                  synchronous || frame != null
                      ? PilotImageState.ready
                      : PilotImageState.loading,
                );
                return child;
              },
              errorBuilder: (context, error, stack) {
                _report(PilotImageState.unavailable);
                return const Center(
                  child: Text(
                    'Picture unavailable — skip without penalty',
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
          );
        },
      ),
    ),
  );
}

/// Scene coordinates are expressed in the original image's normalized space.
/// GestureDetector lives inside the transformed child, so hit positions remain
/// correct after pinch zoom and pan. The accessible list is independent of zoom.
class PilotSceneExplorer extends StatefulWidget {
  final PilotCatalog catalog;
  final List<PilotScene> pages;
  final bool lowMemory, requireDecoded, focusOnSelect;
  final int? selectedPage, regionLimit;
  final ValueChanged<int>? onPageChanged;
  final ValueChanged<SceneRegion>? onRegionSelected;
  const PilotSceneExplorer({
    super.key,
    required this.catalog,
    required this.pages,
    this.lowMemory = false,
    this.requireDecoded = false,
    this.focusOnSelect = false,
    this.selectedPage,
    this.regionLimit,
    this.onPageChanged,
    this.onRegionSelected,
  });
  @override
  State<PilotSceneExplorer> createState() => _PilotSceneExplorerState();
}

class _PilotSceneExplorerState extends State<PilotSceneExplorer> {
  final controller = TransformationController();
  final selected = <String, String>{};
  final transforms = <String, Matrix4>{};
  int page = 0;
  bool decoded = false;
  final _viewportKey = GlobalKey();
  List<SceneRegion> get regions => scene.regions
      .take(widget.regionLimit ?? scene.regions.length)
      .toList(growable: false);

  int _validPage(int requested) => widget.pages.isEmpty
      ? 0
      : requested.clamp(0, widget.pages.length - 1).toInt();

  @override
  void initState() {
    super.initState();
    page = _validPage(widget.selectedPage ?? 0);
  }

  @override
  void didUpdateWidget(PilotSceneExplorer old) {
    super.didUpdateWidget(old);
    final previous = page < old.pages.length ? old.pages[page] : null;
    final next = _validPage(widget.selectedPage ?? page);
    final replacement = widget.pages.isEmpty ? null : widget.pages[next];
    final catalogChanged = old.catalog != widget.catalog;
    final sceneChanged = previous != replacement;
    if (catalogChanged) {
      // Geometry and selections from a previous revision are not reusable.
      selected.clear();
      transforms.clear();
    } else if (sceneChanged && previous != null) {
      transforms[previous.id] = controller.value.clone();
    }
    page = next;
    if (catalogChanged || sceneChanged) {
      decoded = false;
      controller.value = replacement == null
          ? Matrix4.identity()
          : transforms[replacement.id]?.clone() ?? Matrix4.identity();
    }
    if (old.lowMemory != widget.lowMemory) {
      decoded = false;
    }
  }

  PilotScene get scene => widget.pages[page];
  PilotAsset get asset => widget.catalog.assets[scene.assetId]!;
  void _switch(int i) {
    if (i == page) {
      return;
    }
    if (widget.selectedPage != null && widget.onPageChanged != null) {
      widget.onPageChanged!(i);
      return;
    }
    transforms[scene.id] = controller.value.clone();
    setState(() {
      page = i;
      decoded = false;
      controller.value = transforms[scene.id]?.clone() ?? Matrix4.identity();
    });
  }

  void _select(SceneRegion region) {
    setState(() => selected[scene.id] = region.senseId);
    if (widget.focusOnSelect && (!widget.requireDecoded || decoded)) {
      final box = _viewportKey.currentContext?.findRenderObject();
      if (box is RenderBox && box.hasSize && !box.size.isEmpty) {
        final size = box.size;
        final scale = (0.7 / region.bounds.longestSide)
            .clamp(1.0, 4.0)
            .toDouble();
        final center = region.bounds.center;
        final x = (size.width / 2 - center.dx * size.width * scale)
            .clamp(size.width * (1 - scale), 0.0)
            .toDouble();
        final y = (size.height / 2 - center.dy * size.height * scale)
            .clamp(size.height * (1 - scale), 0.0)
            .toDouble();
        controller.value = Matrix4.identity()
          ..setEntry(0, 0, scale)
          ..setEntry(1, 1, scale)
          ..setEntry(0, 3, x)
          ..setEntry(1, 3, y);
      }
    }
    widget.onRegionSelected?.call(region);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pages.isEmpty) {
      return const Center(child: Text('Reviewed scene unavailable.'));
    }
    final role = widget.lowMemory ? ImageRole.low : ImageRole.normal;
    final variant = asset.variants[role]!;
    final previousSelection = selected[scene.id];
    final current = regions.any((r) => r.senseId == previousSelection)
        ? previousSelection
        : null;
    final activeScene = scene;
    final activeCatalog = widget.catalog;
    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.pages.length > 1)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < widget.pages.length; i++)
                  Semantics(
                    selected: page == i,
                    child: OutlinedButton(
                      key: ValueKey('pilot-page:$i'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        backgroundColor: page == i
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                      ),
                      onPressed: () => _switch(i),
                      child: Text(
                        widget.catalog.assets[widget.pages[i].assetId]!.label,
                      ),
                    ),
                  ),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  asset.label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Reset scene zoom',
                onPressed: () => controller.value = Matrix4.identity(),
                icon: const Icon(Icons.zoom_out_map),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth,
                  height = width * variant.height / variant.width;
              return SizedBox(
                key: _viewportKey,
                width: width,
                height: height,
                child: InteractiveViewer(
                  transformationController: controller,
                  minScale: 1,
                  maxScale: 4,
                  child: GestureDetector(
                    key: ValueKey('pilot-scene:${scene.id}'),
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) {
                      final region = scene.hit(
                        Offset(
                          details.localPosition.dx / width,
                          details.localPosition.dy / height,
                        ),
                      );
                      if (region != null &&
                          regions.contains(region) &&
                          (!widget.requireDecoded || decoded)) {
                        _select(region);
                      }
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PilotImage(
                          key: ValueKey(asset.id),
                          catalog: widget.catalog,
                          asset: asset,
                          role: role,
                          onStateChanged: (state) {
                            if (mounted &&
                                widget.pages.isNotEmpty &&
                                scene == activeScene &&
                                widget.catalog == activeCatalog &&
                                widget.lowMemory == (role == ImageRole.low) &&
                                decoded != (state == PilotImageState.ready)) {
                              setState(
                                () => decoded = state == PilotImageState.ready,
                              );
                            }
                          },
                        ),
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _RegionPainter(
                              widget.requireDecoded && !decoded
                                  ? const <SceneRegion>[]
                                  : regions,
                              current,
                              Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            current == null
                ? (regions.isEmpty
                      ? 'Reference image — no vocabulary hotspots.'
                      : 'Select an object on the scene or in the list.')
                : 'Selected: ${scene.regions.firstWhere((r) => r.senseId == current).label}',
            key: const ValueKey('pilot-selection'),
          ),
          const SizedBox(height: 8),
          if (regions.isNotEmpty)
            Text('Objects', style: Theme.of(context).textTheme.titleMedium),
          for (final region in regions)
            Semantics(
              selected: current == region.senseId,
              child: ListTile(
                key: ValueKey('pilot-object:${region.senseId}'),
                title: Text(region.label),
                minTileHeight: 48,
                leading: CircleAvatar(child: Text('${region.order + 1}')),
                trailing: current == region.senseId
                    ? const Icon(Icons.check_circle_outline)
                    : null,
                selected: current == region.senseId,
                onTap: () => _select(region),
              ),
            ),
        ],
      ),
    );
  }
}

class _RegionPainter extends CustomPainter {
  final List<SceneRegion> regions;
  final String? selected;
  final Color color;
  _RegionPainter(this.regions, this.selected, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    for (final region in regions) {
      final path = Path()
        ..addPolygon(
          region.polygon
              .map((p) => Offset(p.dx * size.width, p.dy * size.height))
              .toList(),
          true,
        );
      final active = selected == region.senseId;
      if (active) {
        canvas.drawPath(path, Paint()..color = color.withValues(alpha: .18));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = active ? 3 : 1.5,
      );
      final center = region.bounds.center;
      final p = Offset(center.dx * size.width, center.dy * size.height);
      canvas.drawCircle(p, 10, Paint()..color = color);
      final text = TextPainter(
        text: TextSpan(
          text: '${region.order + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, p - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(covariant _RegionPainter old) =>
      old.regions != regions || old.selected != selected || old.color != color;
}
