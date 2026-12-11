import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import 'kitchen_world.dart';
import 'mesh_world.dart';
import 'world_registry.dart';
import 'mesh_object.dart';
export 'world_registry.dart';

/// The new world route is independent of legacy flat art and graded quizzes.
/// All discovery and sound-based recall here are deliberately unscored.
class MeshWorldScreen extends StatefulWidget{
 final Topic topic;
 final Word? initialWord;
 const MeshWorldScreen({super.key,required this.topic,this.initialWord});
 @override State<MeshWorldScreen> createState()=>_MeshWorldScreenState();
}
class KitchenWorldScreen extends MeshWorldScreen{
 const KitchenWorldScreen({super.key,required super.topic,super.initialWord});
}
class _MeshWorldScreenState extends State<MeshWorldScreen>{
 late final MeshWorld? mesh;
 bool get collection=>mesh==null;
 late final Set<String> visibleIds;
 late final Speaker speaker;
 late final Map<String,Word> words;
 final discovered=<String>{};
 final transform=TransformationController();
 Word? selected;
 List<Word> recall=const [];
 int round=0,ticket=0;
 bool reveal=false,voiceError=false,correct=false,finished=false;
 String? feedback;
 bool get recalling=>recall.isNotEmpty&&!finished;
 Word? get target=>recalling?recall[round]:null;
 @override void initState(){
   super.initState();speaker=context.read<Speaker>();mesh=meshForTopic(widget.topic.id);
   words={for(final w in widget.topic.words)w.id:w};
   visibleIds=mesh?.visibleIds??words.values.where(hasMeshObject).map((w)=>w.id).toSet();
   final initial=widget.initialWord;
   if(initial!=null&&words.containsKey(initial.id)){
     WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)_choose(initial.id);});
   }
 }
 @override void dispose(){ticket++;transform.dispose();unawaited(speaker.stop());super.dispose();}
 Future<void> _say(Word w,{bool slow=false})async{
   final current=++ticket;
   if(voiceError)setState(()=>voiceError=false);
   await speaker.say(w.speech,slow:slow);
   if(!mounted||current!=ticket)return;
   if(!speaker.available)setState(()=>voiceError=true);
 }
 void _choose(String id){
   final w=words[id];if(w==null||finished)return;
   if(recalling){
     if(correct)return;
     final hit=target?.id==id;
     setState((){selected=w;correct=hit;feedback=hit?'You found it!':'Try another object.';});
     if(hit){speaker.good();}else{speaker.bad();}
     return;
   }
   // A tap is an explicit pronunciation request. No competing click cue.
   setState((){selected=w;reveal=false;feedback=null;if(visibleIds.contains(id))discovered.add(id);});
   context.read<ProgressStore>().markSeen(w);
   speaker.tap();
   unawaited(_say(w));
 }
 void _beginRecall(){
   if(discovered.length<2)return;
   final pool=discovered.map((id)=>words[id]!).take(5).toList()..shuffle();
   setState((){recall=pool;round=0;selected=null;reveal=false;correct=false;finished=false;feedback=null;});
   unawaited(_say(pool.first));
 }
 void _next(){
   if(!correct)return;
   if(round+1==recall.length){
     setState((){finished=true;selected=null;feedback=null;});
     speaker.celebrate();return;
   }
   setState((){round++;selected=null;reveal=false;correct=false;feedback=null;});
   unawaited(_say(recall[round]));
 }
 void _explore(){
   ticket++;unawaited(speaker.stop());
   setState((){recall=const [];round=0;selected=null;reveal=false;correct=false;finished=false;feedback=null;voiceError=false;});
 }
 Future<void> _objectList()async{
   // Accessible alternative is opt-in and only available in discovery.
   final id=await showModalBottomSheet<String>(context:context,builder:(sheet)=>SafeArea(child:Column(children:[
     Padding(padding:const EdgeInsets.all(16),child:Text('All vocabulary · ${widget.topic.title}')),
     Expanded(child:ListView(children:[for(final w in words.values)
       ListTile(title:Text(w.display),subtitle:visibleIds.contains(w.id)?null:const Text('Audio and text · model not ready'),leading:const Icon(Icons.volume_up_outlined),
         onTap:()=>Navigator.pop(sheet,w.id))])),
   ])));
   if(mounted&&id!=null)_choose(id);
 }
 Widget _collection(){
   final items=words.values.where((w)=>visibleIds.contains(w.id)).toList();
   return GridView.builder(padding:const EdgeInsets.all(8),
     gridDelegate:const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:150,mainAxisSpacing:8,crossAxisSpacing:8),
     itemCount:items.length,itemBuilder:(context,index){
       final w=items[index],active=selected?.id==items[index].id,scheme=Theme.of(context).colorScheme;
       return Semantics(button:true,label:recalling?'Object ${index+1}':w.display,
         child:Material(color:scheme.surfaceContainerLow,borderRadius:BorderRadius.circular(16),clipBehavior:Clip.antiAlias,
           child:InkWell(key:ValueKey('model:${w.id}'),onTap:()=>_choose(w.id),enableFeedback:false,
             child:AnimatedContainer(duration:reduceMotion(context)?Duration.zero:const Duration(milliseconds:180),
               decoration:BoxDecoration(border:Border.all(color:active?scheme.primary:scheme.outlineVariant,width:active?3:1),borderRadius:BorderRadius.circular(16)),
               child:MeshObjectPreview(word:w)))));
     });
 }
 Widget _scene()=>ClipRRect(
   borderRadius:BorderRadius.circular(20),
   child:ColoredBox(
     color:const Color(0xffeaf1f3),
     child:InteractiveViewer(
       transformationController:transform,minScale:1,maxScale:4,
       child:Center(
         child:AspectRatio(
           aspectRatio:MeshWorld.canvasSize.width/MeshWorld.canvasSize.height,
           child:LayoutBuilder(builder:(context,box){
             return Semantics(
               label:'Interactive 3D ${widget.topic.title}',
               child:GestureDetector(
                 key:ValueKey(widget.topic.id==kitchenTopicId?'kitchen-mesh':'${widget.topic.id}-mesh'),
                 behavior:HitTestBehavior.opaque,
                 onTapUp:(details){
                   final p=Offset(details.localPosition.dx/box.maxWidth*MeshWorld.canvasSize.width,
                     details.localPosition.dy/box.maxHeight*MeshWorld.canvasSize.height);
                   final id=mesh!.pick(p);
                   if(id!=null)_choose(id);
                 },
                 child:TweenAnimationBuilder<double>(
                   key:ValueKey(selected?.id),
                   tween:Tween(begin:0.0,end:1.0),
                   duration:reduceMotion(context)?Duration.zero:const Duration(milliseconds:320),
                   builder:(context,v,_)=>RepaintBoundary(
                     child:CustomPaint(
                       painter:WorldMeshPainter(mesh!,selected:selected?.id,pulse:v),
                       child:const SizedBox.expand(),
                     ),
                   ),
                 ),
               ),
             );
           }),
         ),
       ),
     ),
   ),
 );
 @override Widget build(BuildContext context){
   final scheme=Theme.of(context).colorScheme,theme=Theme.of(context);
   final cue=target??selected;
   final total=words.keys.where(visibleIds.contains).length;
   return Scaffold(appBar:AppBar(title:Text(widget.topic.title),
      actions:[if(!recalling&&!finished&&selected!=null&&hasMeshObject(selected!))IconButton(tooltip:'Inspect 3D object',onPressed:()=>unawaited(inspectMeshObject(context,selected!)),icon:const Icon(Icons.threed_rotation_rounded)),if(!recalling&&!finished)IconButton(tooltip:'All vocabulary',onPressed:()=>unawaited(_objectList()),icon:const Icon(Icons.accessibility_new_rounded))]),
     body:SafeArea(child:Column(children:[
       Padding(padding:const EdgeInsets.fromLTRB(18,4,18,8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
         Row(children:[Expanded(child:Text(finished?'Well explored!':recalling?'Find by sound':'Discover by touch',
           style:theme.textTheme.titleLarge)),Text(recalling?'${round+1}/${recall.length}':'${discovered.length}/${total}',
           style:TextStyle(color:scheme.primary,fontWeight:FontWeight.w700))]),
         const SizedBox(height:7),
         MotionProgress(value:recalling?(round+(correct?1:0))/recall.length:total==0?0:discovered.length/total,minHeight:6),
         const SizedBox(height:6),
         Text(finished?'You practiced recognizing objects from their names.':recalling?'Listen, then tap the matching object.':collection?'Tap a model to hear its name.':'Tap an object to hear its name. Pinch to look closer.',style:TextStyle(color:context.subtle)),
       ])),
       Expanded(
         child: Padding(
           padding: const EdgeInsets.symmetric(horizontal:10),
           child: Stack(children:[
             Positioned.fill(child:collection?_collection():_scene()),
             if(!collection)Positioned(right:8,top:8,child:IconButton.filledTonal(
               tooltip:'Reset zoom',onPressed:()=>transform.value=Matrix4.identity(),
               icon:const Icon(Icons.center_focus_strong_rounded))),
           ]),
         ),
       ),
       Padding(padding:const EdgeInsets.fromLTRB(18,10,18,12),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
         if(finished)...[
           Text('Sound recall complete',style:theme.textTheme.titleLarge),
           const SizedBox(height:4),Text('You recognized ${recall.length} objects. This exploration does not award XP.',style:TextStyle(color:context.subtle)),
           const SizedBox(height:10),PxButton(label:'Explore again',icon:Icons.explore_outlined,onTap:_explore),
         ]else...[
           if(cue!=null)...[
             if(!visibleIds.contains(cue.id))const Text('This component is not visible in the current 3D world. Audio and text only.'),
             Text(reveal?cue.display:recalling?'Listen to the clue':'What is this object?',style:theme.textTheme.titleLarge),
             const SizedBox(height:4),
             Wrap(spacing:8,runSpacing:2,children:[
               FilledButton.tonalIcon(onPressed:()=>unawaited(_say(cue)),style:FilledButton.styleFrom(enableFeedback:false),icon:const Icon(Icons.volume_up_rounded),label:const Text('Listen')),
               OutlinedButton(onPressed:()=>unawaited(_say(cue,slow:true)),style:OutlinedButton.styleFrom(enableFeedback:false),child:const Text('Slow')),
               TextButton(onPressed:()=>setState(()=>reveal=!reveal),child:Text(reveal?'Hide word':'Show word')),
             ]),
             if(voiceError)Text('Voice unavailable. Show the word or retry listening.',style:TextStyle(color:context.subtle)),
           ]else Text(collection?'Choose any model to begin.':'Choose any object in the room to begin.'),
           if(feedback!=null)Semantics(liveRegion:true,child:Text(feedback!,style:TextStyle(fontWeight:FontWeight.w700,color:correct?scheme.primary:scheme.onSurface))),
           const SizedBox(height:8),
           if(recalling)...[
             if(correct)PxButton(label:'Continue',icon:Icons.arrow_forward_rounded,onTap:_next),
             TextButton(onPressed:_explore,child:const Text('Back to exploration')),
           ]else PxButton(label:'Find by sound',icon:Icons.hearing_rounded,onTap:discovered.length>=2?_beginRecall:null),
         ],
       ])),
     ])));
 }
}

/// A quiet thumbnail reuses the exact same 3D geometry, never the old drawing.
class MeshWorldPreview extends StatelessWidget{
 final MeshWorld mesh;
 const MeshWorldPreview({super.key,required this.mesh});
 @override Widget build(BuildContext context)=>ColoredBox(color:const Color(0xffeaf1f3),child:Center(
   child:AspectRatio(aspectRatio:MeshWorld.canvasSize.width/MeshWorld.canvasSize.height,
     child:RepaintBoundary(child:CustomPaint(painter:WorldMeshPainter(mesh),child:const SizedBox.expand())))));
}

class KitchenWorldPreview extends StatelessWidget{
 const KitchenWorldPreview({super.key});
 @override Widget build(BuildContext context)=>MeshWorldPreview(mesh:kitchenWorld);
}
