import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/quiz.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/picture_crop.dart';
import 'session_screen.dart';
import 'flashcards_screen.dart';
import 'memory_match_screen.dart';
import 'speak_screen.dart';

/// Local editorial approval, not automatic hotspot detection. Each approved ID
/// must have an accurate crop AND answer-free full scene at the displayed scale.
class PictureApprovals{
  final Set<String> ids;
  final bool invalid;
  const PictureApprovals.empty():ids=const {},invalid=false;
  PictureApprovals._(Set<String> ids,{this.invalid=false}):ids=Set.unmodifiable(ids);
  factory PictureApprovals.fromJson(Object? value,Repository repo){
    if(value is! Map<String,dynamic>||value['version']!=1||value['approvedWordIds'] is! List){
      throw const FormatException('Invalid picture approval manifest');
    }
    final ids=<String>{};
    for(final id in value['approvedWordIds'] as List){
      if(id is! String||repo.word(id)?.hasPic!=true)throw const FormatException('Unknown or unlocated approved word');
      ids.add(id);
    }
    return PictureApprovals._(ids);
  }
  static Future<PictureApprovals> load(Repository repo,{AssetBundle? bundle})async{
    final b=bundle??rootBundle;
    try{
      final manifest=await AssetManifest.loadFromAssetBundle(b);
      if(!manifest.listAssets().contains('assets/data/approved_pictures.json'))return const PictureApprovals.empty();
      return PictureApprovals.fromJson(jsonDecode(await b.loadString('assets/data/approved_pictures.json')),repo);
    }catch(_){return PictureApprovals._({},invalid:true);}
  }
}

enum PracticeKind{mixed,review,daily,picture,find,listen,tiles,typing,scene,lightning,flashcards,memory,speak}
extension PracticeKindInfo on PracticeKind{
  String get title=>switch(this){
    PracticeKind.mixed=>'Mixed practice',PracticeKind.review=>'Smart review',PracticeKind.daily=>'Daily challenge',
    PracticeKind.picture=>'Picture quiz',PracticeKind.find=>'Find the picture',PracticeKind.listen=>'Listen & pick',
    PracticeKind.tiles=>'Letter tiles',PracticeKind.typing=>'Type it',PracticeKind.scene=>'Scene hunt',
    PracticeKind.lightning=>'True/false lightning',PracticeKind.flashcards=>'Flashcards',PracticeKind.memory=>'Memory match',PracticeKind.speak=>'Speak it'};
  IconData get icon=>switch(this){
    PracticeKind.mixed=>Icons.shuffle_rounded,PracticeKind.review=>Icons.refresh_rounded,PracticeKind.daily=>Icons.bolt_rounded,
    PracticeKind.picture=>Icons.image_outlined,PracticeKind.find=>Icons.grid_view_rounded,PracticeKind.listen=>Icons.headphones_rounded,
    PracticeKind.tiles=>Icons.abc_rounded,PracticeKind.typing=>Icons.keyboard_outlined,PracticeKind.scene=>Icons.travel_explore_rounded,
    PracticeKind.lightning=>Icons.timer_outlined,PracticeKind.flashcards=>Icons.style_outlined,PracticeKind.memory=>Icons.extension_outlined,PracticeKind.speak=>Icons.mic_none_rounded};
  bool get needsPictures=>[PracticeKind.picture,PracticeKind.find,PracticeKind.scene,PracticeKind.lightning,PracticeKind.memory].contains(this);
  List<Question> questions(SessionBuilder e,List<Word> pool)=>switch(this){
    PracticeKind.mixed=>e.fromWords(pool,QType.values,count:10,allowFallback:true),
    PracticeKind.review=>e.review(),PracticeKind.daily=>e.dailyChallenge(),
    PracticeKind.picture=>e.fromWords(pool,[QType.pictureQuiz]),
    PracticeKind.find=>e.fromWords(pool,[QType.wordToPicture]),
    PracticeKind.listen=>e.fromWords(pool,[QType.listenPick]),
    PracticeKind.tiles=>e.fromWords(pool,[QType.spell],count:8),
    PracticeKind.typing=>e.fromWords(pool,[QType.typeIt],count:8),
    PracticeKind.scene=>e.fromWords(pool,[QType.sceneHunt],count:8),
    PracticeKind.lightning=>e.lightning(pool,count:20),
    PracticeKind.flashcards||PracticeKind.memory||PracticeKind.speak=>const []};
}
final Set<NavigatorState> _launching={};
Future<void> launchPractice(BuildContext context,PracticeKind kind,{Topic? topic,List<Word>? words})async{
  final nav=Navigator.of(context);
  if(!_launching.add(nav))return;
  try{
  final repo=context.read<Repository>(),store=context.read<ProgressStore>(),speaker=context.read<Speaker>();
  final approvals=context.read<PictureApprovals>();
  if(!speaker.available)await speaker.init();
  await speaker.stop();
  if(!context.mounted)return;
  final engine=SessionBuilder(repo,store,approvedPictures:approvals.ids,audioAvailable:speaker.available);
  final pool=List<Word>.unmodifiable(words??topic?.words??repo.allWords);
  if(kind==PracticeKind.flashcards||kind==PracticeKind.memory||kind==PracticeKind.speak){
    if(pool.isEmpty){showSnack(context,'No words available in this topic.');return;}
    if(kind==PracticeKind.memory&&memoryDeck(pool,approvals.ids).isEmpty){showSnack(context,'Memory match needs six distinct reviewed pictures.');return;}
    final screen=switch(kind){
      PracticeKind.flashcards=>FlashcardsScreen(words:pool,approved:approvals.ids),
      PracticeKind.memory=>MemoryMatchScreen(words:pool,approved:approvals.ids),
      _=>SpeakScreen(words:pool)
    };
    await nav.push(MaterialPageRoute<void>(builder:(_)=>screen));return;
  }
  final initial=kind.questions(engine,pool);
  if(initial.isEmpty){
    showSnack(context,kind==PracticeKind.review?'No words are due for review right now.':
      kind.needsPictures?'No eligible approved illustrations for this activity.':
      'No eligible questions. Try a different activity or check the English voice settings.');
    return;
  }
  var first=true;
  List<Question> factory(){
    if(first){first=false;return initial;}
    return kind.questions(engine,pool);
  }
  await nav.push(MaterialPageRoute<void>(builder:(_)=>SessionScreen(
    builder:engine,questions:factory,title:kind.title,timed:kind==PracticeKind.lightning)));
  }finally{_launching.remove(nav);}
}

void openTopic(BuildContext context,Topic topic,{Word? word}){
  final p=context.read<ProgressStore>();p.openTopic(topic.id);
  if(word!=null)p.markSeen(word);
  Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>TopicScreen(topic:topic,initialWord:word)));
}
/// Matrix for a hotspot in viewport coordinates, constrained to the scene bounds.
Matrix4 sceneFocusTransform(Size viewport,Rect artRect,double hx,double hy,{double scale=2.5}){
  if(viewport.isEmpty||artRect.isEmpty)return Matrix4.identity();
  final pos=Offset(artRect.left+hx*artRect.width,artRect.top+hy*artRect.height);
  final s=scale.clamp(1.0,4.0).toDouble();
  final dx=(viewport.width/2-pos.dx*s).clamp(viewport.width*(1-s),0.0).toDouble();
  final dy=(viewport.height/2-pos.dy*s).clamp(viewport.height*(1-s),0.0).toDouble();
  return Matrix4.identity()..setEntry(0,0,s)..setEntry(1,1,s)..setEntry(0,3,dx)..setEntry(1,3,dy);
}
class TopicScreen extends StatefulWidget{
  final Topic topic;final Word? initialWord;
  const TopicScreen({super.key,required this.topic,this.initialWord});
  @override State<TopicScreen> createState()=>_TopicScreenState();
}
class _TopicScreenState extends State<TopicScreen> with SingleTickerProviderStateMixin{
  final transform=TransformationController();
  late final AnimationController zoom=AnimationController(vsync:this,duration:const Duration(milliseconds:450));
  Matrix4Tween? movement;
  late Speaker speaker;
  late int page;
  int tab=0;
  Word? selected;
  Size viewport=Size.zero;
  Rect artRect=Rect.zero;
  bool imageReady=false,showMarkers=true;
  Topic get topic=>widget.topic;
  @override void initState(){
    super.initState();
    speaker=context.read<Speaker>();
    final initial=widget.initialWord;
    selected=initial!=null&&initial.topicId==topic.id?initial:null;
    page=selected?.page??0;
    zoom.addListener(_animate);
  }
  void _animate(){final m=movement;if(m!=null)transform.value=m.lerp(Curves.easeInOutCubic.transform(zoom.value));}
  @override void dispose(){zoom.removeListener(_animate);zoom.dispose();transform.dispose();unawaited(speaker.stop());super.dispose();}
  void _resetZoom(){zoom.stop();movement=null;transform.value=Matrix4.identity();}
  void _changePage(int n){
    if(n<0||n>=topic.pages.length||n==page)return;
    _resetZoom();setState((){page=n;selected=null;imageReady=false;});
  }
  void _select(Word w,{bool focus=true}){
    context.read<ProgressStore>().markSeen(w);
    if(page!=w.page){_resetZoom();imageReady=false;}
    setState((){page=w.page;selected=w;tab=0;});
    if(focus&&w.hasPic)WidgetsBinding.instance.addPostFrameCallback((_){if(mounted&&selected?.id==w.id&&tab==0)_focus(w);});
    if(context.read<ProgressStore>().autoSpeak)unawaited(_speak(w));
  }
  void _focus(Word w){
    if(viewport.isEmpty||artRect.isEmpty||!w.hasPic||w.page!=page)return;
    final end=sceneFocusTransform(viewport,artRect,w.hx!,w.hy!);
    zoom.stop();
    if(reduceMotion(context)){movement=null;transform.value=end;return;}
    movement=Matrix4Tween(begin:Matrix4.copy(transform.value),end:end);zoom.forward(from:0);
  }
  Future<void> _speak(Word w,{bool slow=false})async{
    final s=context.read<Speaker>();context.read<ProgressStore>().markSeen(w);
    await s.say(w.speech,slow:slow);
    if(!mounted)return;if(!s.available)showSnack(context,'English voice unavailable. Check Android voice settings.');
  }
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),stats=p.topicStats(topic);
    return Scaffold(appBar:AppBar(title:Text(topic.title)),body:SafeArea(child:Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(16,4,16,10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${stats.seen}/${stats.total} explored • ${stats.mastered} mastered',style:TextStyle(color:context.subtle)),
        const SizedBox(height:8),LinearProgressIndicator(value:p.topicFraction(topic),minHeight:6,borderRadius:BorderRadius.circular(8)),
        const SizedBox(height:12),SizedBox(width:double.infinity,child:SegmentedButton<int>(
          segments:const [ButtonSegment(value:0,icon:Icon(Icons.image_outlined),label:Text('Scene')),
            ButtonSegment(value:1,icon:Icon(Icons.list_rounded),label:Text('Words')),
            ButtonSegment(value:2,icon:Icon(Icons.style_outlined),label:Text('Cards'))],
          selected:{tab},onSelectionChanged:(v){_resetZoom();setState((){tab=v.first;if(tab==0)imageReady=false;if(tab==2&&selected==null&&topic.words.isNotEmpty){selected=topic.words.first;page=selected!.page;}});if(tab==2&&selected!=null)context.read<ProgressStore>().markSeen(selected!);}))
      ])),
      Expanded(child:tab==0?_sceneContent():tab==1?_wordList():_studyContent()),
      if(topic.words.isNotEmpty)Padding(padding:const EdgeInsets.fromLTRB(16,6,16,10),child:PxButton(label:'Practice this topic',icon:Icons.play_arrow_rounded,onTap:()=>unawaited(launchPractice(context,PracticeKind.mixed,topic:topic)))),
    ])));
  }
  Widget _sceneContent(){
    final art=topic.pages[page],pictured=topic.wordsOnPage(page).where((w)=>w.hasPic).toList();
    return ListView(padding:const EdgeInsets.fromLTRB(16,0,16,24),children:[
      if(topic.pages.length>1)Row(children:[
        IconButton(tooltip:'Previous page',onPressed:page>0?()=>_changePage(page-1):null,icon:const Icon(Icons.chevron_left)),
        Expanded(child:Text('Page ${page+1} of ${topic.pages.length}',textAlign:TextAlign.center)),
        IconButton(tooltip:'Next page',onPressed:page<topic.pages.length-1?()=>_changePage(page+1):null,icon:const Icon(Icons.chevron_right))
      ]),
      Row(children:[Expanded(child:Text('Look, tap and listen',style:Theme.of(context).textTheme.titleLarge)),IconButton(tooltip:showMarkers?'Hide hotspots':'Show hotspots',onPressed:()=>setState(()=>showMarkers=!showMarkers),icon:Icon(showMarkers?Icons.visibility_outlined:Icons.visibility_off_outlined))]),
      Text('Pinch to zoom • Tap a numbered hotspot',style:TextStyle(color:context.subtle)),
      if(selected!=null)Padding(padding:const EdgeInsets.symmetric(vertical:8),child:Row(children:[Expanded(child:Text('Selected: ${selected!.display}',style:Theme.of(context).textTheme.titleLarge)),IconButton(tooltip:'Study selected word',onPressed:(){_resetZoom();setState(()=>tab=2);},icon:const Icon(Icons.style_outlined)),IconButton.filled(tooltip:'Hear selected word',onPressed:()=>unawaited(_speak(selected!)),icon:const Icon(Icons.volume_up_rounded))])),
      const SizedBox(height:8),
      ClipRRect(borderRadius:BorderRadius.circular(20),child:ColoredBox(color:Colors.white,
        child:SizedBox(height:(MediaQuery.sizeOf(context).height*.46).clamp(220.0,440.0).toDouble(),
          child:LayoutBuilder(builder:(context,c){
            viewport=Size(c.maxWidth,c.maxHeight);
            final fitted=applyBoxFit(BoxFit.contain,Size(art.w.toDouble(),art.h.toDouble()),viewport);
            artRect=Alignment.center.inscribe(fitted.destination,Offset.zero&viewport);
            final rect=artRect;
            return InteractiveViewer(transformationController:transform,minScale:1,maxScale:4,
              onInteractionStart:(_)=>zoom.stop(),child:SizedBox(width:viewport.width,height:viewport.height,
                child:Stack(clipBehavior:Clip.hardEdge,children:[
                  Positioned.fromRect(rect:rect,child:ReadyArtwork(key:ValueKey(art.asset),page:art,cacheWidth:art.w,
                    onReady:(ok){
                      if(!mounted||tab!=0||topic.pages[page].asset!=art.asset||imageReady==ok)return;
                      setState(()=>imageReady=ok);
                    })),
                  if(imageReady&&showMarkers)for(var i=0;i<pictured.length;i++)_marker(pictured[i],i+1,rect)
                ])));
          })))),
      Row(children:[
        Expanded(child:Text('${pictured.length} located words',style:TextStyle(color:context.subtle))),
        TextButton.icon(onPressed:_resetZoom,icon:const Icon(Icons.zoom_out_map),label:const Text('Reset zoom'))
      ]),
      if(pictured.isNotEmpty)const Text('Extracted positions are approximate. Use the word list if a marker is hard to identify.',style:TextStyle(fontSize:12)),
      if(topic.wordsOnPage(page).isNotEmpty)...[
        const SizedBox(height:8),Text('Words on this page',style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:8),
        SizedBox(height:52,child:ListView.separated(scrollDirection:Axis.horizontal,
          itemCount:topic.wordsOnPage(page).length,separatorBuilder:(_,_)=>const SizedBox(width:8),itemBuilder:(context,i){
            final w=topic.wordsOnPage(page)[i];
            return Center(child:ChoiceChip(label:Text('${w.label}  ${w.display}'),selected:selected?.id==w.id,onSelected:(_)=>_select(w)));
          })),
      ],
      if(selected!=null)...[const SizedBox(height:12),_wordCard(selected!)],
      if(topic.words.isEmpty)const EmptyState(emoji:'🗺️',title:'Reference illustration',message:'This topic has no extracted vocabulary. Explore its pages freely.'),
      if(topic.words.isNotEmpty)...[const SectionTitle('More activities'),_activities()]
    ]);
  }
  Widget _marker(Word w,int index,Rect rect){
    final x=(rect.left+w.hx!*rect.width-24).clamp(0.0,(viewport.width-48).clamp(0.0,double.infinity)).toDouble();
    final y=(rect.top+w.hy!*rect.height-24).clamp(0.0,(viewport.height-48).clamp(0.0,double.infinity)).toDouble();
    final active=selected?.id==w.id;
    return Positioned(left:x,top:y,width:48,height:48,child:Semantics(button:true,selected:active,label:'Hotspot ${w.label}: ${w.text}',
      child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:()=>_select(w),child:Center(
        child:PulseDot(size:24,pulse:active,color:active?PX.primaryDeep:PX.primary,
          child:Padding(padding:const EdgeInsets.all(2),child:FittedBox(fit:BoxFit.scaleDown,child:Text(w.label.isEmpty?'$index':w.label,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w800)))))))));
  }
  Widget _wordCard(Word w,{bool showThumb=true}){
    final p=context.watch<ProgressStore>(),known=p.boxOf(w.id)>0;
    return PxCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[if(showThumb)...[WordContextPreview(topic:topic,word:w,approved:context.read<PictureApprovals>().ids.contains(w.id),size:72),const SizedBox(width:12)],Expanded(child:Text(w.display,style:Theme.of(context).textTheme.headlineMedium))]),
      Text('${w.kind} • Memory box ${p.boxOf(w.id)}/5',style:TextStyle(color:context.subtle)),
      const SizedBox(height:8),Row(children:[for(var i=1;i<=5;i++)Expanded(child:Container(height:6,margin:const EdgeInsets.only(right:4),decoration:BoxDecoration(color:i<=p.boxOf(w.id)?PX.accent:Theme.of(context).colorScheme.surfaceContainerHighest,borderRadius:BorderRadius.circular(5))))]),
      const SizedBox(height:8),
      Wrap(spacing:8,runSpacing:8,children:[
        OutlinedButton.icon(onPressed:()=>unawaited(_speak(w)),icon:const Icon(Icons.volume_up_rounded),label:const Text('Speak')),
        OutlinedButton.icon(onPressed:()=>unawaited(_speak(w,slow:true)),icon:const Icon(Icons.slow_motion_video_rounded),label:const Text('Slow')),
        OutlinedButton.icon(onPressed:()=>p.toggleStar(w),icon:Icon(p.isStarred(w.id)?Icons.star_rounded:Icons.star_border_rounded),
          label:Text(p.isStarred(w.id)?'Saved':'Save'))
      ]),
      const SizedBox(height:8),
      PxButton(label:known?'Already familiar':'I know it',icon:Icons.check_rounded,onTap:known?null:(){
        if(p.boxOf(w.id)==0)p.recordAnswer(w,true,mode:'selfRecall');
      }),
      const SizedBox(height:4),const Text('Self-assessment starts the review schedule; no XP is awarded.',style:TextStyle(fontSize:12))
    ]));
  }
  void _studyWord(int index){
    if(index<0||index>=topic.words.length)return;
    final w=topic.words[index];
    context.read<ProgressStore>().markSeen(w);
    _resetZoom();
    setState((){selected=w;page=w.page;imageReady=false;});
    if(context.read<ProgressStore>().autoSpeak)unawaited(_speak(w));
  }
  Widget _studyContent(){
    if(topic.words.isEmpty)return const Center(child:EmptyState(emoji:'📖',title:'Reference illustration',message:'Use Scene to explore the original pages.'));
    final w=selected??topic.words.first,index=topic.words.indexWhere((e)=>e.id==w.id);
    final approved=context.read<PictureApprovals>().ids.contains(w.id);
    return ListView(padding:const EdgeInsets.fromLTRB(16,4,16,24),children:[
      Row(children:[
        IconButton(tooltip:'Previous word',onPressed:index>0?()=>_studyWord(index-1):null,icon:const Icon(Icons.chevron_left_rounded)),
        Expanded(child:Column(children:[Text('Word ${index+1} of ${topic.words.length}',style:const TextStyle(fontWeight:FontWeight.w800)),
          Text('Book page ${topic.pages[w.page].book}',style:TextStyle(color:context.subtle,fontSize:12))])),
        IconButton(tooltip:'Next word',onPressed:index+1<topic.words.length?()=>_studyWord(index+1):null,icon:const Icon(Icons.chevron_right_rounded))
      ]),
      const SizedBox(height:8),
      PxCard(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        if(w.hasPic&&approved)PictureCrop(topic:topic,word:w,aspect:1.4)
        else SizedBox(height:240,child:ScenePreview(topic:topic,page:w.page,tint:Colors.white,maxDecodeWidth:1100)),
        Padding(padding:const EdgeInsets.fromLTRB(8,10,8,4),child:Text(w.hasPic&&approved?'Reviewed picture':'Original page context • locate the word using the book label',style:TextStyle(color:context.subtle,fontSize:12))),
        if(w.label.isNotEmpty)Padding(padding:const EdgeInsets.fromLTRB(8,0,8,8),child:Text('Book label: ${w.label}',style:TextStyle(color:context.subtle,fontWeight:FontWeight.w700)))
      ])),
      const SizedBox(height:10),_wordCard(w,showThumb:false),
      const SizedBox(height:10),OutlinedButton.icon(onPressed:()=>_select(w),icon:const Icon(Icons.open_in_full_rounded),label:const Text('Find in original scene'))
    ]);
  }
  Widget _wordList(){
    if(topic.words.isEmpty)return const Center(child:EmptyState(emoji:'📘',title:'Reference topic',message:'No extracted words are available.'));
    return ListView.builder(padding:const EdgeInsets.fromLTRB(16,0,16,20),itemCount:topic.words.length+1,
      itemBuilder:(context,i){
        if(i==topic.words.length)return Padding(padding:const EdgeInsets.only(top:12),child:_activities());
        final w=topic.words[i];
        return Padding(padding:const EdgeInsets.only(bottom:8),child:VocabularyRow(word:w,topic:topic,onOpen:()=>_select(w)));
      });
  }
  Widget _activities(){
    final approvals=context.read<PictureApprovals>();
    final visual=topic.words.any((w)=>approvals.ids.contains(w.id));
    final kinds=PracticeKind.values.where((k)=>k!=PracticeKind.review&&k!=PracticeKind.daily);
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Wrap(spacing:8,runSpacing:8,children:[for(final k in kinds)ActionChip(avatar:Icon(k.icon,size:20),label:Text(k.title),onPressed:k.needsPictures&&!visual?null:()=>unawaited(launchPractice(context,k,topic:topic)))]),
      if(!visual)const Text('Picture games need editorially approved illustrations. Other eligible activities are available.',style:TextStyle(fontSize:12))
    ]);
  }
}
class VocabularyRow extends StatelessWidget{
  final Word word;final Topic topic;final VoidCallback onOpen;
  const VocabularyRow({super.key,required this.word,required this.topic,required this.onOpen});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>();
    return Card(child:ListTile(
      leading:WordContextPreview(topic:topic,word:word,approved:context.read<PictureApprovals>().ids.contains(word.id),size:48),title:Text(word.display),
      subtitle:Text('${word.kind} • Page ${word.page+1} • Box ${p.boxOf(word.id)}'),
      onTap:onOpen,trailing:IconButton(tooltip:p.isStarred(word.id)?'Remove saved word':'Save word',
        icon:Icon(p.isStarred(word.id)?Icons.star_rounded:Icons.star_border_rounded),onPressed:()=>p.toggleStar(word))));
  }
}
