import 'dart:math' as math;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';
import '../../l10n/ui_text.dart';
import '../pilot/pilot_catalog.dart';
import '../pilot/pilot_widgets.dart';
import '../transition/generated_word_images.dart';
import 'private_scenes.dart';

/// Used only on the topic and reference routes. No score/progress callbacks.
class PreviewExplorer extends StatelessWidget {
  const PreviewExplorer({
    super.key,
    required this.images,
    required this.topic,
    required this.page,
    this.onOpenWord,
  });
  final GeneratedWordImages images;
  final Topic topic;
  final int page;
  final ValueChanged<Word>? onOpenWord;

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
        key: ObjectKey(draft),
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
  });
  final PreviewPage page;
  final Map<String, Word> words;
  final ValueChanged<Word>? onOpenWord;

  @override
  State<_ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<_ExplorePage> {
  late final Future<Uint8List> bytes = widget.page.read();
  final zoom = TransformationController();
  final viewport = GlobalKey();
  SceneRegion? selected;

  @override
  void dispose() {
    zoom.dispose();
    super.dispose();
  }

  void select(SceneRegion region) {
    final box = viewport.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return;
    final size = box.size;
    final s = (.68 / region.bounds.longestSide).clamp(1.0, 5.0).toDouble();
    final center = region.bounds.center;
    double offset(double edge, double c) =>
        (edge * (.5 - c * s)).clamp(edge * (1 - s), 0.0).toDouble();
    zoom.value = Matrix4.identity()
      ..setEntry(0, 0, s)
      ..setEntry(1, 1, s)
      ..setEntry(0, 3, offset(size.width, center.dx))
      ..setEntry(1, 3, offset(size.height, center.dy));
    setState(() => selected = region);
    Scrollable.ensureVisible(viewport.currentContext!, alignment: .1);
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page, scene = page.geometry;
    final theme = Theme.of(context);
    final choice = selected;
    final title = switch (page.kind) {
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
            IconButton(
              tooltip: uiText(context, 'Reset scene zoom'),
              icon: const Icon(Icons.zoom_out_map),
              onPressed: () {
                zoom.value = Matrix4.identity();
                setState(() => selected = null);
              },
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
                                    choice != null
                                        ? [choice]
                                        : page.kind == 'study-board'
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
                      if (choice == null)
                        const UiText(
                          'Select an object on the scene or in the list.',
                        )
                      else ...[
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            uiArgs(context, 'Selected: {a}', [choice.label]),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          key: const ValueKey('open-draft-word'),
                          onPressed: () => widget.onOpenWord?.call(
                            widget.words[choice.senseId]!,
                          ),
                          label: Text(widget.words[choice.senseId]!.display),
                          icon: const Icon(Icons.arrow_forward_rounded),
                        ),
                      ],
                      const Divider(height: 24),
                      for (final region in scene.regions)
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
                              region.label == widget.words[region.senseId]!.text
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
