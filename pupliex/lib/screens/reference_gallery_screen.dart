import '../v3/preview/preview_explorer.dart';
import '../v3/transition/generated_word_images.dart';
import '../l10n/ui_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../widgets/picture_crop.dart';

import '../core/models.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';

/// Original supplementary reference content, separate from the extracted
/// vocabulary. It never creates Word IDs or changes learning progress.
class ReferenceFigure {
  final String title, description;
  const ReferenceFigure(this.title, this.description);
}

class ReferencePage {
  final String title;
  final List<ReferenceFigure> figures;
  const ReferencePage(this.title, this.figures);
}

const _referencePages = <String, List<ReferencePage>>{
  't086': [
    ReferencePage('Foundations', [
      ReferenceFigure(
        'Before 1776',
        'Indigenous nations lived across North America long before the United States was established. This landscape is symbolic.',
      ),
      ReferenceFigure(
        '1776 · Declaration of Independence',
        'The thirteen colonies declared independence from Great Britain.',
      ),
      ReferenceFigure(
        '1787 · Constitution',
        'The Constitution was drafted and signed in 1787; the new federal government began operating in 1789.',
      ),
    ]),
    ReferencePage('Rights and citizenship', [
      ReferenceFigure(
        '1865 · Thirteenth Amendment',
        'The amendment abolished slavery and involuntary servitude, except as punishment for a crime.',
      ),
      ReferenceFigure(
        '1920 · Nineteenth Amendment',
        'Voting rights could no longer be denied on account of sex, although other discriminatory barriers remained.',
      ),
      ReferenceFigure(
        '1964 · Civil Rights Act',
        'The Act prohibited discrimination in important areas such as public accommodations and employment.',
      ),
    ]),
  ],
  't093': [
    ReferencePage('North America', [
      ReferenceFigure(
        'Regional orientation',
        'Canada lies north of the contiguous United States; Mexico lies to its south. Alaska is in the northwest. Central America extends southeast from Mexico; Caribbean islands lie offshore. This regional description is schematic, not a political map or a scale drawing.',
      ),
    ]),
    ReferencePage('Central America', [
      ReferenceFigure(
        'Seven countries',
        'From the northwest toward the southeast: Guatemala and Belize, Honduras and El Salvador, Nicaragua, Costa Rica and Panama. The diagram shows broad relative positions only, not borders, territories or areas.',
      ),
    ]),
  ],
};
List<ReferencePage> referencePagesFor(String id) =>
    _referencePages[id] ?? const [];
bool hasSupplementaryGallery(Topic topic) => referencePagesFor(topic.id).isNotEmpty;
bool hasReferenceGallery(Topic topic) =>
    topic.words.isEmpty && hasSupplementaryGallery(topic);

class ReferenceGalleryScreen extends StatefulWidget {
  final Topic topic;
  const ReferenceGalleryScreen({super.key, required this.topic});
  @override
  State<ReferenceGalleryScreen> createState() => _ReferenceGalleryState();
}

class _ReferenceGalleryState extends State<ReferenceGalleryScreen> {
  int page = 0;
  @override
  Widget build(BuildContext context) {
    final reviewed=context.watch<Reviewed2DTransition?>();
    final pages = referencePagesFor(widget.topic.id);
    final previews = context.watch<GeneratedWordImages?>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.topic.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: pages.isEmpty
            ? const Center(child: UiText('Reference content unavailable.'))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PxTokens.s12,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: uiText(context,'Previous reference page'),
                          onPressed: page == 0
                              ? null
                              : () => setState(() => page--),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              uiArgs(context,'Page {a} of {b}',[page+1,pages.length]),
                              textAlign: TextAlign.center,
                              style: PxText.bodyM,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: uiText(context,'Next reference page'),
                          onPressed: page + 1 == pages.length
                              ? null
                              : () => setState(() => page++),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      key: ValueKey(page),
                      padding: const EdgeInsets.all(PxTokens.s20),
                      children: [
                        Text(pages[page].title, style: PxText.titleL),
                        const SizedBox(height: PxTokens.s8),
                        Text(
                          widget.topic.words.isEmpty
                            ? 'Original supplementary reference illustrations. Not reproduced dictionary pages; no graded vocabulary is available for this topic.'
                            : 'Supplementary reference illustrations, separate from the vocabulary list. This gallery does not award learning progress.',
                        ),
                        if (reviewed?.pageScene(widget.topic.id, page)?.referenceOnly == true) ...[
                          const SizedBox(height: PxTokens.s12),
                          AspectRatio(aspectRatio: 1.6, child: ScenePreview(topic: widget.topic, page: page, maxDecodeWidth: 2048)),
                        ] else if (reviewed == null && widget.topic.words.isEmpty &&
                            previews?.hasPagePreviews == true)
                          PreviewExplorer(images: previews!, topic: widget.topic, page: page)
                        else
                          const UiText('Reviewed reference picture unavailable.'),
                        for (final figure in pages[page].figures) ...[
                          const SizedBox(height: PxTokens.s24),
                          Text(figure.title, style: PxText.titleM),
                          const SizedBox(height: PxTokens.s8),
                          const SizedBox(height: PxTokens.s8),
                          Text(figure.description, style: PxText.bodyM),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

