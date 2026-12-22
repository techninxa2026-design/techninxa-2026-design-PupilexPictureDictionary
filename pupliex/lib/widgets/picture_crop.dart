import '../v3/transition/generated_word_images.dart';
import '../l10n/ui_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../v3/pilot/pilot_catalog.dart';
import '../v3/pilot/pilot_widgets.dart';

import '../core/models.dart';
import '../theme/tokens.dart';

/// Returns the normalized source rectangle, preserving the original page ratio.
Rect cropBounds(
  TopicPage page,
  Word word, {
  double zoom = .36,
  double aspect = 1,
}) {
  if (!word.hasPic ||
      !aspect.isFinite ||
      aspect <= 0 ||
      !zoom.isFinite ||
      page.w <= 0 ||
      page.h <= 0 ||
      !word.hx!.isFinite ||
      !word.hy!.isFinite ||
      word.hx! < 0 ||
      word.hx! > 1 ||
      word.hy! < 0 ||
      word.hy! > 1) {
    throw ArgumentError('Invalid picture geometry');
  }
  var vw = zoom.clamp(.08, 1.0).toDouble();
  var vh = vw * page.aspect / aspect;
  if (vh > 1) {
    vh = 1;
    vw = aspect / page.aspect;
  }
  final left = (word.hx! - vw / 2).clamp(0.0, 1.0 - vw).toDouble();
  final top = (word.hy! - vh / 2).clamp(0.0, 1.0 - vh).toDouble();
  return Rect.fromLTWH(left, top, vw, vh);
}

/// Old scan interface retained only for a legacy question guard. It never loads
/// the original book. Graded scene questions require independently reviewed 2D art.
class ReadyArtwork extends StatelessWidget {
  final TopicPage page;
  final BoxFit fit;
  final ValueChanged<bool>? onReady;
  final int? cacheWidth;
  const ReadyArtwork({
    super.key,
    required this.page,
    this.fit = BoxFit.fill,
    this.onReady,
    this.cacheWidth,
  });
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) onReady?.call(false);
    });
    return const Center(
      child: UiText(
        'Original interactive scene not available',
        textAlign: TextAlign.center,
      ),
    );
  }
}

class PictureCrop extends StatelessWidget {
  final Topic topic;
  final Word word;
  final double zoom, aspect, radius;
  final bool ring;
  final ValueChanged<bool>? onReady;
  const PictureCrop({
    super.key,
    required this.topic,
    required this.word,
    this.zoom = .36,
    this.aspect = 1,
    this.radius = PxTokens.md,
    this.ring = false,

    this.onReady,
  });
  @override
  Widget build(BuildContext context) {
    final reviewed = context.watch<Reviewed2DTransition?>();
    if (reviewed != null) {
      final asset = reviewed.wordImage(word.id);
      if (asset == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {onReady?.call(false);}
        });
      }
      return AspectRatio(
        aspectRatio: aspect,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            child: asset == null
              ? const Center(child: UiText('Picture unavailable',textAlign:TextAlign.center))
              : Center(child: PilotImage(
                  key: ValueKey((word.id,asset.revision)),
                  catalog: reviewed.catalog, asset:asset, answerFree:true,
                  onStateChanged: (state) {
                    // Loading a replacement is not a valid grading cue.
                    onReady?.call(state == PilotImageState.ready);
                  },
                )),
          ),
        ),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) onReady?.call(false);
    });
    final generated=context.watch<GeneratedWordImages?>();
    return AspectRatio(
      aspectRatio: aspect,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: generated?.contains(word.id)==true ? GeneratedWordImage(catalog:generated!,word:word) : const Center(child: UiText('Picture unavailable', textAlign: TextAlign.center)),
      ),
    );
  }
}

class WordThumb extends StatelessWidget {
  final Topic topic;
  final Word word;
  final double size;
  const WordThumb({
    super.key,
    required this.topic,
    required this.word,
    this.size = 56,
  });
  @override
  Widget build(BuildContext context) {
    final reviewed = context.watch<Reviewed2DTransition?>();
    final asset = reviewed?.wordImage(word.id);
    final generated=context.watch<GeneratedWordImages?>();
    return ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: const Color(0xfff7f2e8),
          child: asset != null
              ? Center(child: PilotImage(catalog: reviewed!.catalog, asset: asset, role: ImageRole.thumb, answerFree: true))
              : generated?.contains(word.id)==true ? GeneratedWordImage(catalog:generated!,word:word,cacheWidth:(size*MediaQuery.devicePixelRatioOf(context)).ceil().clamp(1,320).toInt()) : const Tooltip(message: 'Audio and text only', child: Icon(Icons.volume_up_outlined)),
        ),
      ),
    ),
  );
  }
}

class ScenePreview extends StatelessWidget {
  final Topic topic;
  final int page;
  final Color? tint;
  final int maxDecodeWidth;
  const ScenePreview({
    super.key,
    required this.topic,
    this.page = 0,
    this.tint,
    this.maxDecodeWidth = 480,
  });
  @override
  Widget build(BuildContext context) {
    final reviewed = context.watch<Reviewed2DTransition?>();
    final scene = reviewed?.pageScene(topic.id,page);
    final asset = scene == null ? null : reviewed!.catalog.assets[scene.assetId];
    return ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: tint ?? Theme.of(context).colorScheme.surfaceContainerLow,
      child: asset == null ? const Center(child: UiText('Scene unavailable')) : Center(child: PilotImage(catalog: reviewed!.catalog, asset: asset, role: maxDecodeWidth <= 1280 ? ImageRole.low : ImageRole.normal)),
    ),
  );
  }
}

class WordContextPreview extends StatelessWidget {
  final Topic topic;
  final Word word;
  final bool approved;
  final double size;
  const WordContextPreview({
    super.key,
    required this.topic,
    required this.word,
    required this.approved,
    this.size = 64,
  });
  @override
  Widget build(BuildContext context) =>
      WordThumb(topic: topic, word: word, size: size);
}
