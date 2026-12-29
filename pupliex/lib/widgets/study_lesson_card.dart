import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/models.dart';
import '../core/progress_store.dart';
import '../l10n/ui_text.dart';
import '../theme/px_text.dart';
import '../theme/tokens.dart';
import '../v3/transition/generated_word_images.dart';
import 'cover_art.dart';
import 'px_button.dart';
import 'px_progress.dart';

/// Decoration for the offline lesson entry point. The artwork never
/// supplies an answer, a score or a reviewed-content binding.
class StudyLessonCard extends StatelessWidget {
  const StudyLessonCard({
    super.key,
    required this.topic,
    required this.images,
    required this.continuing,
    required this.onStart,
  });

  final Topic topic;
  final GeneratedWordImages images;
  final bool continuing;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressStore>();
    final mastered = progress.topicStats(topic).mastered;
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 700;
    return Material(
      color: PxTokens.deepOcean,
      borderRadius: BorderRadius.circular(PxTokens.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: (size.shortestSide * (compact ? .29 : .38)).clamp(105.0, 214.0),
                child: _Cover(
                  key: ValueKey((images, topic.id)),
                  images: images,
                  topic: topic,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: PxTokens.deepOcean,
                    borderRadius: BorderRadius.circular(PxTokens.md),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: UiText('Up next', style: PxText.label.copyWith(color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, compact ? 8 : 12, 16, compact ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    Text(topic.title, style: PxText.titleL.copyWith(color: Colors.white)),
                    Text(
                      uiArgs(context, '{a} of {b} mastered', [mastered, topic.words.length]),
                      style: PxText.label.copyWith(color: PxTokens.tonalLight),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                PxProgressBar(
                  value: progress.topicFraction(topic),
                  color: PxTokens.mint,
                  trackColor: Colors.white.withValues(alpha: .25),
                ),
                SizedBox(height: compact ? 12 : 16),
                PxButton(
                  key: const ValueKey('home:resume'),
                  color: PxTokens.mint,
                  label: continuing ? 'Continue: ${topic.title}' : 'Start learning',
                  icon: Icons.play_arrow_rounded,
                  onTap: onStart,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Cover extends StatefulWidget {
  const _Cover({super.key, required this.images, required this.topic});
  final GeneratedWordImages images;
  final Topic topic;

  @override
  State<_Cover> createState() => _CoverState();
}

class _CoverState extends State<_Cover> {
  // The parent keys this state by both the installed catalog and the topic.
  late final Future<Uint8List?> _scene = _load();

  Future<Uint8List?> _load() async {
    final catalog = await widget.images.scenes;
    final page = catalog?.page(widget.topic.id, 0);
    if (page == null || page.kind != 'context-scene') return null;
    return page.read();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: PxTokens.tonal(Theme.of(context).brightness),
      child: TopicCover(topic: widget.topic),
    );
    if (widget.topic.id == 't028' && widget.topic.title == 'A Kitchen') {
      return Image.asset(
        'assets/brand/pip_kitchen.png',
        key: const ValueKey('kitchen-lesson-cover'),
        fit: BoxFit.cover,
        alignment: const Alignment(0, .34),
        cacheWidth: 1080,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return FutureBuilder<Uint8List?>(
      future: _scene,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const ColoredBox(color: PxTokens.deepOcean);
        }
        if (!snapshot.hasData) return fallback;
        return Image.memory(
          snapshot.data!,
          fit: BoxFit.cover,
          cacheWidth: 1080,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => fallback,
        );
      },
    );
  }
}
