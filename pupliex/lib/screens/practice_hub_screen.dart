import 'package:flutter/material.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/px_sheet.dart';
import '../widgets/pip_mascot.dart';
import '../core/models.dart';
import 'package:provider/provider.dart';
import '../core/repository.dart';
import '../core/progress_store.dart';
import '../widgets/cover_art.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'topic_screen.dart';
import 'settings_screen.dart';
import 'search_screen.dart';

class PracticeHubScreen extends StatefulWidget{
  const PracticeHubScreen({super.key});
  @override State<PracticeHubScreen> createState()=>_PracticeHubScreenState();
}
class _PracticeHubScreenState extends State<PracticeHubScreen>{
  bool opening=false;
  Future<void> _open(PracticeKind kind)async{
    if(opening)return;
    setState(()=>opening=true);
    try{
      final repo=context.read<Repository>();
      if(kind==PracticeKind.daily||kind==PracticeKind.review){await launchPractice(context,kind);return;}
      final topics=repo.learnableTopics,store=context.read<ProgressStore>();
      final mine=repo.allWords.where((w)=>(store.progressOf(w.id)?.seen??0)>0||store.isStarred(w.id)).toList();
      final starred=store.starredWords(repo),weak=store.weakWords(repo,limit:50);
      final selection=await PxSheet.show<String>(context,initialSize:.9,builder:(sheet,scroll)=>ListView(
        controller:scroll,padding:const EdgeInsets.all(20),children:[
          Text(kind.title,style:PxText.titleL),
          const SizedBox(height:8),
          ListTile(leading:const Icon(Icons.auto_awesome_rounded),title:const Text('My words (smart mix)'),subtitle:Text('${mine.length} explored or saved words'),enabled:mine.isNotEmpty,onTap:mine.isEmpty?null:()=>Navigator.pop(sheet,'@mine')),
          ListTile(leading:const Icon(Icons.star_rounded),title:const Text('Starred'),subtitle:Text('${starred.length} saved words'),enabled:starred.isNotEmpty,onTap:starred.isEmpty?null:()=>Navigator.pop(sheet,'@starred')),
          ListTile(leading:const Icon(Icons.refresh_rounded),title:const Text('Weak words'),subtitle:Text('${weak.length} words to revisit'),enabled:weak.isNotEmpty,onTap:weak.isEmpty?null:()=>Navigator.pop(sheet,'@weak')),
          ListTile(leading:const Icon(Icons.public),title:const Text('All topics'),onTap:()=>Navigator.pop(sheet,'*')),
          const Divider(),const Text('Pick a topic',style:PxText.titleM),
          for(final t in topics)ListTile(leading:SizedBox(width:64,height:48,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:TopicCover(topic:t))),
            title:Text(t.title),subtitle:Text('${t.words.length} words'),onTap:()=>Navigator.pop(sheet,t.id)),
        ],
      ));
      if(!mounted||selection==null)return;
      final List<Word>? pool=switch(selection){'@mine'=>mine,'@starred'=>starred,'@weak'=>weak,_=>null};
      final t=selection.startsWith('@')||selection=='*'?null:repo.topicOrNull(selection);
      if(pool==null&&selection!='*'&&t==null)return;
      await launchPractice(context,kind,topic:t,words:pool);
    }finally{if(mounted)setState(()=>opening=false);}
  }
  String _description(PracticeKind k)=>switch(k){
    PracticeKind.flashcards=>'Recall, reveal, self-rate',
    PracticeKind.memory=>'Match six picture-word pairs',
    PracticeKind.speak=>'Say a word into the microphone',
    PracticeKind.mixed=>'A variety of eligible exercises',
    PracticeKind.review=>'Revisit words due today',
    PracticeKind.daily=>'Your personalized daily session',
    PracticeKind.picture=>'Identify an illustrated object',
    PracticeKind.find=>'Choose the matching picture',
    PracticeKind.listen=>'Hear and choose the word',
    PracticeKind.tiles=>'Arrange scrambled letters',
    PracticeKind.typing=>'Type from a cue',
    PracticeKind.scene=>'Find an object in a scene',
    PracticeKind.lightning=>'A 60-second true/false challenge'};
  @override Widget build(BuildContext context){
    final approvals=context.read<PictureApprovals>(),repo=context.read<Repository>(),p=context.watch<ProgressStore>();
    final due=p.dueWords(repo).length;
    final groups=<String,List<PracticeKind>>{
      'See & discover':[PracticeKind.flashcards,PracticeKind.picture,PracticeKind.find,PracticeKind.scene],
      'Listen & speak':[PracticeKind.listen,PracticeKind.speak],
      'Build & spell':[PracticeKind.tiles,PracticeKind.typing],
      'Play & challenge':[PracticeKind.memory,PracticeKind.lightning,PracticeKind.mixed]
    };
    final b=Theme.of(context).brightness,surface=PxTokens.surface(b);
    return ListView(padding:EdgeInsets.zero,children:[
      ColoredBox(color:PxTokens.indigo,child:Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(20,16,20,24),child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text('Practice studio',style:PxText.display.copyWith(color:Colors.white)),
            Text('See it, say it, remember it.',style:PxText.bodyM.copyWith(color:Colors.white)),
          ])),const PipMascot(mood:PipMood.happy,size:52,animate:false),
          PopupMenuButton<String>(tooltip:'More practice options',icon:const Icon(Icons.more_vert_rounded,color:Colors.white),
            onSelected:(v)=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>v=='search'?const SearchScreen():const SettingsScreen())),
            itemBuilder:(_)=>const [PopupMenuItem(value:'search',child:Text('Search')),PopupMenuItem(value:'settings',child:Text('Settings'))]),
        ])),
        Container(height:28,decoration:BoxDecoration(color:surface,borderRadius:const BorderRadius.vertical(top:Radius.circular(32)))),
      ])),
      Padding(padding:const EdgeInsets.fromLTRB(20,0,20,24),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const SizedBox(height:16),
      Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(gradient:PxTokens.indigoGradient,borderRadius:BorderRadius.circular(28)),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('TODAY’S MISSION',style:TextStyle(color:Colors.white70,fontSize:11,fontWeight:FontWeight.w800,letterSpacing:1)),
          const SizedBox(height:6),const Text('Daily challenge',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w800)),
          const SizedBox(height:5),const Text('A short personalized session.',style:TextStyle(color:Colors.white))
        ])),const SizedBox(width:12),const SizedBox(width:104,height:94,child:ClipRRect(borderRadius:BorderRadius.all(Radius.circular(12)),child:ActivityCover(activity:'daily')))]),
        const SizedBox(height:12),PxButton(label:'Start challenge',icon:Icons.bolt_rounded,color:Colors.white,onTap:opening?null:()=>_open(PracticeKind.daily))
      ])),
      const SizedBox(height:10),
      InkWell(onTap:opening||due==0?null:()=>_open(PracticeKind.review),borderRadius:BorderRadius.circular(20),child:Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Row(children:[
        const SizedBox(width:72,height:56,child:ClipRRect(borderRadius:BorderRadius.all(Radius.circular(10)),child:ActivityCover(activity:'review'))),const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Smart review',style:Theme.of(context).textTheme.titleLarge),Text(due==0?'You’re caught up!':'$due words due today')])),
        if(due>0)const Icon(Icons.chevron_right)
      ]))),
      if(approvals.ids.isEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(approvals.invalid?
        'Native illustration configuration is invalid. Visual grading is disabled.':
        'Visual games require reviewed artwork. Listening and spelling are available with an English voice.',style:TextStyle(color:context.subtle,fontSize:12))),
      for(final group in groups.entries)...[
        SectionTitle(group.key),
        for(final k in group.value)...[
          ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:0,vertical:7),
            enabled:!opening&&(!k.needsPictures||approvals.ids.isNotEmpty),
            onTap:opening||(k.needsPictures&&approvals.ids.isEmpty)?null:()=>_open(k),
            leading:SizedBox(width:68,height:52,child:ClipRRect(borderRadius:BorderRadius.circular(10),child:ActivityCover(activity:k.name))),
            title:Text(k.title,style:const TextStyle(fontWeight:FontWeight.w700)),
            subtitle:Text(k.needsPictures&&approvals.ids.isEmpty?'Requires original illustrations':_description(k)),
            trailing:Icon(k.needsPictures&&approvals.ids.isEmpty?Icons.lock_outline:Icons.chevron_right_rounded,color:context.subtle)),
          const Divider(height:1),
        ],

      ],
      const SizedBox(height:16),const Text('Microphone practice requires an installed offline English speech recognizer.',style:TextStyle(fontSize:12))
      ])),
    ]);
  }
}
