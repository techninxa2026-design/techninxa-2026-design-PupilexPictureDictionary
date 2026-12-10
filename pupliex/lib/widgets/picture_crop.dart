import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/models.dart';
import '../core/theme.dart';
import 'common.dart';

/// Returns the normalized source rectangle, preserving the original page ratio.
Rect cropBounds(TopicPage page,Word word,{double zoom=.36,double aspect=1}){
  if(!word.hasPic||!aspect.isFinite||aspect<=0||!zoom.isFinite||page.w<=0||page.h<=0||!word.hx!.isFinite||!word.hy!.isFinite||word.hx!<0||word.hx!>1||word.hy!<0||word.hy!>1)throw ArgumentError('Invalid picture geometry');
  var vw=zoom.clamp(.08,1.0).toDouble();
  var vh=vw*page.aspect/aspect;
  if(vh>1){vh=1;vw=aspect/page.aspect;}
  final left=(word.hx!-vw/2).clamp(0.0,1.0-vw).toDouble();
  final top=(word.hy!-vh/2).clamp(0.0,1.0-vh).toDouble();
  return Rect.fromLTWH(left,top,vw,vh);
}

/// Reports decoding only once for each asset and does not expose an answer label.
class ReadyArtwork extends StatefulWidget{
  final TopicPage page;
  final BoxFit fit;
  final ValueChanged<bool>? onReady;
  final int? cacheWidth;
  const ReadyArtwork({super.key,required this.page,this.fit=BoxFit.fill,this.onReady,this.cacheWidth});
  @override State<ReadyArtwork> createState()=>_ReadyArtworkState();
}
class _ReadyArtworkState extends State<ReadyArtwork>{
  bool? reported;int generation=0;
  @override void didUpdateWidget(covariant ReadyArtwork oldWidget){
    super.didUpdateWidget(oldWidget);if(oldWidget.page.asset!=widget.page.asset||oldWidget.cacheWidth!=widget.cacheWidth){reported=null;generation++;}
  }
  void report(bool ok){
    if(reported==ok)return;reported=ok;
    final ticket=generation;
    WidgetsBinding.instance.addPostFrameCallback((_){if(mounted&&ticket==generation&&reported==ok)widget.onReady?.call(ok);});
  }
  @override Widget build(BuildContext context)=>Image.asset(widget.page.asset,fit:widget.fit,
    cacheWidth:widget.cacheWidth,filterQuality:FilterQuality.medium,gaplessPlayback:false,
    excludeFromSemantics:true,
    frameBuilder:(context,child,frame,sync){
      if(sync||frame!=null){report(true);return child;}
      return const Center(child:CircularProgressIndicator());
    },errorBuilder:(context,error,stack){
      report(false);return const Center(child:Padding(padding:EdgeInsets.all(8),child:Text('Illustration unavailable',textAlign:TextAlign.center)));
    });
}
class PictureCrop extends StatelessWidget{
  final Topic topic;final Word word;final double zoom,aspect,radius;
  final bool ring;final ValueChanged<bool>? onReady;
  const PictureCrop({super.key,required this.topic,required this.word,this.zoom=.36,this.aspect=1,this.radius=20,this.ring=false,this.onReady});
  @override Widget build(BuildContext context){
    if(!word.hasPic||word.page<0||word.page>=topic.pages.length){
      WidgetsBinding.instance.addPostFrameCallback((_){if(context.mounted)onReady?.call(false);});
      return AspectRatio(aspectRatio:aspect,child:const Center(child:Text('No linked illustration')));
    }
    final page=topic.pages[word.page];
    final bounds=cropBounds(page,word,zoom:zoom,aspect:aspect);
    return AspectRatio(aspectRatio:aspect,child:LayoutBuilder(builder:(context,c){
      final w=c.maxWidth,h=c.maxHeight;
      final fullW=w/bounds.width,fullH=h/bounds.height;
      final dotX=(word.hx!-bounds.left)*fullW,dotY=(word.hy!-bounds.top)*fullH;
      final decodeWidth=math.min(page.w,math.max(480,(fullW*MediaQuery.devicePixelRatioOf(context)).ceil())).toInt();
      return ClipRRect(borderRadius:BorderRadius.circular(radius),child:ColoredBox(color:Colors.white,child:Stack(clipBehavior:Clip.hardEdge,children:[
        Positioned(left:-bounds.left*fullW,top:-bounds.top*fullH,width:fullW,height:fullH,
          child:ReadyArtwork(page:page,cacheWidth:decodeWidth,onReady:onReady)),
        if(ring)Positioned(left:dotX-19,top:dotY-19,child:const IgnorePointer(child:PulseDot(size:20,color:PX.coral)))
      ])));
    }));
  }
}
class WordThumb extends StatelessWidget{
  final Topic topic;final Word word;final double size;
  const WordThumb({super.key,required this.topic,required this.word,this.size=56});
  @override Widget build(BuildContext context)=>SizedBox.square(dimension:size,child:word.hasPic
    ?PictureCrop(topic:topic,word:word,zoom:.3,radius:14)
    :const Icon(Icons.text_fields_rounded));
}

/// Low-resolution *context* preview. Never use this as a graded question cue.
/// Contain preserves the original composition (including dialogues/labels).
class ScenePreview extends StatelessWidget{
  final Topic topic;
  final int page;
  final Color? tint;
  final int maxDecodeWidth;
  const ScenePreview({super.key,required this.topic,this.page=0,this.tint,this.maxDecodeWidth=480});
  @override Widget build(BuildContext context){
    final art=topic.pages[page.clamp(0,topic.pages.length-1).toInt()];
    final placeholder=Center(child:Icon(Icons.auto_stories_outlined,size:32,color:Theme.of(context).colorScheme.primary));
    return ClipRRect(borderRadius:BorderRadius.circular(16),child:ColoredBox(
      color:tint??Theme.of(context).colorScheme.surfaceContainerLow,
      child:LayoutBuilder(builder:(context,c){
        final decode=(c.maxWidth*MediaQuery.devicePixelRatioOf(context)).ceil().clamp(160,math.max(160,maxDecodeWidth)).toInt();
        return Padding(padding:const EdgeInsets.all(5),child:Image.asset(art.asset,
          fit:BoxFit.contain,width:c.maxWidth,height:c.maxHeight,cacheWidth:math.min(art.w,decode),
          filterQuality:FilterQuality.medium,excludeFromSemantics:true,
          frameBuilder:(context,child,frame,sync)=>sync||frame!=null?child:placeholder,
          errorBuilder:(context,error,stack)=>placeholder));
      })));
  }
}

/// Browsing thumbnails distinguish a reviewed object from its page context.
class WordContextPreview extends StatelessWidget{
  final Topic topic;
  final Word word;
  final bool approved;
  final double size;
  const WordContextPreview({super.key,required this.topic,required this.word,required this.approved,this.size=64});
  @override Widget build(BuildContext context)=>SizedBox.square(dimension:size,child:approved&&word.hasPic
    ?WordThumb(topic:topic,word:word,size:size)
    :Semantics(label:'Original page context',child:ScenePreview(topic:topic,page:word.page)));
}
