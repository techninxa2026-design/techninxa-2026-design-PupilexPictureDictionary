import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart' show TickerCanceled;
import 'package:provider/provider.dart';
import '../core/progress_store.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/glass_bar.dart';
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
class _AppShellState extends State<AppShell> with WidgetsBindingObserver,SingleTickerProviderStateMixin{
  int tab=0,requested=0;
  bool changing=false;
  Timer? refresh;
  late final AnimationController fade=AnimationController(vsync:this,value:1);
  @override void initState(){
    super.initState();WidgetsBinding.instance.addObserver(this);
    refresh=Timer.periodic(const Duration(minutes:1),(_){if(mounted)setState((){});});
  }
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed&&mounted)setState((){});
  }
  @override void dispose(){refresh?.cancel();fade.dispose();WidgetsBinding.instance.removeObserver(this);super.dispose();}
  Future<void> select(int i)async{
    if(i==requested)return;
    requested=i;
    if(context.read<ProgressStore>().haptics)unawaited(HapticFeedback.selectionClick());
    if(MediaQuery.disableAnimationsOf(context)){fade.stop();fade.value=1;setState(()=>tab=i);return;}
    if(changing)return;
    changing=true;
    try{
      while(mounted&&tab!=requested){
        await fade.animateTo(0,duration:const Duration(milliseconds:150),curve:Curves.easeIn).orCancel;
        if(!mounted)return;
        setState(()=>tab=requested);
        await fade.animateTo(1,duration:PxTokens.short,curve:Curves.easeOut).orCancel;
      }
    }on TickerCanceled{
      if(mounted)fade.value=1;
    }finally{changing=false;}
  }
  static const labels=['Home','Library','Practice','Progress'];
  static const icons=[Icons.home_outlined,Icons.auto_stories_outlined,Icons.sports_esports_outlined,Icons.insights_outlined];
  static const filled=[Icons.home_rounded,Icons.auto_stories_rounded,Icons.sports_esports_rounded,Icons.insights_rounded];
  void search()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SearchScreen()));
  void settings()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SettingsScreen()));
  @override Widget build(BuildContext context){
    final ink=PxTokens.ink(Theme.of(context).brightness);
    final screens=IndexedStack(index:tab,children:[
      TickerMode(enabled:tab==0,child:HomeScreen(onLibrary:()=>unawaited(select(1)),onProgress:()=>unawaited(select(3)))),
      TickerMode(enabled:tab==1,child:const LibraryScreen()),
      TickerMode(enabled:tab==2,child:const PracticeHubScreen()),
      TickerMode(enabled:tab==3,child:ProgressScreen(asOf:DateTime.now())),
    ]);
    final largeText=MediaQuery.textScalerOf(context).scale(13)>19;
    return PopScope(canPop:tab==0,onPopInvokedWithResult:(didPop,result){if(!didPop&&tab!=0)unawaited(select(0));},
      child:Scaffold(
        appBar:tab==0?null:AppBar(title:Text(labels[tab]),actions:[
          IconButton(tooltip:'Search',icon:const Icon(Icons.search_rounded),onPressed:search),
          IconButton(tooltip:'Settings',icon:const Icon(Icons.settings_outlined),onPressed:settings),
        ]),
        body:SafeArea(bottom:false,child:FadeTransition(opacity:fade,child:screens)),
        bottomNavigationBar:SafeArea(top:false,minimum:const EdgeInsets.fromLTRB(16,4,16,8),child:Center(heightFactor:1,
          child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:PxTokens.column),child:GlassBar(
            padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),
            child:LayoutBuilder(builder:(context,c){
              final w=c.maxWidth/4;
              return SizedBox(height:largeText?80:PxTokens.navHeight,child:Stack(alignment:Alignment.center,children:[
                AnimatedPositioned(duration:PxTokens.motion(context,PxTokens.standard),curve:Curves.easeOutCubic,
                  left:tab*w+4,top:4,width:w-8,height:34,child:DecoratedBox(decoration:BoxDecoration(
                    color:PxTokens.indigo,borderRadius:BorderRadius.circular(PxTokens.pill)))),
                Row(children:[for(var i=0;i<4;i++)Expanded(child:Semantics(button:true,selected:tab==i,label:labels[i],
                  child:Tooltip(message:labels[i],child:InkWell(key:ValueKey('nav:${labels[i]}'),borderRadius:BorderRadius.circular(28),
                    enableFeedback:false,onTap:()=>unawaited(select(i)),child:Column(mainAxisAlignment:MainAxisAlignment.start,children:[
                      SizedBox(height:42,child:Icon(tab==i?filled[i]:icons[i],size:26,color:tab==i?Colors.white:ink)),
                      if(tab==i)Flexible(child:Text(labels[i],textAlign:TextAlign.center,style:PxText.label.copyWith(color:ink),maxLines:2,overflow:TextOverflow.ellipsis)),
                    ])))))]),
              ]));
            }),
          )),
        )),
      ),
    );
  }
}
