import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/repository.dart';
import '../core/progress_store.dart';
import '../widgets/cover_art.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'topic_screen.dart';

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
      final topics=repo.learnableTopics;
      final selection=await showModalBottomSheet<String>(context:context,isScrollControlled:true,
        builder:(sheet)=>SafeArea(child:SizedBox(height:MediaQuery.sizeOf(sheet).height*.72,child:Column(children:[
          Padding(padding:const EdgeInsets.all(16),child:Text(kind.title,style:Theme.of(sheet).textTheme.titleLarge)),
          ListTile(leading:const Icon(Icons.public),title:const Text('All topics'),onTap:()=>Navigator.pop(sheet,'*')),
          Expanded(child:ListView.builder(itemCount:topics.length,itemBuilder:(context,i){
            final t=topics[i];
            return ListTile(leading:SizedBox(width:64,height:48,child:ClipRRect(borderRadius:BorderRadius.circular(8),child:TopicCover(topic:t))),title:Text(t.title),subtitle:Text('${t.words.length} words'),onTap:()=>Navigator.pop(sheet,t.id));
          }))
        ]))));
      if(!mounted||selection==null)return;
      final t=selection=='*'?null:repo.topicOrNull(selection);
      if(selection!='*'&&t==null)return;
      await launchPractice(context,kind,topic:t);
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
    return ListView(padding:const EdgeInsets.fromLTRB(20,12,20,24),children:[
      Text('Practice studio',style:Theme.of(context).textTheme.headlineLarge),
      Text('See it, say it, remember it.',style:TextStyle(color:context.subtle)),
      const SizedBox(height:16),
      PxCard(gradient:PX.hero,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('TODAY’S MISSION',style:TextStyle(color:Colors.white70,fontSize:11,fontWeight:FontWeight.w800,letterSpacing:1)),
          const SizedBox(height:6),const Text('Daily challenge',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w800)),
          const SizedBox(height:5),const Text('A short personalized session.',style:TextStyle(color:Colors.white))
        ])),const SizedBox(width:12),const SizedBox(width:104,height:94,child:ClipRRect(borderRadius:BorderRadius.all(Radius.circular(12)),child:CategoryCover(category:'daily')))]),
        const SizedBox(height:12),PxButton(label:'Start challenge',icon:Icons.bolt_rounded,color:Colors.white,onTap:opening?null:()=>_open(PracticeKind.daily))
      ])),
      const SizedBox(height:10),
      PxCard(onTap:opening||due==0?null:()=>_open(PracticeKind.review),child:Row(children:[
        const SizedBox(width:72,height:56,child:ClipRRect(borderRadius:BorderRadius.all(Radius.circular(10)),child:CategoryCover(category:'review'))),const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Smart review',style:Theme.of(context).textTheme.titleLarge),Text(due==0?'You’re caught up!':'$due words due today')])),
        if(due>0)const Icon(Icons.chevron_right)
      ])),
      if(approvals.ids.isEmpty)Padding(padding:const EdgeInsets.only(top:12),child:Text(approvals.invalid?
        'Native illustration configuration is invalid. Visual grading is disabled.':
        'Visual games require reviewed artwork. Listening and spelling are available with an English voice.',style:TextStyle(color:context.subtle,fontSize:12))),
      for(final group in groups.entries)...[
        SectionTitle(group.key),
        for(final k in group.value)...[
          ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:0,vertical:7),
            enabled:!opening&&(!k.needsPictures||approvals.ids.isNotEmpty),
            onTap:opening||(k.needsPictures&&approvals.ids.isEmpty)?null:()=>_open(k),
            leading:SizedBox(width:68,height:52,child:ClipRRect(borderRadius:BorderRadius.circular(10),child:CategoryCover(category:switch(k){
              PracticeKind.listen||PracticeKind.speak=>'listen',
              PracticeKind.tiles||PracticeKind.typing=>'spelling',
              PracticeKind.memory||PracticeKind.lightning||PracticeKind.mixed=>'daily',
              PracticeKind.scene=>'housing',_=>'everyday',
            }))),
            title:Text(k.title,style:const TextStyle(fontWeight:FontWeight.w700)),
            subtitle:Text(k.needsPictures&&approvals.ids.isEmpty?'Requires original illustrations':_description(k)),
            trailing:Icon(k.needsPictures&&approvals.ids.isEmpty?Icons.lock_outline:Icons.chevron_right_rounded,color:context.subtle)),
          const Divider(height:1),
        ],

      ],
      const SizedBox(height:16),const Text('Microphone practice requires an installed offline English speech recognizer.',style:TextStyle(fontSize:12))
    ]);
  }
}
