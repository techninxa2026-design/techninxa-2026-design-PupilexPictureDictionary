import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../theme/motion_prefs.dart';
import '../../theme/haptic_prefs.dart';
import '../data/models.dart';
import '../multilingual/course_engine.dart';
import '../multilingual/course_result_celebration.dart';
import '../multilingual/course_speech.dart';
import '../multilingual/language_rules.dart';
import '../multilingual/tts_locale_voice.dart';
import 'guided_learning.dart';

String guidedFocusTitle(BuildContext context,GuidedFocusMode mode)=>uiText(context,switch(mode) {
  GuidedFocusMode.listening=>'Listen & pick',
  GuidedFocusMode.typing=>'Type it',
  GuidedFocusMode.tiles=>'Letter tiles',
  GuidedFocusMode.mixed=>'Mixed practice',
});

/// The course curriculum is a recommendation, not a paywall or a mastery
/// gate. Each lesson shows demonstrated recall separately from exposure.
class GuidedPathScreen extends StatefulWidget {
  final GuidedLearning learning;
  const GuidedPathScreen({super.key,required this.learning});
  @override
  State<GuidedPathScreen> createState()=>_GuidedPathScreenState();
}

class _GuidedPathScreenState extends State<GuidedPathScreen> {
  late Future<({GuidedSession? session,Set<String> exposed,Set<String> recalled,int due})> overview=_overview();
  Future<({GuidedSession? session,Set<String> exposed,Set<String> recalled,int due})> _overview() async {
    final learning=widget.learning;
    final session=await learning.load();
    final rows=await learning.database.courseProgress(learning.profileId,learning.courseId);
    final exposed=await learning.database.guidedExposures(learning.profileId,learning.courseId);
    final planner=GuidedPlanner(learning.engine,learning.courseId);
    // Count eligible due skills, not every historical or unsupported row.
    final bySense={for(final word in planner.words) word.senseId:word};
    var due=0;
    for(final row in rows) {
      final word=bySense[row['sense_id']];
      final kinds=GuidedKind.values.where((k)=>k!=GuidedKind.teach&&k.name==row['skill']);
      if(word!=null&&kinds.isNotEmpty&&(row['due_at'] as int)<=learning.clock()&&
        planner.exercise(word,kinds.first,Random(0))!=null) {
        due++;
      }
    }
    return (session:session,exposed:exposed,
      recalled:rows.where((r)=>(r['correct'] as int)>0).map((r)=>r['sense_id'] as String).toSet(),due:due);
  }

  @override
  Widget build(BuildContext context) {
    final l=AppLocalizations.of(context);
    final learning=widget.learning;
    final lessons=learning.engine.lessons[learning.courseId]??const <CourseLesson>[];
    return Scaffold(appBar:AppBar(title:Text(l.guidedPath)),body:SafeArea(
      child:FutureBuilder(future:overview,builder:(context,snapshot) {
        if(snapshot.hasError) {
          return Center(child:TextButton(
            onPressed:()=>setState(()=>overview=_overview()),child:Text(l.retry)));
        }
        if(!snapshot.hasData) return const Center(child:CircularProgressIndicator());
        final data=snapshot.data!;
        return ListView(padding:const EdgeInsets.all(20),children:[
          Text(l.guidedDue(data.due),style:Theme.of(context).textTheme.titleMedium),
          const SizedBox(height:12),
          FilledButton.icon(
            onPressed:() async {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                builder:(_)=>GuidedLearningScreen(learning:learning)));
              if(mounted) setState(()=>overview=_overview());
            },icon:const Icon(Icons.play_arrow),
            label:Text(data.session!=null&&!data.session!.complete?l.guidedResume:l.guidedTitle)),
          const SizedBox(height:16),
          for(var i=0;i<lessons.length;i++) ...[
            Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(
              crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(l.guidedLessonNumber(i+1),style:Theme.of(context).textTheme.titleMedium),
                for(final objective in lessons[i].objectives) Text(objective),
                const SizedBox(height:8),
                LinearProgressIndicator(value:lessons[i].senseIds.where(data.recalled.contains).length/lessons[i].senseIds.length),
                Text(l.guidedLessonCounts(lessons[i].senseIds.where(data.exposed.contains).length,
                  lessons[i].senseIds.where(data.recalled.contains).length,lessons[i].senseIds.length)),
              ]))),
            const SizedBox(height:8),
          ],
        ]);
      }),
    ));
  }
}

class GuidedLearningScreen extends StatefulWidget {
  final GuidedLearning learning;
  final CourseSpeech? speechService;
  final bool startNext;
  const GuidedLearningScreen({super.key,required this.learning,this.speechService,this.startNext=false});

  @override
  State<GuidedLearningScreen> createState()=>_GuidedLearningScreenState();
}

class _GuidedLearningScreenState extends State<GuidedLearningScreen> with WidgetsBindingObserver {
  final answer=TextEditingController();
  late final CourseSpeech speech;
  GuidedSession? session;
  String? _resultSession;
  bool _celebrateResult=false;
  Future<CourseRoundDetails>? _resultDetails;
  bool busy=true, failed=false, cueReady=false, playing=false;
  int cueTicket=0;
  bool tileMode=false, productionHint=false;
  List<String> productionTiles=[];
  List<int> tileOrder=[];
  final selectedTiles=<int>[];

  void _resetProduction(GuidedSession? state) {
    tileMode=false;
    productionHint=false;
    selectedTiles.clear();
    productionTiles=[];
    tileOrder=[];
    if(state==null||state.complete||!widget.learning.taskAvailable(state.current)||state.current.kind!=GuidedKind.production) return;
    final target=widget.learning.engine.word(widget.learning.courseId,state.current.senseId).target;
    productionTiles=graphemeTiles(target.headword);
    if(productionTiles.length>40) return;
    tileOrder=List.generate(productionTiles.length,(i)=>i)..shuffle(Random.secure());
    tileMode=widget.learning.focus?.mode==GuidedFocusMode.tiles&&tileOrder.isNotEmpty;
    if(tileOrder.length>1&&tileOrder.map((i)=>productionTiles[i]).join()==productionTiles.join()) {
      final other=tileOrder.indexWhere((i)=>productionTiles[i]!=productionTiles[tileOrder.first]);
      if(other>0) {
        final first=tileOrder.first;
        tileOrder[0]=tileOrder[other];
        tileOrder[other]=first;
      }
    }
  }

  String get assembled=>selectedTiles.map((i)=>productionTiles[i]).join();

  Locale _keyboardLocale(String tag) {
    final parts=tag.split('-');
    final script=parts.skip(1).where((p)=>p.length==4).firstOrNull;
    final region=parts.skip(1).where((p)=>p.length==2||p.length==3).firstOrNull;
    return Locale.fromSubtags(languageCode:parts.first,scriptCode:script,countryCode:region);
  }

  Widget _production(GuidedSession s,Lexeme target,bool canAnswer,AppLocalizations l) {
    final rtl=localeIsRtl(target.locale)?TextDirection.rtl:TextDirection.ltr;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      if(tileOrder.isNotEmpty&&(widget.learning.focus==null||widget.learning.focus?.mode==GuidedFocusMode.mixed))
        Wrap(spacing:8,runSpacing:4,children:[
          ChoiceChip(key:const ValueKey('guided-production-type'),selected:!tileMode,label:Text(l.ui184),
            onSelected:busy?null:(_) {
              if(!tileMode) return;
              setState(() {tileMode=false;selectedTiles.clear();});
            }),
          ChoiceChip(key:const ValueKey('guided-production-tiles'),selected:tileMode,label:Text(l.ui183),
            onSelected:busy?null:(_) {
              if(tileMode) return;
              FocusScope.of(context).unfocus();
              setState(() {tileMode=true;answer.clear();});
            }),
        ]),
      const SizedBox(height:8),
      if(tileMode) ...[
        Semantics(liveRegion:true,child:Container(
          padding:const EdgeInsets.all(12),
          decoration:BoxDecoration(border:Border.all(color:Theme.of(context).colorScheme.outline),borderRadius:BorderRadius.circular(12)),
          child:Text(assembled.isEmpty?l.studyYourAnswer:assembled,textDirection:rtl,textAlign:TextAlign.center,
            style:Theme.of(context).textTheme.titleLarge),
        )),
        const SizedBox(height:8),
        Wrap(spacing:8,runSpacing:8,alignment:WrapAlignment.center,children:[
          for(final i in tileOrder)
            OutlinedButton(key:ValueKey('guided-tile:$i'),
              onPressed:!canAnswer||selectedTiles.contains(i)?null:()=>setState(()=>selectedTiles.add(i)),
              child:Text(productionTiles[i].trim().isEmpty?l.productionSpace:productionTiles[i],textDirection:rtl)),
        ]),
        Wrap(alignment:WrapAlignment.center,children:[
          TextButton.icon(key:const ValueKey('guided-tile-undo'),
            onPressed:!canAnswer||selectedTiles.isEmpty?null:()=>setState(selectedTiles.removeLast),
            icon:const Icon(Icons.undo),label:Text(l.productionUndo)),
          TextButton(key:const ValueKey('guided-tile-clear'),
            onPressed:!canAnswer||selectedTiles.isEmpty?null:()=>setState(selectedTiles.clear),
            child:Text(l.ui65)),
        ]),
      ] else
        TextField(key:const ValueKey('guided-answer'),controller:answer,enabled:!busy,
          textDirection:rtl,hintLocales:[_keyboardLocale(target.locale)],
          autocorrect:false,enableSuggestions:false,
          textInputAction:TextInputAction.done,
          decoration:InputDecoration(labelText:l.answer)),
      TextButton(key:const ValueKey('guided-production-hint'),
        onPressed:!canAnswer||productionHint||productionTiles.isEmpty?null:()=>setState(()=>productionHint=true),
        child:Text(l.productionHint)),
      if(productionHint)
        Text(productionTiles.first,key:const ValueKey('guided-production-hint-text'),textDirection:rtl,textAlign:TextAlign.center),
      ValueListenableBuilder<TextEditingValue>(valueListenable:answer,builder:(_,value,_) {
        final response=tileMode?assembled:value.text;
        final ready=canAnswer&&answerKey(response).isNotEmpty&&
          (tileMode?selectedTiles.length==productionTiles.length:value.composing.isCollapsed);
        return FilledButton(key:const ValueKey('guided-production-check'),
          onPressed:!ready?null:() {
            if(!tileMode&&!answer.value.composing.isCollapsed) return;
            FocusScope.of(context).unfocus();
            unawaited(_change(()=>widget.learning.answer(s,response)));
          },child:Text(l.checkAnswer));
      }),
    ]);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    speech=widget.speechService??CourseSpeech(TtsLocaleVoice(context.read<ProgressStore>()));
    unawaited(_load(next:widget.startNext));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if(state!=AppLifecycleState.resumed) {
      cueTicket++;
      unawaited(speech.stop());
      if(mounted) setState(()=>playing=false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    cueTicket++;
    unawaited(speech.stop());
    answer.dispose();
    super.dispose();
  }

  Future<CourseRoundDetails> _detailsFor(String sessionId) {
    final learning=widget.learning;
    return CourseRoundDetails.observe(CourseRoundDetails.load(learning.database,learning.engine,
      learning.profileId,learning.courseId,sessionId,now:DateTime.fromMillisecondsSinceEpoch(learning.clock())));
  }

  void _apply(GuidedSession? state) {
    cueTicket++;
    unawaited(speech.stop());
    answer.clear();
    _resetProduction(state);
    if(state?.complete==true&&_resultSession!=state!.id) {
      _celebrateResult=session!=null&&!session!.complete&&session!.id==state.id;
      _resultSession=state.id;
      _resultDetails=_detailsFor(state.id);
    }
    if(state?.complete!=true) {_resultSession=null;_resultDetails=null;}
    setState(() {session=state;busy=false;failed=false;cueReady=false;playing=false;});
    // Listening prompts pronounce the reviewed target term, respecting the
    // same autoplay preference as discovery. A failed voice never enables an
    // answer; the learner can replay manually or skip without penalty.
    if (state == null ||
        state.complete ||
        !widget.learning.taskAvailable(state.current) ||
        (state.stage != GuidedStage.prompt && state.stage != GuidedStage.retry) ||
        state.current.kind != GuidedKind.listening) {
      return;
    }
    final ticket = cueTicket;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (!mounted ||
          cueTicket != ticket ||
          !identical(session, state) ||
          (lifecycle != null && lifecycle != AppLifecycleState.resumed) ||
          context.read<ProgressStore?>()?.autoSpeak == false) {
        return;
      }
      final word = widget.learning.engine.word(
        widget.learning.courseId,
        state.current.senseId,
      );
      unawaited(_say(word.target, listeningCue: true));
    });
  }

  Future<void> _load({bool next=false}) async {
    setState(()=>busy=true);
    try {
      final state=await widget.learning.start(next:next);
      if(mounted) _apply(state);
    } catch (_) {
      if(mounted) setState(() {busy=false;failed=true;});
    }
  }

  Future<void> _change(Future<GuidedSession> Function() update) async {
    if(busy) return;
    setState(()=>busy=true);
    try {
      final previous=session;
      final state=await update();
      if(mounted) {
        if(previous?.revision!=state.revision&&(state.stage==GuidedStage.feedback||state.stage==GuidedStage.retryFeedback)) {
          HapticPrefs.play(context,state.feedback==Outcome.correct?PxHaptic.light:PxHaptic.medium);
        }
        _apply(state);
      }
    } catch (error) {
      if(mounted) {
        final l=AppLocalizations.of(context);
        setState(()=>busy=false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(
          error is DataViolation&&error.message.startsWith('Reviewed prompt')?l.courseSkillUnavailable:l.saveFailed)));
      }
    }
  }

  Future<void> _say(Lexeme l,{String? text,bool listeningCue=false,bool slow=false}) async {
    if(playing||busy) return;
    final ticket=++cueTicket;
    setState(()=>playing=true);
    final ok=await speech.say(text??l.headword,l.locale,slow:slow);
    if(!mounted||ticket!=cueTicket) return;
    setState(() {playing=false;if(listeningCue) cueReady=ok;});
    if(!ok) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).voiceUnavailable)));
  }

  Widget _word(Lexeme l,{bool large=false,String? text})=>Text(text??l.headword,
    textDirection:localeIsRtl(l.locale)?TextDirection.rtl:TextDirection.ltr,
    locale:Locale(l.locale.split('-').first),
    style:TextStyle(fontSize:large?30:20,fontFamilyFallback:const ['Noto Sans Bengali','Noto Sans Arabic','sans-serif'],
      fontWeight:large?FontWeight.bold:FontWeight.normal));

  Widget _picture(CoursePicture picture,GuidedSession s,{required bool graded}) {
    return VerifiedCoursePicture(
      key:ValueKey((s.id,s.cursor,s.stage,picture.sha256)),picture:picture,
      onReady:(ready) {
        if(graded&&mounted&&session?.id==s.id&&session?.cursor==s.cursor&&session?.stage==s.stage&&cueReady!=ready) {
          setState(()=>cueReady=ready);
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    final l=AppLocalizations.of(context);
    final s=session;
    final List<Widget> children;
    if(failed) {
      children=[Text(l.courseUnavailable),FilledButton(onPressed:busy?null:()=>_load(),child:Text(l.retry))];
    } else if(s==null) {
      children=busy?[const Center(child:CircularProgressIndicator())]:[
        Text(l.guidedNoTasks),TextButton(onPressed:()=>_load(next:true),child:Text(l.retry))];
    } else if(s.complete) {
      children=[
        CourseRoundDetailsPanel(key:ValueKey('guided-result:${s.id}'),correct:s.correct,attempted:s.questions-s.skipped,
          details:_resultDetails,showRecovery:true,celebrate:_celebrateResult,retry:()=>setState(()=>_resultDetails=_detailsFor(s.id))),
        Text(l.guidedComplete,style:Theme.of(context).textTheme.headlineSmall),
        Text(l.guidedResult(s.correct,s.questions,s.skipped,s.xp)),
        if(widget.learning.dailyDate==null)
          FilledButton(onPressed:busy?null:()=>_load(next:true),child:Text(l.guidedNextLesson)),
        TextButton(onPressed:busy?null:()=>Navigator.of(context).pop(),child:Text(l.guidedBack)),
      ];
    } else if(!widget.learning.taskAvailable(s.current)) {
      children=[
        Text(l.courseSkillUnavailable),
        FilledButton(key:const ValueKey('guided-skip-unavailable'),
          onPressed:busy?null:()=>_change(()=>widget.learning.skipUnavailable(s)),
          child:const UiText('Skip without penalty')),
      ];
    } else {
      final task=s.current;
      final word=widget.learning.engine.word(widget.learning.courseId,task.senseId);
      final picture=widget.learning.engine.pictures[widget.learning.courseId]?[word.senseId];
      final feedback=s.stage==GuidedStage.feedback||s.stage==GuidedStage.retryFeedback;
      final teach=task.kind==GuidedKind.teach;
      final listening=task.kind==GuidedKind.listening;
      final canAnswer=!busy&&!playing&&(!(task.picture||listening)||cueReady);
      final disabled=busy||playing;
      final showTarget=teach||feedback;
      children=[
        LinearProgressIndicator(value:s.cursor/s.tasks.length),
        Text(l.guidedPosition(s.cursor+1,s.tasks.length)),
        if(s.xp>0) Text('${s.xp} XP · ${switch(Localizations.localeOf(context).languageCode){
          'bn'=>'কম্বো',_=>'Combo',
        }} ×${s.combo}',key:const ValueKey('guided-combo-status')),

        if(teach) Text(l.guidedTeach,style:Theme.of(context).textTheme.titleMedium),
        if(s.stage==GuidedStage.retry) Text(l.guidedRetry),
        if(!showTarget) Text(switch(task.kind) {
          GuidedKind.recognition=>l.guidedRecognition,
          GuidedKind.listening=>l.guidedListening,
          GuidedKind.production=>l.guidedProduction,
          GuidedKind.teach=>l.guidedTeach,
        },style:Theme.of(context).textTheme.titleMedium),
        if((teach||feedback||task.picture)&&picture!=null) _picture(picture,s,graded:task.picture&&!showTarget),
        if(teach&&picture==null) Text(l.guidedTextOnly),
        if(task.picture&&!showTarget&&picture==null) const UiText('Reviewed picture unavailable.'),
        if(showTarget||(!listening&&!task.picture)) _word(word.source),
        if(showTarget) ...[
          _word(word.target,large:true),
          Wrap(spacing:8,children:[
            OutlinedButton.icon(onPressed:disabled?null:()=>_say(word.target),icon:const Icon(Icons.volume_up),label:Text(l.listen)),
            TextButton(onPressed:disabled?null:()=>_say(word.target,slow:true),child:Text(l.slow)),
          ]),
          if(word.target.examples.isNotEmpty) ...[
            Text(l.contextExamples,style:Theme.of(context).textTheme.titleMedium),
            for(final example in word.target.examples.take(2))
              ListTile(contentPadding:EdgeInsets.zero,title:_word(word.target,text:example),
                trailing:IconButton(tooltip:l.listen,onPressed:disabled?null:()=>_say(word.target,text:example),icon:const Icon(Icons.volume_up))),
          ],
        ],
        if(feedback) ...[
          if(task.kind==GuidedKind.production&&s.feedback==Outcome.incorrect&&!MotionPrefs.reduced(context))
            TweenAnimationBuilder<double>(
              key:const ValueKey('guided-production-shake'),
              tween:Tween(begin:0,end:1),duration:MotionPrefs.wrongShake,
              builder:(_,value,child)=>Transform.translate(
                offset:Offset(sin(value*pi*6)*8*(1-value),0),child:child),
              child:Text(l.wrongAnswer,style:Theme.of(context).textTheme.titleLarge),
            )
          else
            Text(s.feedback==Outcome.correct?l.correctAnswer:l.wrongAnswer,
              style:Theme.of(context).textTheme.titleLarge),
          if(s.stage==GuidedStage.feedback&&s.feedback==Outcome.incorrect) Text(l.guidedRetry),
          FilledButton(key:const ValueKey('guided-advance'),onPressed:disabled?null:()=>_change(()=>widget.learning.advance(s)),
            child:Text(s.stage==GuidedStage.feedback&&s.feedback==Outcome.incorrect?l.retry:uiText(context,'Next'))),
        ] else if(teach)
          FilledButton(key:const ValueKey('guided-advance'),onPressed:disabled?null:()=>_change(()=>widget.learning.advance(s)),child:const UiText('Next'))
        else ...[
          if(listening) OutlinedButton.icon(key:const ValueKey('guided-listen'),
            onPressed:disabled?null:()=>_say(word.target,listeningCue:true),
            icon:const Icon(Icons.volume_up),label:Text(l.listen)),
          if(task.choice)
            for(final option in task.options)
              OutlinedButton(key:ValueKey('guided-option:$option'),onPressed:canAnswer?()=>_change(()=>widget.learning.answer(s,option,cueReady:cueReady)):null,
                style:OutlinedButton.styleFrom(minimumSize:const Size(48,52)),
                child:_word(listening?widget.learning.engine.word(widget.learning.courseId,option).source:
                  widget.learning.engine.word(widget.learning.courseId,option).target))
          else
            _production(s,word.target,canAnswer,l),
          TextButton(onPressed:disabled?null:()=>_change(()=>widget.learning.skip(s)),child:const UiText('Skip without penalty')),
        ],
        if(busy||playing) const Center(child:CircularProgressIndicator()),
      ];
    }
    return Scaffold(appBar:AppBar(title:Text(widget.learning.dailyDate!=null?uiText(context,'Daily challenge'):widget.learning.focus==null?l.guidedTitle:
      guidedFocusTitle(context,widget.learning.focus!.mode))),body:SafeArea(child:SingleChildScrollView(
      key:ValueKey((s?.id,s?.cursor,s?.stage)),
      padding:const EdgeInsets.all(20),
      child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,
        children:[for(final child in children) Padding(padding:const EdgeInsets.only(bottom:12),child:child)]),
    )));
  }
}

/// Read bytes from the verified offline pack and recheck the exact digest.
/// A failed decode never activates a graded picture task. No semantic answer
/// text is attached to the picture.
class VerifiedCoursePicture extends StatefulWidget {
  final CoursePicture picture;
  final ValueChanged<bool> onReady;
  final double height;
  final int cacheWidth;
  const VerifiedCoursePicture({super.key,required this.picture,required this.onReady,this.height=220,this.cacheWidth=768});
  @override
  State<VerifiedCoursePicture> createState()=>_VerifiedPictureState();
}
class _VerifiedPictureState extends State<VerifiedCoursePicture> {
  late final Future<Uint8List> bytes=_read();
  bool? last;
  Future<Uint8List> _read() async {
    final file=File(widget.picture.path);
    requireData(widget.picture.bytes>0&&widget.picture.bytes<=4*1024*1024&&
      await FileSystemEntity.type(file.path,followLinks:false)==FileSystemEntityType.file&&
      await file.length()==widget.picture.bytes,'Missing reviewed picture');
    final raw=await file.readAsBytes();
    requireData(raw.length==widget.picture.bytes&&sha256.convert(raw).toString()==widget.picture.sha256,'Picture digest mismatch');
    return raw;
  }
  void _report(bool ready) {
    if(last==ready) return;
    last=ready;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if(mounted) widget.onReady(ready);
    });
  }
  @override
  Widget build(BuildContext context)=>FutureBuilder(future:bytes,builder:(context,snapshot) {
    if(snapshot.hasError) {
      _report(false);
      return const UiText('Reviewed picture unavailable.');
    }
    if(!snapshot.hasData) return const Center(child:CircularProgressIndicator());
    return Image.memory(snapshot.data!,height:widget.height,fit:BoxFit.contain,excludeFromSemantics:true,cacheWidth:widget.cacheWidth,
      frameBuilder:(context,child,frame,sync) {
        if(frame!=null||sync) _report(true);
        return child;
      },
      errorBuilder:(context,error,stack) {
        _report(false);
        return const UiText('Reviewed picture unavailable.');
      });
  });
}

