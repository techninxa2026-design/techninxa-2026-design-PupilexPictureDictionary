import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../widgets/common.dart';
import 'flashcards_screen.dart';
import 'result_screen.dart';

String speechText(String text)=>normalizedText(text).replaceAll(RegExp(r"[^a-z0-9 ]"),'').replaceAll(RegExp(r'\s+'),' ').trim();
double speechSimilarity(String expected,String recognized){
  final a=speechText(expected),b=speechText(recognized);
  if(a.isEmpty||b.isEmpty)return 0;
  var previous=List<int>.generate(b.length+1,(i)=>i);
  for(var i=1;i<=a.length;i++){
    final next=List<int>.filled(b.length+1,0);next[0]=i;
    for(var j=1;j<=b.length;j++){
      next[j]=math.min(math.min(next[j-1]+1,previous[j]+1),previous[j-1]+(a[i-1]==b[j-1]?0:1));
    }
    previous=next;
  }
  return 1-previous.last/math.max(a.length,b.length);
}
bool speechPasses(String expected,String recognized)=>speechSimilarity(expected,recognized)>=.8;

/// The plugin is a singleton. Its initialize callbacks are installed once and
/// routed to the active screen, avoiding a disposed State callback on replay.
class _SpeechBridge{
  static final speech=stt.SpeechToText();
  static void Function(String)? error;
  static Future<bool> initialize()=>speech.initialize(onError:(e)=>error?.call(e.errorMsg));
}
class SpeakScreen extends StatefulWidget{
  final List<Word> words;
  const SpeakScreen({super.key,required this.words});
  @override State<SpeakScreen> createState()=>_SpeakScreenState();
}
class _SpeakScreenState extends State<SpeakScreen> with WidgetsBindingObserver{
  late final ProgressStore store;
  late final Repository repo;
  late final Speaker speaker;
  late List<Word> deck;
  final missed=<Word>[];
  final Stopwatch watch=Stopwatch();
  Timer? timeout;
  int index=0,initial=0,attempted=0,correct=0,recovered=0,skipped=0,xp=0,combo=0,round=0,ticket=0;
  bool busy=false,listening=false,finishing=false;
  bool? feedback;
  String transcript='',notice='';
  double? similarity;
  SessionSummary? summary;
  Word get word=>deck[index];
  bool get retry=>index>=initial;
  @override void initState(){
    super.initState();store=context.read<ProgressStore>();repo=context.read<Repository>();speaker=context.read<Speaker>();WidgetsBinding.instance.addObserver(this);_SpeechBridge.error=_error;_reset();
  }
  void _reset(){
    deck=distinctPracticeWords(widget.words.where((w)=>RegExp(r"^[a-zA-Z]+(?:[ '-][a-zA-Z]+)*$").hasMatch(w.text.trim())),limit:10);
    initial=deck.length;index=0;attempted=0;correct=0;recovered=0;skipped=0;xp=0;combo=0;missed.clear();
    round++;feedback=null;similarity=null;transcript='';notice='';busy=false;listening=false;finishing=false;summary=null;
    watch..stop()..reset()..start();
  }
  void _error(String message){
    if(!mounted||(!busy&&!listening)||finishing)return;
    timeout?.cancel();ticket++;
    setState((){busy=false;listening=false;notice='On-device English recognition is unavailable or no speech was detected. Try again or skip.';});
    unawaited(_SpeechBridge.speech.cancel().then<void>((_){}).catchError((Object _){}));
  }
  Future<void> _start()async{
    if(busy||listening||feedback!=null||finishing)return;
    setState((){busy=true;notice='';transcript='';similarity=null;});
    final t=++ticket;
    try{
      await speaker.stop();
      final ok=await _SpeechBridge.initialize().timeout(const Duration(seconds:15));
      if(!mounted||ticket!=t)return;
      if(!ok){_error('unavailable');return;}
      final locales=await _SpeechBridge.speech.locales().timeout(const Duration(seconds:5));
      if(!mounted||ticket!=t)return;
      final english=locales.where((l)=>l.localeId.toLowerCase().startsWith('en')).toList();
      if(english.isEmpty){_error('English unavailable');return;}
      final locale=english.firstWhere((l)=>l.localeId.replaceAll('-','_').toLowerCase()=='en_us',orElse:()=>english.first);
      setState((){busy=false;listening=true;});
      timeout=Timer(const Duration(seconds:12),(){if(mounted&&ticket==t)_error('timeout');});
      await _SpeechBridge.speech.listen(listenOptions:stt.SpeechListenOptions(
        localeId:locale.localeId,listenFor:const Duration(seconds:8),pauseFor:const Duration(seconds:3),
        onDevice:true,partialResults:true,cancelOnError:true),
        onResult:(res){
          if(!mounted||ticket!=t||!listening)return;
          setState(()=>transcript=res.recognizedWords);
          if(res.finalResult){
            timeout?.cancel();ticket++;
            setState(()=>listening=false);
            if(speechText(transcript).isEmpty){setState(()=>notice='Nothing recognized. Try again or skip.');return;}
            _grade(transcript);
          }
        });
    }catch(_){if(mounted&&ticket==t)_error('failed');}
  }
  void _grade(String text){
    if(feedback!=null||finishing)return;
    final score=speechSimilarity(word.text,text),ok=score>=.8;
    setState((){similarity=score;feedback=ok;});
    if(!retry){
      attempted++;
      if(ok){correct++;combo++;final gain=10+(combo%3==0?5:0);xp+=gain;store.recordAnswer(word,true,mode:'speak',earnedXp:gain);}
      else{combo=0;missed.add(word);store.recordAnswer(word,false,mode:'speak');}
    }else if(ok){recovered++;}
  }
  Future<void> _cancel()async{
    timeout?.cancel();ticket++;
    if(mounted)setState((){busy=false;listening=false;});
    try{await _SpeechBridge.speech.cancel();}catch(_){}
  }
  Future<void> _advance({bool skip=false})async{
    if(finishing||busy||listening||(!skip&&feedback==null))return;
    if(skip&&feedback!=null)return;
    if(skip&&!retry){skipped++;combo=0;}
    if(index+1==initial)deck.addAll(missed);
    if(index+1>=deck.length){
      setState(()=>finishing=true);watch.stop();await _cancel();
      final perfect=correct==initial&&skipped==0,bonus=perfect&&initial>=5?20:0;
      xp+=bonus;
      if(attempted>0)store.finishSession(perfect:perfect,bonusXp:bonus);
      final badges=store.checkBadges(repo:repo);
      await store.flush();if(!mounted)return;
      setState(()=>summary=SessionSummary(planned:initial,attempted:attempted,correct:correct,skipped:skipped,
        recovered:recovered,xp:xp,elapsedSeconds:watch.elapsed.inSeconds,badges:badges,saveFailed:store.saveError!=null));
      return;
    }
    setState((){index++;feedback=null;similarity=null;transcript='';notice='';});
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if((state==AppLifecycleState.paused||state==AppLifecycleState.detached||state==AppLifecycleState.hidden)&&(listening||busy))unawaited(_cancel());
  }
  @override void dispose(){
    WidgetsBinding.instance.removeObserver(this);timeout?.cancel();ticket++;watch.stop();_SpeechBridge.error=null;
    unawaited(_SpeechBridge.speech.cancel().then<void>((_){}).catchError((Object _){}));
    unawaited(speaker.stop());unawaited(store.flush());super.dispose();
  }
  @override Widget build(BuildContext context){
    if(summary!=null)return ResultScreen(key:ValueKey(round),summary:summary!,onAgain:()=>setState(_reset),onDone:()=>Navigator.pop(context));
    if(deck.isEmpty)return Scaffold(appBar:AppBar(title:const Text('Speak it')),body:const Center(child:EmptyState(
      emoji:'🎙️',title:'No eligible words',message:'Choose a different topic.')));
    return Scaffold(appBar:AppBar(title:const Text('Speak it')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
      Wrap(spacing:8,children:[StatPill(emoji:'🎙️',text:retry?'Mistake review':'${index+1}/$initial'),StatPill(emoji:'⚡',text:'$xp XP')]),
      const SizedBox(height:12),const Text('Say the displayed English word. The check compares recognized text, not pronunciation quality.'),
      const SizedBox(height:16),PxCard(child:Column(children:[
        Text(word.display,textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height:10),
        OutlinedButton.icon(onPressed:busy||listening?null:()=>unawaited(speaker.say(word.speech)),icon:const Icon(Icons.volume_up),label:const Text('Listen to example')),
        const SizedBox(height:12),
        IconButton.filled(tooltip:listening?'Stop listening':'Start microphone',style:IconButton.styleFrom(minimumSize:const Size.square(76)),
          onPressed:busy||feedback!=null||finishing?null:listening?()=>unawaited(_cancel()):()=>unawaited(_start()),
          icon:Icon(listening?Icons.stop_rounded:Icons.mic_rounded,size:36)),
        const SizedBox(height:8),Text(busy?'Preparing microphone…':listening?'Listening on device…':'Tap the microphone'),
        if(transcript.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text('Recognized: $transcript',textAlign:TextAlign.center)),
        if(notice.isNotEmpty)Padding(padding:const EdgeInsets.only(top:10),child:Text(notice,textAlign:TextAlign.center))
      ])),
      if(feedback!=null)...[
        const SizedBox(height:12),Text(feedback!?'Text match accepted':'Text match below 80%',style:Theme.of(context).textTheme.titleLarge),
        Text('Similarity: ${(similarity!*100).round()}%'),
        const SizedBox(height:12),PxButton(label:'Continue',onTap:finishing?null:()=>unawaited(_advance()))
      ]else...[
        const SizedBox(height:16),PxButton(label:'Skip without penalty',outlined:true,onTap:busy||listening||finishing?null:()=>unawaited(_advance(skip:true)))
      ],
      if(finishing)const Center(child:CircularProgressIndicator()),
      const SizedBox(height:12),const Text('Microphone access and installed offline English recognition are required. No recording is stored by Pupilex.',style:TextStyle(fontSize:12))
    ])));
  }
}
