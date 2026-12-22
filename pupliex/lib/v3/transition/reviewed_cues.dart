import '../../l10n/ui_text.dart';
import 'package:material_ui/material_ui.dart';

import '../pilot/pilot_catalog.dart';
import '../pilot/pilot_widgets.dart';
import 'reviewed_bindings.dart';

/// A reviewed word cue never substitutes a legacy model, generic icon or
/// answer-bearing description. The parent must keep grading disabled until
/// the current image reports ready, and allow a penalty-free skip on failure.
class ReviewedWordCue extends StatelessWidget {
  final Reviewed2DTransition transition;
  final String wordId, capability;
  final ImageRole role;
  final ValueChanged<PilotImageState> onStateChanged;
  const ReviewedWordCue({super.key,required this.transition,required this.wordId,
    required this.capability,required this.onStateChanged,this.role=ImageRole.normal});

  @override
  Widget build(BuildContext context) {
    final asset=transition.wordImage(wordId,gradedCapability:capability);
    if(asset==null) {
      return _UnavailableCue(key:ValueKey((wordId,capability)),onStateChanged:onStateChanged);
    }
    return PilotImage(key:ValueKey((wordId,capability,asset.id,asset.revision,role)),
      catalog:transition.catalog,asset:asset,role:role,answerFree:true,onStateChanged:onStateChanged);
  }
}

class _UnavailableCue extends StatefulWidget {
  final ValueChanged<PilotImageState> onStateChanged;
  const _UnavailableCue({super.key,required this.onStateChanged});
  @override
  State<_UnavailableCue> createState()=>_UnavailableCueState();
}
class _UnavailableCueState extends State<_UnavailableCue> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if(mounted) {widget.onStateChanged(PilotImageState.unavailable);}
    });
  }
  @override
  Widget build(BuildContext context)=>const Center(child:UiText('Picture unavailable — skip without penalty',textAlign:TextAlign.center));
}

/// A visual scene question uses only registered 2D polygons and grades once.
/// The scene contains no answer-revealing labels, markers or alt text. The
/// accessible skip remains available throughout loading, errors and zoom.
class ReviewedSceneQuestion extends StatefulWidget {
  final Reviewed2DTransition transition;
  final String wordId, topicId;
  final int page;
  final bool lowMemory,enabled;
  final ValueChanged<bool> onAnswer;
  final VoidCallback onSkip;
  const ReviewedSceneQuestion({super.key,required this.transition,required this.wordId,
    required this.topicId,required this.page,required this.onAnswer,required this.onSkip,this.lowMemory=false,this.enabled=true});
  @override
  State<ReviewedSceneQuestion> createState()=>_ReviewedSceneQuestionState();
}
class _ReviewedSceneQuestionState extends State<ReviewedSceneQuestion> {
  final _transform=TransformationController();
  PilotImageState _state=PilotImageState.loading;
  bool _resolved=false;
  bool? _correct;
  Offset? _answerPoint;
  bool get _eligible=>widget.transition.sceneEligible(widget.wordId,widget.topicId,widget.page);
  @override
  void didUpdateWidget(ReviewedSceneQuestion old) {
    super.didUpdateWidget(old);
    final questionChanged = old.transition != widget.transition ||
        old.wordId != widget.wordId ||
        old.topicId != widget.topicId ||
        old.page != widget.page;
    if (questionChanged) {
      _transform.value = Matrix4.identity();
      _resolved = false;
      _correct = null;
      _answerPoint = null;
    }
    if (questionChanged || old.lowMemory != widget.lowMemory) {
      // Decode quality changes are not new questions; a previously scored
      // question stays resolved and cannot award progress a second time.
      _state = PilotImageState.loading;
    }
  }
  void _skip() {
    if(_resolved||!widget.enabled) {return;}
    setState(()=>_resolved=true);
    widget.onSkip();
  }
  void _answer(Offset p) {
    if(_resolved||!widget.enabled||!_eligible||_state!=PilotImageState.ready) {return;}
    final correct = widget.transition.sceneHit(widget.wordId,widget.topicId,widget.page,p);
    setState(() {
      _resolved = true;
      _correct = correct;
      _answerPoint = p;
    });
    widget.onAnswer(correct);
  }
  @override
  void dispose() {_transform.dispose();super.dispose();}

  @override
  Widget build(BuildContext context) {
    final scene=widget.transition.pageScene(widget.topicId,widget.page);
    final asset=scene==null?null:widget.transition.catalog.assets[scene.assetId];
    final role=widget.lowMemory?ImageRole.low:ImageRole.normal;
    final variant=asset?.variants[role];
    final current=(widget.transition,widget.wordId,widget.topicId,widget.page,role);
    final targetSense = widget.transition.bindings.words[widget.wordId]?.senseId;
    final target = scene?.regions.where((r)=>r.senseId==targetSense).firstOrNull;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      if(!_eligible||asset==null||variant==null)
        const UiText('Reviewed scene unavailable. Skip without penalty.',textAlign:TextAlign.center)
      else ...[
        Row(children:[
          const Expanded(child:UiText('Tap the matching object. Pinch to zoom.')),
          IconButton(tooltip:'Reset scene zoom',onPressed:()=>_transform.value=Matrix4.identity(),icon:const Icon(Icons.zoom_out_map)),
        ]),
        LayoutBuilder(builder:(context,constraints){
          final w=constraints.maxWidth,h=w*variant.height/variant.width;
          return SizedBox(width:w,height:h,child:InteractiveViewer(
            transformationController:_transform,minScale:1,maxScale:4,
            child:GestureDetector(key:const ValueKey('reviewed-scene-target'),
              behavior:HitTestBehavior.opaque,excludeFromSemantics:true,
              onTapUp:(d)=>_answer(Offset(d.localPosition.dx/w,d.localPosition.dy/h)),
              child: Stack(fit: StackFit.expand, children: [
                PilotImage(key:ValueKey(current),catalog:widget.transition.catalog,
                  asset:asset,role:role,answerFree:true,onStateChanged:(state){
                    if(mounted && current==(widget.transition,widget.wordId,widget.topicId,widget.page,
                      widget.lowMemory?ImageRole.low:ImageRole.normal) && _state!=state) {
                      setState(()=>_state=state);
                    }
                  }),
                if (_correct != null && target != null)
                  Positioned(
                    left: (target.bounds.center.dx*w-16).clamp(0.0,(w-32).clamp(0.0,w)).toDouble(),
                    top: (target.bounds.center.dy*h-16).clamp(0.0,(h-32).clamp(0.0,h)).toDouble(),
                    child: const IgnorePointer(child: Icon(Icons.check_circle,
                      key:ValueKey('scene:correct-ring'),semanticLabel:'Correct location',
                      color:Color(0xff087c53),size:32)),
                  ),
                if (_correct == false && _answerPoint != null)
                  Positioned(
                    left: (_answerPoint!.dx*w-12).clamp(0.0,(w-24).clamp(0.0,w)).toDouble(),
                    top: (_answerPoint!.dy*h-12).clamp(0.0,(h-24).clamp(0.0,h)).toDouble(),
                    child: const IgnorePointer(child: Icon(Icons.cancel,
                      key:ValueKey('scene:wrong-tap'),semanticLabel:'Your selection',
                      color:Color(0xffbd3b42),size:24)),
                  ),
              ]),
            ),
          ));
        }),
      ],
      const SizedBox(height:8),
      OutlinedButton(onPressed:_resolved||!widget.enabled?null:_skip,
        style:OutlinedButton.styleFrom(minimumSize:const Size(48,48)),
        child:const UiText('Skip without penalty')),
    ]);
  }
}
