import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models.dart';
import '../core/repository.dart';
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
            return ListTile(leading:Text(t.emoji),title:Text(t.title),subtitle:Text('${t.words.length} words'),onTap:()=>Navigator.pop(sheet,t.id));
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
    final approvals=context.read<PictureApprovals>();
    return ListView(padding:const EdgeInsets.fromLTRB(20,12,20,24),children:[
      Text('Practice studio',style:Theme.of(context).textTheme.headlineMedium),
      Text('Choose a way to strengthen your vocabulary.',style:TextStyle(color:context.subtle)),
      const SizedBox(height:16),
      if(approvals.ids.isEmpty)PxCard(child:Text(approvals.invalid?
        'Picture approval file is invalid. Visual grading is disabled.':
        'Visual games require reviewed artwork. Listening and spelling are available with an English voice.')),
      const SizedBox(height:12),
      LayoutBuilder(builder:(context,c){
        final columns=c.maxWidth>=560?3:2;
        final width=(c.maxWidth-10*(columns-1))/columns;
        return Wrap(spacing:10,runSpacing:10,children:[
          for(final k in PracticeKind.values)SizedBox(width:width,child:PxCard(
            color:Color.alphaBlend(PX.primary.a(.045),context.cardColor),
            onTap:opening||(k.needsPictures&&approvals.ids.isEmpty)?null:()=>_open(k),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Icon(k.icon,color:PX.primary,size:30),const SizedBox(height:8),
              Text(k.title,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:17)),
              const SizedBox(height:6),
              Text(k.needsPictures&&approvals.ids.isEmpty?'Requires approved pictures':_description(k),style:TextStyle(color:context.subtle,fontSize:13))
            ])))
        ]);
      }),
      const SizedBox(height:10),
      const Text('Microphone practice requires an installed offline English speech recognizer.',style:TextStyle(fontSize:12))
    ]);
  }
}
