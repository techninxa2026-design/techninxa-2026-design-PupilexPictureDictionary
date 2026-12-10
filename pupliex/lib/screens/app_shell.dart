import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'topic_screen.dart';

class AppShell extends StatefulWidget{
  const AppShell({super.key});
  @override State<AppShell> createState()=>_AppShellState();
}
class _AppShellState extends State<AppShell> with WidgetsBindingObserver{
  int tab=0;
  Timer? refresh;
  @override void initState(){
    super.initState();WidgetsBinding.instance.addObserver(this);
    refresh=Timer.periodic(const Duration(minutes:1),(_){if(mounted)setState((){});});
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed&&mounted)setState((){});
  }
  @override void dispose(){refresh?.cancel();WidgetsBinding.instance.removeObserver(this);super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Row(children:[
      Icon(Icons.auto_stories_rounded,color:PX.primary),SizedBox(width:8),
      Text('pupilex',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:-1))
    ])),
    body:SafeArea(child:IndexedStack(index:tab,children:[
      TickerMode(enabled:tab==0,child:HomeScreen(onLibrary:()=>setState(()=>tab=1))),
      TickerMode(enabled:tab==1,child:const LibraryScreen()),
      TickerMode(enabled:tab==2,child:const PracticeOverview()),
      TickerMode(enabled:tab==3,child:ProgressOverview())
    ])),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
      NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Home'),
      NavigationDestination(icon:Icon(Icons.auto_stories_outlined),selectedIcon:Icon(Icons.auto_stories_rounded),label:'Library'),
      NavigationDestination(icon:Icon(Icons.sports_esports_outlined),selectedIcon:Icon(Icons.sports_esports_rounded),label:'Practice'),
      NavigationDestination(icon:Icon(Icons.insights_outlined),selectedIcon:Icon(Icons.insights_rounded),label:'Progress')
    ]));
}
/// Existing seven exercise views plus daily and review sessions. Phase 7 expands
/// this into the dedicated practice hub, flashcards, memory and speech games.
class PracticeOverview extends StatelessWidget{
  const PracticeOverview({super.key});
  @override Widget build(BuildContext context){
    final approvals=context.read<PictureApprovals>(),repo=context.read<Repository>();
    final topics=repo.learnableTopics;
    return ListView(padding:const EdgeInsets.fromLTRB(20,12,20,24),children:[
      Text('Practice studio',style:Theme.of(context).textTheme.headlineMedium),
      Text('Choose a way to strengthen your vocabulary.',style:TextStyle(color:context.subtle)),
      const SizedBox(height:16),
      if(approvals.ids.isEmpty)PxCard(child:Text(approvals.invalid?
        'Picture approval file is invalid. Visual grading is disabled.':
        'Visual games require reviewed artwork. Listening and spelling are available with an English voice.')),
      const SizedBox(height:12),
      for(final k in PracticeKind.values)Padding(padding:const EdgeInsets.only(bottom:10),child:Card(child:ListTile(
        enabled:!k.needsPictures||approvals.ids.isNotEmpty,
        leading:Icon(k.icon,color:PX.primary),title:Text(k.title,style:const TextStyle(fontWeight:FontWeight.w700)),
        subtitle:k.needsPictures&&approvals.ids.isEmpty?const Text('Requires approved pictures'):null,
        trailing:const Icon(Icons.chevron_right),
        onTap:k.needsPictures&&approvals.ids.isEmpty?null:()async{
          if(k==PracticeKind.daily||k==PracticeKind.review){await launchPractice(context,k);return;}
          final selection=await showModalBottomSheet<String>(context:context,isScrollControlled:true,builder:(sheetContext)=>SafeArea(child:SizedBox(
            height:MediaQuery.sizeOf(sheetContext).height*.72,child:Column(children:[
              const Padding(padding:EdgeInsets.all(16),child:Text('Choose a topic',style:TextStyle(fontSize:20,fontWeight:FontWeight.w800))),
              ListTile(leading:const Icon(Icons.public),title:const Text('All topics'),onTap:()=>Navigator.pop(sheetContext,'*')),
              Expanded(child:ListView.builder(itemCount:topics.length,itemBuilder:(ctx,i){
                final Topic t=topics[i];
                return ListTile(title:Text(t.title),subtitle:Text('${t.words.length} words'),onTap:()=>Navigator.pop(sheetContext,t.id));
              }))
            ]))));
          if(!context.mounted||selection==null)return;
          final t=selection=='*'?null:repo.topicOrNull(selection);
          if(selection!='*'&&t==null)return;
          await launchPractice(context,k,topic:t);
        })))
    ]);
  }
}
class ProgressOverview extends StatelessWidget{
  const ProgressOverview({super.key});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),repo=context.read<Repository>();
    return ListView(padding:const EdgeInsets.fromLTRB(20,12,20,24),children:[
      Text('Your learning journey',style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height:16),
      PxCard(gradient:PX.hero,child:Row(children:[
        ProgressRing(value:p.levelFraction,color:PX.sun,size:76,child:Text('${p.level}',style:const TextStyle(fontSize:26,color:Colors.white,fontWeight:FontWeight.w900))),
        const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(p.levelTitle,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:22)),
          Text('${p.xp} XP • ${p.xpForNext-p.xp} to next level',style:const TextStyle(color:Colors.white))
        ]))
      ])),
      const SizedBox(height:12),
      PxCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('${p.wordsSeen} of ${repo.wordCount} explored',style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:8),Text('${p.wordsMastered} mastered • ${p.streak} day streak'),
        Text('${p.dueWords(repo).length} words due for review')
      ])),
      const SectionTitle('Unit progress'),
      for(final u in repo.units)Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(u.title),const SizedBox(height:5),LinearProgressIndicator(value:p.unitFraction(repo,u),borderRadius:BorderRadius.circular(6))
      ])),
      const SectionTitle('Appearance'),
      Wrap(spacing:8,runSpacing:8,children:[for(final mode in ThemeMode.values)
        ChoiceChip(label:Text(mode.name),selected:p.themeMode==mode,onSelected:(_)=>p.updateSettings(theme:mode))]),
      if(p.saveError!=null)const Padding(padding:EdgeInsets.only(top:12),child:Text('Local storage could not be updated.'))
    ]);
  }
}
