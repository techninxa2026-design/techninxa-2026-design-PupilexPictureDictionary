import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../widgets/picture_crop.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class OnboardingScreen extends StatefulWidget{
  const OnboardingScreen({super.key});
  @override State<OnboardingScreen> createState()=>_OnboardingScreenState();
}
class _OnboardingScreenState extends State<OnboardingScreen>{
  final name=TextEditingController();
  int goal=50;
  String avatar='🦊';
  bool saving=false;
  @override void dispose(){name.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(body:SafeArea(child:ListView(
    padding:const EdgeInsets.fromLTRB(24,24,24,32),children:[
      PxCard(gradient:PX.hero,child:Column(children:[
        SizedBox(height:148,width:double.infinity,child:ScenePreview(topic:context.read<Repository>().learnableTopics.first,tint:Colors.white)),
        const SizedBox(height:12),
        Text('Hello, explorer!',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineLarge?.copyWith(color:Colors.white)),
        const SizedBox(height:8),
        const Text('See it. Say it. Play it. Remember it.',textAlign:TextAlign.center,style:TextStyle(color:Colors.white))
      ])),
      const SizedBox(height:24),
      TextField(controller:name,maxLength:40,textCapitalization:TextCapitalization.words,
        decoration:const InputDecoration(labelText:'Your name (optional)',prefixIcon:Icon(Icons.person_outline))),
      const SectionTitle('Choose your learning buddy'),
      Wrap(spacing:8,runSpacing:8,children:[for(final a in ['🦊','🐼','🐱','🐸','🐯','🦉'])
        ChoiceChip(label:Text(a,style:const TextStyle(fontSize:28)),selected:avatar==a,onSelected:saving?null:(_)=>setState(()=>avatar=a))]),
      const SectionTitle('Your daily goal'),
      Wrap(spacing:8,runSpacing:8,children:[for(final g in [30,50,100,200])
        ChoiceChip(label:Text('$g XP'),selected:goal==g,onSelected:saving?null:(_)=>setState(()=>goal=g))]),
      const SizedBox(height:24),
      PxButton(label:saving?'Saving…':'Start exploring',icon:Icons.arrow_forward_rounded,onTap:saving?null:()async{
        setState(()=>saving=true);final p=context.read<ProgressStore>();
        p.completeOnboarding(name:name.text.trim().isEmpty?'Explorer':name.text,avatar:avatar,goal:goal);
        await p.flush();
        if(!context.mounted)return;
        if(p.saveError!=null)showSnack(context,'Profile could not be confirmed saved.');
        setState(()=>saving=false);
      }),
      const SizedBox(height:12),
      const Text('No account required. Your learning data stays on your device.',textAlign:TextAlign.center)
    ])));
}
