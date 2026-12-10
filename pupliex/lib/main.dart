import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/models.dart';
import 'core/repository.dart';
import 'core/theme.dart';
import 'core/progress_store.dart';
import 'core/audio.dart';
import 'core/quiz.dart';
import 'screens/session_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final repo=await Repository.load();
    final progress=await ProgressStore.load();
    final speaker=Speaker(progress);
    await speaker.init();
    runApp(Pupilex(repo:repo,progress:progress,speaker:speaker));
  } catch (_) {
    runApp(const ResourceSetup());
  }
}

class ResourceSetup extends StatelessWidget {
  const ResourceSetup({super.key});
  @override Widget build(BuildContext context)=>MaterialApp(
    debugShowCheckedModeBanner:false,title:'Pupilex',theme:buildTheme(Brightness.light),
    home:Scaffold(body:SafeArea(child:Center(child:SingleChildScrollView(
      padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
        const Icon(Icons.folder_open_rounded,size:64,color:PX.primary),
        const SizedBox(height:16),
        Text('Set up your picture dictionary',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height:12),
        const Text('The authorized local dataset or an illustration is missing or could not be loaded. Follow PHASE2_SETUP.md in the project, then rebuild the app.',textAlign:TextAlign.center),
      ]),
    )))));
}

class Pupilex extends StatefulWidget {
  final Repository repo;
  final ProgressStore progress;
  final Speaker speaker;
  const Pupilex({super.key,required this.repo,required this.progress,required this.speaker});
  @override State<Pupilex> createState()=>_PupilexState();
}
class _PupilexState extends State<Pupilex> with WidgetsBindingObserver {
  @override void initState(){super.initState();WidgetsBinding.instance.addObserver(this);}
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.inactive||state==AppLifecycleState.paused||state==AppLifecycleState.detached){
      unawaited(widget.progress.flush());unawaited(widget.speaker.stop());
    }
  }
  @override void dispose(){WidgetsBinding.instance.removeObserver(this);unawaited(widget.speaker.stop());super.dispose();}
  @override Widget build(BuildContext context)=>MultiProvider(providers:[
    Provider<Repository>.value(value:widget.repo),
    ChangeNotifierProvider<ProgressStore>.value(value:widget.progress),
    Provider<Speaker>.value(value:widget.speaker),
  ],child:Consumer<ProgressStore>(builder:(context,p,_)=>MaterialApp(
    title:'Pupilex – Picture Dictionary',debugShowCheckedModeBanner:false,
    theme:buildTheme(Brightness.light),darkTheme:buildTheme(Brightness.dark),
    themeMode:p.themeMode,home:p.onboarded?const FoundationShell():const OnboardingScreen(),
  )));
}

class OnboardingScreen extends StatefulWidget {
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
    padding:const EdgeInsets.all(24),children:[
      const SizedBox(height:24),
      const Center(child:Icon(Icons.auto_stories_rounded,size:76,color:PX.primary)),
      const SizedBox(height:16),
      Text('Hello, explorer!',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineLarge),
      const Text('See it. Say it. Play it. Remember it.',textAlign:TextAlign.center),
      const SizedBox(height:28),
      TextField(controller:name,maxLength:40,textCapitalization:TextCapitalization.words,
        decoration:const InputDecoration(labelText:'Your name (optional)',prefixIcon:Icon(Icons.person_outline))),
      const SizedBox(height:16),
      Text('Choose your learning buddy',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:8),
      Wrap(spacing:8,runSpacing:8,children:[for(final a in ['🦊','🐼','🐱','🐸','🐯','🦉'])
        ChoiceChip(label:Text(a,style:const TextStyle(fontSize:28)),selected:avatar==a,onSelected:(_)=>setState(()=>avatar=a))]),
      const SizedBox(height:20),
      Text('Your daily goal',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:8),
      Wrap(spacing:8,runSpacing:8,children:[for(final g in [30,50,100,200])
        ChoiceChip(label:Text('$g XP'),selected:goal==g,onSelected:(_)=>setState(()=>goal=g))]),
      const SizedBox(height:24),
      FilledButton(onPressed:saving?null:()async{
        setState(()=>saving=true);
        final p=context.read<ProgressStore>();
        p.completeOnboarding(name:name.text.isEmpty?'Explorer':name.text,avatar:avatar,goal:goal);
        await p.flush();
        if(!context.mounted)return;
        if(p.saveError!=null)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Profile could not be saved.')));
      },child:const Text('Start exploring')),
      const SizedBox(height:8),
      const Text('No account required. Your learning data stays on your device.',textAlign:TextAlign.center)
    ])));
}

class FoundationShell extends StatefulWidget{
  const FoundationShell({super.key});
  @override State<FoundationShell> createState()=>_FoundationShellState();
}
class _FoundationShellState extends State<FoundationShell>{
  int tab=0;
  @override Widget build(BuildContext context){
    return Scaffold(appBar:AppBar(title:const Row(children:[
      Icon(Icons.auto_stories_rounded,color:PX.primary),SizedBox(width:8),
      Text('pupilex',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:-1))
    ])),body:SafeArea(child:IndexedStack(index:tab,children:[
      _Home(onLibrary:()=>setState(()=>tab=1)),const _Library(),const _Progress()
    ])),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),
      destinations:const [
        NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Home'),
        NavigationDestination(icon:Icon(Icons.auto_stories_outlined),selectedIcon:Icon(Icons.auto_stories_rounded),label:'Library'),
        NavigationDestination(icon:Icon(Icons.insights_outlined),selectedIcon:Icon(Icons.insights_rounded),label:'Progress')
      ]));
  }
}

void _openTopic(BuildContext context,Topic topic){
  context.read<ProgressStore>().openTopic(topic.id);
  Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>_TopicScreen(topic:topic)));
}
class _Home extends StatelessWidget{
  const _Home({required this.onLibrary});
  final VoidCallback onLibrary;
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),p=context.watch<ProgressStore>();
    final previous=repo.topicOrNull(p.lastTopicId);
    return ListView(padding:const EdgeInsets.all(20),children:[
      Text('Hi, ${p.name}! ${p.avatar}',style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height:8),const Text('Your English picture world awaits.'),
      const SizedBox(height:20),
      Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(gradient:PX.hero,borderRadius:BorderRadius.circular(24)),
        child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('DAILY GOAL',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.w700,letterSpacing:1.2)),
          const SizedBox(height:8),
          Text('${p.todayXp} / ${p.dailyGoal} XP',style:const TextStyle(color:Colors.white,fontSize:26,fontWeight:FontWeight.w800)),
          const SizedBox(height:12),
          LinearProgressIndicator(value:(p.todayXp/p.dailyGoal).clamp(0,1).toDouble(),minHeight:8,borderRadius:BorderRadius.circular(8),color:PX.sun,backgroundColor:Colors.white24),
          const SizedBox(height:16),
          FilledButton.tonal(onPressed:previous==null?onLibrary:()=>_openTopic(context,previous),child:Text(previous==null?'Explore the library':'Continue learning'))
        ])),
      const SizedBox(height:20),
      Card(child:ListTile(leading:const Icon(Icons.bolt_rounded,color:PX.primary),title:const Text('Daily challenge'),
        subtitle:const Text('Practice up to ten personalized words'),trailing:const Icon(Icons.chevron_right),
        onTap:(){
          final engine=SessionBuilder(repo,p,audioAvailable:context.read<Speaker>().available);
          Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>SessionScreen(
            builder:engine,questions:()=>engine.dailyChallenge(),title:'Daily challenge')));
        })),
      const SizedBox(height:20),
      Text('Your picture dictionary',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:12),
      Card(child:ListTile(leading:const Icon(Icons.collections_bookmark_outlined),title:Text('${repo.wordCount} vocabulary entries'),subtitle:Text('${repo.units.length} units • ${repo.topics.length} topics'),trailing:const Icon(Icons.chevron_right),onTap:onLibrary)),
      const SizedBox(height:12),
      Card(child:ListTile(leading:const Icon(Icons.bookmark_outline),title:Text('${p.starredWords(repo).length} saved words'),subtitle:const Text('Revisit your personal collection'),onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const _SavedScreen()))))
    ]);
  }
}

class _Library extends StatelessWidget{
  const _Library();
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>();
    return ListView.separated(padding:const EdgeInsets.all(20),itemCount:repo.units.length,
      separatorBuilder:(_,_)=>const SizedBox(height:12),itemBuilder:(context,index){
        final u=repo.units[index];
        return Card(child:ExpansionTile(
          leading:CircleAvatar(backgroundColor:u.color.a(.2),child:Text(u.emoji,style:const TextStyle(fontSize:24))),
          title:Text(u.title,style:const TextStyle(fontWeight:FontWeight.w700)),
          subtitle:Text('${u.topicIds.length} topics'),
          children:[for(final t in repo.topicsOf(u))ListTile(title:Text(t.title),subtitle:Text('${t.words.length} entries'),trailing:const Icon(Icons.chevron_right),onTap:()=>_openTopic(context,t))]
        ));
      });
  }
}
class _TopicScreen extends StatefulWidget{
  const _TopicScreen({required this.topic});final Topic topic;
  @override State<_TopicScreen> createState()=>_TopicScreenState();
}
class _TopicScreenState extends State<_TopicScreen>{
  int page=0;
  @override Widget build(BuildContext context){
    final t=widget.topic,p=t.pages[page],words=t.wordsOnPage(page);
    return Scaffold(appBar:AppBar(title:Text(t.title)),body:SafeArea(child:CustomScrollView(slivers:[
      SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
        Card(clipBehavior:Clip.antiAlias,child:AspectRatio(aspectRatio:p.aspect,child:InteractiveViewer(
          maxScale:4,child:Image.asset(p.asset,fit:BoxFit.contain,gaplessPlayback:true,cacheWidth:1100,
            errorBuilder:(context,error,stackTrace)=>const Center(child:Text('Illustration unavailable')))))),
        if(t.pages.length>1)Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
          IconButton(tooltip:'Previous page',onPressed:page>0?()=>setState(()=>page--):null,icon:const Icon(Icons.arrow_back)),
          Text('${page+1} / ${t.pages.length}'),
          IconButton(tooltip:'Next page',onPressed:page<t.pages.length-1?()=>setState(()=>page++):null,icon:const Icon(Icons.arrow_forward))
        ]),
        if(words.isEmpty)const Padding(padding:EdgeInsets.all(12),child:Text('Illustration reference page — no extracted words.'))
      ]))),
      SliverPadding(padding:const EdgeInsets.fromLTRB(16,0,16,16),sliver:SliverList(
        delegate:SliverChildBuilderDelegate((context,i)=>_WordRow(word:words[i]),childCount:words.length)))
    ])));
  }
}
class _WordRow extends StatelessWidget{
  const _WordRow({required this.word});final Word word;
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),speaker=context.read<Speaker>();
    return Card(child:ListTile(title:Text(word.display),subtitle:Text(word.kind),
      leading:IconButton(tooltip:'Hear ${word.text}',icon:const Icon(Icons.volume_up_outlined),onPressed:()async{
        p.markSeen(word);await speaker.say(word.speech);
        if(!context.mounted)return;
        if(!speaker.available)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('English audio is unavailable. Check Android voice settings.')));
      }),trailing:IconButton(tooltip:p.isStarred(word.id)?'Remove saved word':'Save word',
        icon:Icon(p.isStarred(word.id)?Icons.bookmark:Icons.bookmark_outline),onPressed:()=>p.toggleStar(word))));
  }
}
class _SavedScreen extends StatelessWidget{
  const _SavedScreen();
  @override Widget build(BuildContext context){
    final words=context.watch<ProgressStore>().starredWords(context.read<Repository>());
    return Scaffold(appBar:AppBar(title:const Text('Saved words')),body:words.isEmpty?
      const Center(child:Text('Save words from the library to review them here.')):
      ListView.builder(padding:const EdgeInsets.all(16),itemCount:words.length,itemBuilder:(context,i)=>_WordRow(word:words[i])));
  }
}
class _Progress extends StatelessWidget{
  const _Progress();
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),repo=context.read<Repository>();
    return ListView(padding:const EdgeInsets.all(20),children:[
      Text('Your learning journey',style:Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height:16),
      Card(child:ListTile(leading:const Icon(Icons.bolt),title:Text('${p.xp} XP'),subtitle:Text('${p.wordsSeen} of ${repo.wordCount} words explored'))),
      const SizedBox(height:12),
      Card(child:ListTile(leading:const Icon(Icons.emoji_events_outlined),title:Text('${p.wordsMastered} words mastered'),subtitle:Text('${p.dueWords(repo).length} words due for review'))),
      const SizedBox(height:20),Text('Appearance',style:Theme.of(context).textTheme.titleLarge),
      const SizedBox(height:10),
      Wrap(spacing:8,runSpacing:8,children:[for(final mode in ThemeMode.values)
        ChoiceChip(label:Text(mode.name),selected:p.themeMode==mode,onSelected:(_)=>p.updateSettings(theme:mode))]),
      const SizedBox(height:16),
      if(p.saveError!=null)const Text('Local storage could not be updated. Check available device storage.')
    ]);
  }
}
