import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../widgets/picture_crop.dart';

import '../core/models.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../worlds/mesh_world.dart';
import '../worlds/mesh_object.dart';

/// Original supplementary reference content, separate from the extracted
/// vocabulary. It never creates Word IDs or changes learning progress.
class ReferenceFigure {
  final String title, description;
  final List<MeshFace> faces;
  const ReferenceFigure(this.title, this.description, this.faces);
}

class ReferencePage {
  final String title;
  final List<ReferenceFigure> figures;
  const ReferencePage(this.title, this.figures);
}

const _paper = Color(0xfff1d8a1),
    _wood = Color(0xff8e6344),
    _ink = Color(0xff354557);
const _sea = Color(0xff81c6d9),
    _green = Color(0xff72b792),
    _gold = Color(0xffe6b757);
const _blue = Color(0xff759bcb),
    _rose = Color(0xffce806d),
    _gray = Color(0xffb4bfc8);
List<MeshFace> _freeze(MeshBuilder b) => List.unmodifiable(b.faces);
List<MeshFace> _document({bool seal = false, bool amendment = false}) {
  final b = MeshBuilder();
  b.box(-.75, -.55, .04, 1.50, 1.10, .12, _wood);
  b.box(-.64, -.46, .17, 1.28, .92, .035, _paper);
  for (var i = 0; i < 7; i++) {
    b.box(-.51, -.31 + i * .105, .207, i == 0 ? .63 : 1.0, .023, .008, _ink);
  }
  if (seal) {
    b.cylinder(.39, .28, .212, .13, .055, _rose, sides: 28);
    b.cylinder(.39, .28, .269, .075, .008, _gold, sides: 24);
  }
  if (amendment) {
    b.box(-.70, -.50, .30, .45, .28, .10, _blue);
    b.box(-.66, -.46, .405, .37, .025, .012, Colors.white);
  }
  return _freeze(b);
}

List<MeshFace> _communities() {
  final b = MeshBuilder();
  b.box(-1.18, -.77, 0, 2.36, 1.54, .08, _green);
  // Abstract community landscape, not a depiction of a particular nation.
  for (var i = 0; i < 5; i++) {
    final x = -.89 + i * .42, y = i.isEven ? -.33 : .30;
    b.box(x - .13, y - .15, .08, .26, .30, .27, _wood);
    b.face([
      V3(x - .18, y - .19, .35),
      V3(x + .18, y - .19, .35),
      V3(x, y - .19, .56),
    ], _paper);
    b.face([
      V3(x + .18, y + .19, .35),
      V3(x - .18, y + .19, .35),
      V3(x, y + .19, .56),
    ], _paper);
    b.face([
      V3(x - .18, y - .19, .35),
      V3(x, y - .19, .56),
      V3(x, y + .19, .56),
      V3(x - .18, y + .19, .35),
    ], _paper);
    b.face([
      V3(x, y - .19, .56),
      V3(x + .18, y - .19, .35),
      V3(x + .18, y + .19, .35),
      V3(x, y + .19, .56),
    ], _paper);
  }
  b.box(-1.18, -.10, .081, 2.36, .18, .024, _sea);
  return _freeze(b);
}

List<MeshFace> _ballot() {
  final b = MeshBuilder();
  b.box(-.65, -.44, .03, 1.30, .88, .62, _blue);
  b.box(-.69, -.48, .65, 1.38, .96, .11, _gray);
  b.box(-.38, -.04, .762, .76, .08, .015, _ink);
  b.box(-.25, -.025, .78, .50, .05, .49, _paper);
  b.box(-.17, .028, .92, .34, .008, .028, _ink);
  b.box(-.17, .028, 1.03, .26, .008, .028, _ink);
  return _freeze(b);
}

List<MeshFace> _equalRights() {
  final b = MeshBuilder();
  b.box(-.66, -.41, .02, 1.32, .82, .12, _wood);
  b.cylinder(0, 0, .14, .10, .75, _gold, sides: 24);
  b.box(-.72, -.035, .88, 1.44, .07, .07, _gold);
  for (final x in [-.56, .56]) {
    b.box(x - .24, -.21, .45, .48, .42, .07, _gold);
    for (final y in [-.15, .15]) {
      b.face([V3(x - .19, y, .52), V3(x + .19, y, .52), V3(x, y, .88)], _gray);
      b.face([V3(x + .19, y, .52), V3(x - .19, y, .52), V3(x, y, .88)], _gray);
    }
  }
  return _freeze(b);
}

List<MeshFace> _northAmerica() {
  final b = MeshBuilder();
  b.box(-1.28, -1.08, 0, 2.56, 2.16, .07, _sea);
  // Raised positional diagram: broad north/south relations only.
  b.box(-.86, -.91, .07, .45, .37, .19, _blue); // Alaska
  b.box(-.46, -.91, .07, 1.35, .62, .19, _blue); // Canada
  b.box(-.46, -.25, .07, 1.22, .52, .19, _green); // United States
  b.box(-.20, .29, .07, .75, .33, .19, _gold); // Mexico
  b.box(.36, .64, .07, .43, .20, .19, _rose); // Central America
  for (var i = 0; i < 3; i++) {
    b.box(.83 + i * .10, .36 + i * .08, .07, .08, .07, .10, _gray); // Caribbean
  }
  return _freeze(b);
}

List<MeshFace> _centralAmerica() {
  final b = MeshBuilder();
  b.box(-1.25, -.93, 0, 2.50, 1.86, .07, _sea);
  // A directional connection diagram, not borders or relative area.
  const blocks = [
    (-.95, -.66, .45, .40, _gold),
    (-.43, -.66, .19, .28, _blue),
    (-.43, -.30, .52, .28, _green),
    (-.85, -.24, .33, .18, _rose),
    (.12, .00, .42, .29, _gray),
    (.43, .32, .32, .22, _gold),
    (.69, .57, .40, .19, _green),
  ];
  for (final p in blocks) {
    b.box(p.$1, p.$2, .07, p.$3, p.$4, .17, p.$5);
  }
  return _freeze(b);
}

final _referencePages = <String, List<ReferencePage>>{
  't086': [
    ReferencePage('Foundations', [
      ReferenceFigure(
        'Before 1776',
        'Indigenous nations lived across North America long before the United States was established. This landscape is symbolic.',
        _communities(),
      ),
      ReferenceFigure(
        '1776 · Declaration of Independence',
        'The thirteen colonies declared independence from Great Britain.',
        _document(seal: true),
      ),
      ReferenceFigure(
        '1787 · Constitution',
        'The Constitution was drafted and signed in 1787; the new federal government began operating in 1789.',
        _document(),
      ),
    ]),
    ReferencePage('Rights and citizenship', [
      ReferenceFigure(
        '1865 · Thirteenth Amendment',
        'The amendment abolished slavery and involuntary servitude, except as punishment for a crime.',
        _document(amendment: true),
      ),
      ReferenceFigure(
        '1920 · Nineteenth Amendment',
        'Voting rights could no longer be denied on account of sex, although other discriminatory barriers remained.',
        _ballot(),
      ),
      ReferenceFigure(
        '1964 · Civil Rights Act',
        'The Act prohibited discrimination in important areas such as public accommodations and employment.',
        _equalRights(),
      ),
    ]),
  ],
  't093': [
    ReferencePage('North America', [
      ReferenceFigure(
        'Regional orientation',
        'Canada lies north of the contiguous United States; Mexico lies to its south. Alaska is in the northwest. Central America extends southeast from Mexico; Caribbean islands lie offshore. This raised diagram is schematic, not a political map or a scale drawing.',
        _northAmerica(),
      ),
    ]),
    ReferencePage('Central America', [
      ReferenceFigure(
        'Seven countries',
        'From the northwest toward the southeast: Guatemala and Belize, Honduras and El Salvador, Nicaragua, Costa Rica and Panama. The diagram shows broad relative positions only, not borders, territories or areas.',
        _centralAmerica(),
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
            ? const Center(child: Text('Reference content unavailable.'))
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PxTokens.s12,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Previous reference page',
                          onPressed: page == 0
                              ? null
                              : () => setState(() => page--),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              'Page ${page + 1} of ${pages.length}',
                              textAlign: TextAlign.center,
                              style: PxText.bodyM,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next reference page',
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
                        if(reviewed!=null) ...[
                          const SizedBox(height:PxTokens.s12),
                          AspectRatio(aspectRatio:1.6,child:ScenePreview(topic:widget.topic,page:page,maxDecodeWidth:2048)),
                        ],
                        for (final figure in pages[page].figures) ...[
                          const SizedBox(height: PxTokens.s24),
                          Text(figure.title, style: PxText.titleM),
                          const SizedBox(height: PxTokens.s8),
                          if(reviewed==null) ReferenceFigureView(
                            key: ValueKey(figure.title),
                            figure: figure,
                          ),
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

class ReferenceFigureView extends StatefulWidget {
  final ReferenceFigure figure;
  const ReferenceFigureView({super.key, required this.figure});
  @override
  State<ReferenceFigureView> createState() => _ReferenceFigureViewState();
}

class _ReferenceFigureViewState extends State<ReferenceFigureView> {
  double rotation = 0;
  final transform = TransformationController();
  @override
  void dispose() {
    transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        image: true,
        label: 'Original 3D reference illustration: ${widget.figure.title}',
        child: AspectRatio(
          aspectRatio: 1.45,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(PxTokens.lg),
            child: ColoredBox(
              color: PxTokens.tonal(Theme.of(context).brightness),
              child: InteractiveViewer(
                transformationController: transform,
                minScale: 1,
                maxScale: 3,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: MeshObjectPainter(
                      widget.figure.faces,
                      angle: rotation * math.pi * 2,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Row(
        children: [
          const Icon(
            Icons.threed_rotation_rounded,
            semanticLabel: 'Rotate illustration',
          ),
          Expanded(
            child: Slider(
              value: rotation,
              onChanged: (v) => setState(() => rotation = v),
              semanticFormatterCallback: (v) => '${(v * 360).round()} degrees',
            ),
          ),
          IconButton(
            tooltip: 'Reset view',
            onPressed: () {
              transform.value = Matrix4.identity();
              setState(() => rotation = 0);
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
    ],
  );
}
