import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'practice_hub_screen.dart';
import 'progress_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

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
  void _select(int i){if(i!=tab)setState(()=>tab=i);}
  static const _labels=['Home','Library','Practice','Progress'];
  static const _icons=[Icons.home_outlined,Icons.auto_stories_outlined,Icons.sports_esports_outlined,Icons.insights_outlined];
  static const _selected=[Icons.home_rounded,Icons.auto_stories_rounded,Icons.sports_esports_rounded,Icons.insights_rounded];
  @override Widget build(BuildContext context){
    final content=IndexedStack(index:tab,children:[
      TickerMode(enabled:tab==0,child:PageArrival(active:tab==0,child:HomeScreen(onLibrary:()=>_select(1)))),
      TickerMode(enabled:tab==1,child:PageArrival(active:tab==1,child:const LibraryScreen())),
      TickerMode(enabled:tab==2,child:PageArrival(active:tab==2,child:const PracticeHubScreen())),
      TickerMode(enabled:tab==3,child:PageArrival(active:tab==3,child:ProgressScreen(asOf:DateTime.now())))
    ]);
    return Scaffold(
    appBar:AppBar(title:Row(children:[
      Icon(Icons.auto_stories_rounded,color:Theme.of(context).colorScheme.primary,size:25),const SizedBox(width:9),
      Flexible(child:Text(tab==0?'pupilex':switch(tab){1=>'Dictionary',2=>'Activities',_=>'Your progress'},maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w700,letterSpacing:-.5)))
    ]),actions:[IconButton(tooltip:'Search',icon:const Icon(Icons.search),onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SearchScreen()))),
      IconButton(tooltip:'Settings',icon:const Icon(Icons.settings_outlined),onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SettingsScreen())))]),
    body:SafeArea(bottom:false,child:content),
    bottomNavigationBar:SafeArea(top:false,minimum:const EdgeInsets.fromLTRB(14,6,14,10),
      child:Center(heightFactor:1,child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:560),
        child:DecoratedBox(decoration:BoxDecoration(
          color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(26),
          boxShadow:[BoxShadow(color:Theme.of(context).colorScheme.shadow.withValues(alpha:.09),blurRadius:18,offset:const Offset(0,4))]),
          child:Material(color:Theme.of(context).colorScheme.surface,clipBehavior:Clip.antiAlias,
            shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(26),side:BorderSide(color:Theme.of(context).colorScheme.outlineVariant)),
            child:NavigationBar(key:const ValueKey('ocean-bottom-navigation'),selectedIndex:tab,onDestinationSelected:_select,
              animationDuration:MediaQuery.disableAnimationsOf(context)?Duration.zero:const Duration(milliseconds:220),
              labelBehavior:NavigationDestinationLabelBehavior.alwaysShow,
              destinations:[for(var i=0;i<_labels.length;i++)NavigationDestination(icon:Icon(_icons[i]),selectedIcon:Icon(_selected[i]),label:_labels[i])])))))));
  }
}
