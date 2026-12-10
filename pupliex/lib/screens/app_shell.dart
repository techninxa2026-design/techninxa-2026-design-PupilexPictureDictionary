import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';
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
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Row(children:[
      Icon(Icons.auto_stories_rounded,color:PX.primary),SizedBox(width:8),
      Text('pupilex',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:-1))
    ]),actions:[IconButton(tooltip:'Search',icon:const Icon(Icons.search),onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SearchScreen()))),
      IconButton(tooltip:'App settings',icon:const Icon(Icons.settings_outlined),onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SettingsScreen())))]),
    body:SafeArea(child:IndexedStack(index:tab,children:[
      TickerMode(enabled:tab==0,child:HomeScreen(onLibrary:()=>setState(()=>tab=1))),
      TickerMode(enabled:tab==1,child:const LibraryScreen()),
      TickerMode(enabled:tab==2,child:const PracticeHubScreen()),
      TickerMode(enabled:tab==3,child:ProgressScreen(asOf:DateTime.now()))
    ])),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
      NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Home'),
      NavigationDestination(icon:Icon(Icons.auto_stories_outlined),selectedIcon:Icon(Icons.auto_stories_rounded),label:'Library'),
      NavigationDestination(icon:Icon(Icons.sports_esports_outlined),selectedIcon:Icon(Icons.sports_esports_rounded),label:'Practice'),
      NavigationDestination(icon:Icon(Icons.insights_outlined),selectedIcon:Icon(Icons.insights_rounded),label:'Progress')
    ]));
}
