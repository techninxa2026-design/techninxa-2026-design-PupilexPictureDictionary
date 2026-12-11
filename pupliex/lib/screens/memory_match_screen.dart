import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';
import '../widgets/pip_mascot.dart';
import '../theme/px_text.dart';
import '../widgets/picture_crop.dart';
import '../illustrations/vector_art.dart';
import '../worlds/mesh_object.dart';
import 'flashcards_screen.dart';
import 'result_screen.dart';

class MatchTile{
  final Word word;final bool picture;
  const MatchTile(this.word,this.picture);
  bool matches(MatchTile other)=>word.id==other.word.id&&picture!=other.picture;
}
List<MatchTile> memoryDeck(Iterable<Word> words,Set<String> approved,{Random? random,bool meshOnly=false}){
  final rng=random??Random();
  final chosen=distinctPracticeWords(words.where((w)=>(meshOnly?hasMeshObject(w):w.hasPic||hasVectorArt(w))&&approved.contains(w.id)),limit:6,random:rng);
  if(chosen.length!=6)return [];
  return [for(final w in chosen)...[MatchTile(w,true),MatchTile(w,false)]]..shuffle(rng);
}
class MemoryMatchScreen extends StatefulWidget{
  final List<Word> words;final Set<String> approved;final bool meshOnly;
  const MemoryMatchScreen({super.key,required this.words,required this.approved,this.meshOnly=false});
  @override State<MemoryMatchScreen> createState()=>_MemoryMatchScreenState();
}
class _MemoryMatchScreenState extends State<MemoryMatchScreen>{
  late final ProgressStore store;
  late final Repository repo;
  late List<MatchTile> deck;
  final matched=<int>{},loaded=<int,bool>{};
  final Stopwatch watch=Stopwatch();
  Timer? flipTimer,tick;
  int? first,second;
  int moves=0,xp=0,round=0;
  bool finishing=false;
  SessionSummary? summary;
  @override void initState(){super.initState();store=context.read<ProgressStore>();repo=context.read<Repository>();_reset();}
  void _reset(){
    flipTimer?.cancel();tick?.cancel();watch..stop()..reset();
    deck=memoryDeck(widget.words,widget.approved,meshOnly:widget.meshOnly);matched.clear();loaded.clear();first=null;second=null;
    moves=0;xp=0;round++;finishing=false;summary=null;
    if(deck.isNotEmpty)tick=Timer.periodic(const Duration(seconds:1),(_){if(mounted&&!finishing&&watch.isRunning)setState((){});});
  }
  bool get ready=>deck.isNotEmpty&&deck.asMap().entries.where((e)=>e.value.picture).every((e)=>loaded[e.key]==true);
  bool get failed=>loaded.values.contains(false);
  void _decoded(int i,bool ok,int generation){
    if(!mounted||round!=generation||loaded[i]==ok)return;
    setState(()=>loaded[i]=ok);
  }
  void _pick(int i){
    if(!ready||failed||finishing||matched.contains(i)||first==i||second!=null)return;
    if(!watch.isRunning)watch.start();
    if(first==null){setState(()=>first=i);return;}
    final a=first!;
    setState((){second=i;moves++;});
    if(deck[a].matches(deck[i])){
      if(store.haptics)unawaited(HapticFeedback.mediumImpact().catchError((Object _){}));
      matched.addAll([a,i]);xp+=10;store.recordAnswer(deck[i].word,true,mode:'memory',earnedXp:10);
      setState((){first=null;second=null;});
      if(matched.length==deck.length)unawaited(_finish());
    }else{
      flipTimer=Timer(const Duration(milliseconds:750),(){if(mounted)setState((){first=null;second=null;});});
    }
  }
  Future<void> _finish()async{
    if(finishing)return;
    setState(()=>finishing=true);watch.stop();tick?.cancel();flipTimer?.cancel();
    // Matching is recognition, not an independent first-attempt recall test.
    store.finishSession(perfect:false,memoryWin:true);
    final badges=store.checkBadges(repo:repo);await store.flush();
    if(!mounted)return;
    setState(()=>summary=SessionSummary(planned:6,attempted:6,correct:6,skipped:0,recovered:0,xp:xp,
      elapsedSeconds:watch.elapsed.inSeconds,badges:badges,saveFailed:store.saveError!=null));
  }
  @override void dispose(){flipTimer?.cancel();tick?.cancel();watch.stop();unawaited(store.flush());super.dispose();}
  @override Widget build(BuildContext context){
    if(summary!=null)return Scaffold(appBar:AppBar(title:const Text('Memory match results')),body:SafeArea(child:ListView(
      padding:const EdgeInsets.all(PxTokens.s20),children:[
        const Center(child:PipMascot(mood:PipMood.cheer,size:100,animate:false)),
        Text('All six pairs matched!',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height:PxTokens.s16),PxCard(gradient:PX.hero,child:Text('+$xp XP',textAlign:TextAlign.center,style:PxText.numeral.copyWith(color:Colors.white))),
        const SizedBox(height:PxTokens.s12),Wrap(spacing:8,children:[StatPill(emoji:'🎯',text:'$moves moves'),StatPill(emoji:'⏱️',text:'${watch.elapsed.inSeconds}s')]),
        for(final b in summary!.badges)ListTile(leading:Text(b.emoji),title:Text(b.title),subtitle:Text(b.desc)),
        if(summary!.saveFailed)const Text('Progress could not be confirmed saved.'),
        const SizedBox(height:PxTokens.s20),PxButton(label:'Play again',outlined:true,onTap:()=>setState(_reset)),
        const SizedBox(height:PxTokens.s8),PxButton(label:'Done',onTap:()=>Navigator.pop(context))
      ])));
    return Scaffold(appBar:AppBar(title:const Text('Memory match')),body:SafeArea(child:deck.isEmpty?
      const Center(child:EmptyState(emoji:'🧩',title:'Six reviewed pictures required',message:'Choose a topic with six distinct approved images.')):
      ListView(padding:const EdgeInsets.all(PxTokens.s16),children:[
        Wrap(spacing:8,runSpacing:8,children:[StatPill(emoji:'🎯',text:'$moves moves'),StatPill(emoji:'⏱️',text:'${watch.elapsed.inSeconds}s'),
          StatPill(emoji:'🧩',text:'${matched.length~/2}/6')]),
        const SizedBox(height:PxTokens.s12),
        if(failed)const Text('An illustration failed to load. Leave this round and check the resource pack.')
        else if(!ready)const Text('Loading the six reviewed illustrations…')
        else const Text('Turn over two cards to match a picture with its word.'),
        const SizedBox(height:PxTokens.s12),
        LayoutBuilder(builder:(context,c){
          final cols=c.maxWidth>=540?4:3;
          return GridView.count(crossAxisCount:cols,shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
            crossAxisSpacing:8,mainAxisSpacing:8,childAspectRatio:.8,children:[
              for(var i=0;i<deck.length;i++)_tile(i)
            ]);
        }),
        if(finishing)const Center(child:CircularProgressIndicator())
      ])));
  }
  Widget _tile(int i){
    final t=deck[i],face=first==i||second==i||matched.contains(i),generation=round;
    return TweenAnimationBuilder<double>(tween:Tween(begin:0,end:matched.contains(i)?1:0),duration:MotionPrefs.movement(context,MotionPrefs.memoryMatch),
      builder:(context,v,child){
        final pulse=reduceMotion(context)?0.0:sin(pi*v)*.32;
        return Stack(fit:StackFit.expand,children:[child!,if(pulse>0)Positioned.fill(child:IgnorePointer(child:DecoratedBox(decoration:BoxDecoration(color:PxTokens.correct.withValues(alpha:pulse),borderRadius:BorderRadius.circular(PxTokens.md),border:Border.all(color:PxTokens.correct,width:3*pulse/.32)))))]);
      },child:BouncyTap(onTap:ready&&!failed&&!finishing&&!matched.contains(i)&&second==null?()=>_pick(i):null,
      semanticLabel:face?(t.picture?'Revealed picture':'Word ${t.word.text}'):'Hidden card ${i+1}',
      child:TweenAnimationBuilder<double>(key:ValueKey((round,i)),tween:Tween(begin:0,end:face?1:0),
        duration:reduceMotion(context)?Duration.zero:const Duration(milliseconds:360),builder:(context,v,_){
          final show=v>=.5;
          return AnimatedOpacity(opacity:matched.contains(i)&&v>=1 ? .50:1,duration:MotionPrefs.fade(context,MotionPrefs.memoryMatch),child:Transform(alignment:Alignment.center,transform:Matrix4.identity()..setEntry(3,2,.0012)..rotateY(pi*v),
            child:Transform(alignment:Alignment.center,transform:Matrix4.identity()..rotateY(show?pi:0),
              child:ClipRRect(borderRadius:BorderRadius.circular(14),child:Stack(fit:StackFit.expand,children:[
                // Keep the image mounted and decode it even while hidden.
                if(t.picture)PictureCrop(key:ValueKey((round,i,'picture')),topic:repo.topicOfWord(t.word),word:t.word,aspect: .8,radius:14,meshOnly:widget.meshOnly,
                  onReady:(ok)=>_decoded(i,ok,generation))
                else ExcludeSemantics(excluding:!show,child:ColoredBox(color:context.cardColor,child:Center(child:Padding(padding:const EdgeInsets.all(6),
                  child:Text(t.word.display,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w800)))))),
                if(!show)const DecoratedBox(decoration:BoxDecoration(gradient:PxTokens.indigoGradient),child:Center(child:PipMascot(size:48,animate:false))),
                if(show&&matched.contains(i))Align(alignment:Alignment.topRight,child:Container(
                  padding:const EdgeInsets.all(3),decoration:const BoxDecoration(color:PX.good,shape:BoxShape.circle),child:const Icon(Icons.check,color:Colors.white,size:18)))
              ])))));
        })));
  }
}
