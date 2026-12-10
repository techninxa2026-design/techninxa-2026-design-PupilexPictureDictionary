import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import '../core/progress_store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Immutable snapshot; rendering results never awards XP or mutates progress.
class SessionSummary{
  final int planned,attempted,correct,skipped,recovered,xp,elapsedSeconds;
  final bool timedOut,saveFailed;
  final List<BadgeDef> badges;
  SessionSummary({required this.planned,required this.attempted,required this.correct,
    required this.skipped,required this.recovered,required this.xp,required this.elapsedSeconds,
    this.timedOut=false,this.saveFailed=false,List<BadgeDef> badges=const []})
    :badges=List.unmodifiable(badges);
  int get wrong=>attempted-correct;
  int get remaining=>(planned-attempted-skipped).clamp(0,planned).toInt();
  double get accuracy=>attempted==0?0:correct/attempted;
  int get stars=>attempted==0?0:correct==planned?3:accuracy>=.7?2:1;
  bool get perfect=>planned>0&&correct==planned;
}
class ResultScreen extends StatefulWidget{
  final SessionSummary summary;
  final VoidCallback onAgain,onDone;
  const ResultScreen({super.key,required this.summary,required this.onAgain,required this.onDone});
  @override State<ResultScreen> createState()=>_ResultScreenState();
}
class _ResultScreenState extends State<ResultScreen>{
  late final ConfettiController _confetti=ConfettiController(duration:const Duration(milliseconds:1800));
  bool _celebrated=false;
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    if(!_celebrated){
      _celebrated=true;
      if(widget.summary.perfect&&!reduceMotion(context)){
        WidgetsBinding.instance.addPostFrameCallback((_){if(mounted)_confetti.play();});
      }
    }
    if(reduceMotion(context))_confetti.stop();
  }
  @override void dispose(){_confetti.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final s=widget.summary,reduce=reduceMotion(context);
    final heading=s.attempted==0?'No graded answers yet':s.perfect?'Amazing work!':s.timedOut?'Time is up!':'Great practice!';
    return Scaffold(
      appBar:AppBar(automaticallyImplyLeading:false,title:const Text('Session results')),
      body:SafeArea(child:Stack(children:[
        ListView(padding:const EdgeInsets.all(20),children:[
          const SizedBox(height:8),
          Semantics(label:'${s.stars} out of 3 stars',child:ExcludeSemantics(child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
            for(var i=0;i<3;i++)Padding(padding:const EdgeInsets.symmetric(horizontal:6),child:TweenAnimationBuilder<double>(
              tween:Tween(begin:reduce?1:0,end:1),duration:reduce?Duration.zero:Duration(milliseconds:300+i*100),
              curve:Curves.easeOutBack,builder:(context,value,child)=>Transform.scale(scale:value,child:child),
              child:Icon(i<s.stars?Icons.star_rounded:Icons.star_outline_rounded,color:i<s.stars?PX.sun:Theme.of(context).colorScheme.outline,size:64)))
          ]))),
          const SizedBox(height:20),Text(heading,textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height:8),Text(s.attempted==0?'Try a mode with available learning resources.':
            s.perfect?'You remembered every word on your first try.':'Every attempt helps build your vocabulary.',
            textAlign:TextAlign.center),
          const SizedBox(height:20),
          PxCard(gradient:PX.hero,child:Column(children:[
            const Text('EXPERIENCE EARNED',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.w800,letterSpacing:1)),
            const SizedBox(height:8),
            TweenAnimationBuilder<int>(tween:IntTween(begin:reduce?s.xp:0,end:s.xp),
              duration:reduce?Duration.zero:const Duration(milliseconds:600),
              builder:(context,value,_)=>Text('+$value XP',style:const TextStyle(fontSize:38,color:Colors.white,fontWeight:FontWeight.w900))),
          ])),
          const SizedBox(height:14),
          Wrap(spacing:8,runSpacing:8,alignment:WrapAlignment.center,children:[
            StatPill(emoji:'🎯',text:'${(s.accuracy*100).round()}% accuracy',color:PX.accent),
            StatPill(emoji:'✅',text:'${s.correct}/${s.attempted} correct',color:PX.good),
            StatPill(emoji:'⏱️',text:'${s.elapsedSeconds}s',color:PX.sun)
          ]),
          const SizedBox(height:14),
          PxCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Session breakdown',style:Theme.of(context).textTheme.titleLarge),
            const SizedBox(height:10),
            _line('First-attempt mistakes',s.wrong),
            _line('Words recovered on retry',s.recovered),
            _line('Resource skips (ungraded)',s.skipped),
            _line('Unanswered questions',s.remaining),
            if(s.timedOut)const Padding(padding:EdgeInsets.only(top:8),child:Text('Time limit reached. Earned progress is kept.'))
          ])),
          if(s.badges.isNotEmpty)...[
            const SectionTitle('New achievements'),
            for(final b in s.badges)Padding(padding:const EdgeInsets.only(bottom:8),child:PxCard(child:ListTile(
              contentPadding:EdgeInsets.zero,leading:Text(b.emoji,style:const TextStyle(fontSize:30)),
              title:Text(b.title,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(b.desc))))
          ],
          if(s.saveFailed)const Padding(padding:EdgeInsets.only(top:12),child:Text('Progress could not be confirmed saved. Check device storage.')),
          const SizedBox(height:20),
          PxButton(label:'Practice again',icon:Icons.replay_rounded,onTap:widget.onAgain),
          const SizedBox(height:8),PxButton(label:'Done',outlined:true,onTap:widget.onDone),
        ]),
        if(!reduce)Align(alignment:Alignment.topCenter,child:IgnorePointer(child:ConfettiWidget(
          confettiController:_confetti,blastDirectionality:BlastDirectionality.explosive,
          numberOfParticles:18,emissionFrequency:.04,gravity:.15,shouldLoop:false)))
      ])));
  }
  Widget _line(String label,int value)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),
    child:Row(children:[Expanded(child:Text(label)),Text('$value',style:const TextStyle(fontWeight:FontWeight.w800))]));
}
