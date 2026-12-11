import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/pip_mascot.dart';
import '../widgets/px_button.dart';
import '../widgets/px_progress.dart';
import '../widgets/px_sheet.dart';
import '../widgets/px_tile.dart';
import '../widgets/picture_crop.dart';
import '../worlds/mesh_object.dart';
import 'guided_lesson_screen.dart';
import 'library_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'topic_screen.dart';

Word? wordOfDay(Repository repo,DateTime date){
  if(repo.allWords.isEmpty)return null;
  final day=DateTime.utc(date.year,date.month,date.day).difference(DateTime.utc(2000)).inDays;
  return repo.allWords[day%repo.allWords.length];
}
class HomeScreen extends StatelessWidget{
  final VoidCallback onLibrary;
  final VoidCallback? onProgress;
  const HomeScreen({super.key,required this.onLibrary,this.onProgress});
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),p=context.watch<ProgressStore>();
    final now=DateTime.now(),featured=recommendedWorld(repo,p),today=wordOfDay(repo,now);
    final due=p.dueWords(repo).length,b=Theme.of(context).brightness,ink=PxTokens.ink(b);
    return Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:PxTokens.column),child:CustomScrollView(
      key:const PageStorageKey('home'),slivers:[
        SliverPadding(padding:const EdgeInsets.fromLTRB(20,12,20,24),sliver:SliverList(delegate:SliverChildListDelegate([
          _Enter(index:0,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Row(children:[
              Semantics(label:'Your avatar',child:Container(width:44,height:44,alignment:Alignment.center,
                decoration:BoxDecoration(color:PxTokens.tonal(b),shape:BoxShape.circle),
                child:Text(p.avatar,style:const TextStyle(fontSize:24),textScaler:TextScaler.noScaling))),
              const SizedBox(width:8),
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(p.name.isEmpty?'Hi, Explorer':'Hi, ${p.name}',style:PxText.titleM.copyWith(color:ink)),
                Text('A little learning every day.',style:PxText.bodyM.copyWith(color:PxTokens.secondary(b))),
              ])),
              IconButton(tooltip:'Search',onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SearchScreen())),icon:const Icon(Icons.search_rounded)),
              IconButton(tooltip:'Settings',onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SettingsScreen())),icon:const Icon(Icons.settings_outlined)),
            ]),
            const SizedBox(height:8),
            Wrap(spacing:8,runSpacing:8,children:[
              PxPill(label:'${p.streak} day streak',icon:Icons.local_fire_department_rounded,accent:PxTokens.sun),
              PxPill(label:'${p.xp} XP · Level ${p.level}',icon:Icons.bolt_rounded,accent:PxTokens.mint),
              PxPill(label:p.levelTitle,icon:Icons.star_rounded),
            ]),
          ])),
          const SizedBox(height:16),
          _Enter(index:1,child:_GoalHero(topic:featured)),
          const SizedBox(height:12),
          _Enter(index:2,child:LayoutBuilder(builder:(context,c){
            final large=MediaQuery.textScalerOf(context).scale(15)>23;
            final width=large?c.maxWidth:(c.maxWidth-12)/2;
            return Wrap(spacing:12,runSpacing:12,children:[
              SizedBox(width:width,child:_ActivityTile(
                title:'Review',value:'$due',subtitle:due==0?'You’re caught up!':'Words due',
                icon:Icons.refresh_rounded,color:PxTokens.mint,pulse:due>0,
                onTap:due==0?null:()=>unawaited(launchPractice(context,PracticeKind.review)))),
              SizedBox(width:width,child:_ActivityTile(
                title:'Daily challenge',value:'10',subtitle:'Questions',
                icon:Icons.bolt_rounded,color:PxTokens.sun,shine:true,
                onTap:()=>unawaited(launchPractice(context,PracticeKind.daily)))),
            ]);
          })),
          if(today!=null)...[
            const SizedBox(height:12),
            _Enter(index:3,child:_DailyWord(word:today,topic:repo.topicOfWord(today))),
          ],
          const SizedBox(height:12),
          _Enter(index:4,child:PxTile(onTap:onProgress,semanticLabel:'Open weekly progress',child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Expanded(child:Text('This week',style:PxText.titleM.copyWith(color:ink))),const Icon(Icons.chevron_right_rounded)]),
            const SizedBox(height:12),_WeekStrip(now:now),
          ]))),
          const SizedBox(height:20),
          _Enter(index:5,child:Row(children:[
            Expanded(child:Text('Browse the dictionary',style:PxText.titleL.copyWith(color:ink))),
            TextButton(onPressed:onLibrary,child:const Text('See all')),
          ])),
          const SizedBox(height:8),
          _Enter(index:6,child:SizedBox(height:MediaQuery.textScalerOf(context).scale(15)>23?244:170,child:ListView.separated(
            key:const PageStorageKey('home-units'),scrollDirection:Axis.horizontal,itemCount:repo.units.length,
            separatorBuilder:(_,_)=>const SizedBox(width:12),
            itemBuilder:(context,i)=>_UnitCard(unit:repo.units[i]),
          ))),
          const SizedBox(height:12),
          PxButton(label:'All learning worlds',variant:PxButtonVariant.tonal,icon:Icons.grid_view_rounded,onTap:onLibrary),
        ]))),
      ],
    )));
  }
}
class _Enter extends StatelessWidget{
  final int index;final Widget child;
  const _Enter({required this.index,required this.child});
  @override Widget build(BuildContext context){
    final delay=math.min(7,index)*40;
    return TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),
      duration:PxTokens.motion(context,Duration(milliseconds:320+delay)),
      curve:Interval(delay/(320+delay),1,curve:PxTokens.curveEnter),
      builder:(context,v,c)=>Opacity(opacity:v.clamp(0.0,1.0).toDouble(),child:Transform.translate(offset:Offset(0,12*(1-v)),child:c)),
      child:child);
  }
}
class _GoalHero extends StatelessWidget{
  final Topic? topic;
  const _GoalHero({required this.topic});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>();
    final fraction=(p.todayXp/p.dailyGoal).clamp(0.0,1.0).toDouble();
    final mood=p.goalReached?PipMood.cheer:p.todayXp==0?PipMood.sleepy:PipMood.happy;
    final goalRing=Column(mainAxisSize:MainAxisSize.min,children:[
      PxRing(value:fraction,size:112,color:PxTokens.mint,child:Padding(padding:const EdgeInsets.all(16),
        child:FittedBox(fit:BoxFit.scaleDown,child:Column(mainAxisSize:MainAxisSize.min,children:[
          Text('${p.todayXp}',style:PxText.numeral.copyWith(color:Colors.white)),
          Text('/ ${p.dailyGoal} XP',style:PxText.label.copyWith(color:Colors.white)),
        ])))),
      const SizedBox(height:8),Text('Daily goal',textAlign:TextAlign.center,style:PxText.label.copyWith(color:Colors.white)),
    ]);
    final right=Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Center(child:PipMascot(mood:mood,size:68)),
      if(topic!=null)...[
        Text(topic!.title,textAlign:TextAlign.center,style:PxText.titleM.copyWith(color:Colors.white)),
        const SizedBox(height:8),
        PxButton(label:p.lastTopicId==topic!.id?'Continue: ${topic!.title}':'Start learning',
          color:Colors.white,icon:Icons.play_arrow_rounded,onTap:()=>openGuidedLesson(context,topic!)),
      ]else Text('Choose a topic in the library',textAlign:TextAlign.center,style:PxText.bodyM.copyWith(color:Colors.white)),
    ]);
    return ClipRRect(borderRadius:BorderRadius.circular(PxTokens.lg),child:Stack(children:[
      const Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:PxTokens.indigoGradient))),
      Positioned(right:-24,top:-32,child:IgnorePointer(child:Container(width:124,height:124,decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white.withValues(alpha:.07))))),
      Positioned(left:-28,bottom:-36,child:IgnorePointer(child:Container(width:104,height:104,decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white.withValues(alpha:.06))))),
      Padding(padding:const EdgeInsets.all(16),child:LayoutBuilder(builder:(context,c){
        if(c.maxWidth<250||MediaQuery.textScalerOf(context).scale(15)>23){
          return Column(children:[goalRing,const SizedBox(height:12),right]);
        }
        return Row(children:[goalRing,const SizedBox(width:14),Expanded(child:right)]);
      })),
    ]));
  }
}
class _ActivityTile extends StatefulWidget{
  final String title,value,subtitle;final IconData icon;final Color color;
  final bool pulse,shine;final VoidCallback? onTap;
  const _ActivityTile({required this.title,required this.value,required this.subtitle,required this.icon,required this.color,this.pulse=false,this.shine=false,this.onTap});
  @override State<_ActivityTile> createState()=>_ActivityTileState();
}
class _ActivityTileState extends State<_ActivityTile> with SingleTickerProviderStateMixin{
  late final AnimationController motion=AnimationController(vsync:this,duration:const Duration(milliseconds:700));
  Timer? timer;
  void sync(){
    final enabled=TickerMode.of(context)&&!MediaQuery.disableAnimationsOf(context)&&(widget.pulse||widget.shine);
    if(!enabled){timer?.cancel();timer=null;motion.stop();motion.value=0;return;}
    timer??=Timer.periodic(Duration(seconds:widget.shine?6:4),(_){if(mounted)motion.forward(from:0);});
  }
  @override void didChangeDependencies(){super.didChangeDependencies();sync();}
  @override void didUpdateWidget(covariant _ActivityTile oldWidget){super.didUpdateWidget(oldWidget);sync();}
  @override void dispose(){timer?.cancel();motion.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final text=PxTokens.inkLight;
    final tile=PxTile(onTap:widget.onTap,gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[Color.lerp(widget.color,Colors.white,.36)!,widget.color]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Icon(widget.icon,size:26,color:text),const SizedBox(height:8),
        Text(widget.title,style:PxText.titleM.copyWith(color:text)),
        Text(widget.value,style:PxText.numeral.copyWith(color:text)),
        Text(widget.subtitle,style:PxText.label.copyWith(color:text)),
      ]));
    return AnimatedBuilder(animation:motion,child:tile,builder:(context,c){
      final v=motion.value;
      if(widget.pulse)return Transform.scale(scale:1+.018*math.sin(v*math.pi),child:c);
      if(widget.shine&&motion.isAnimating)return ClipRRect(borderRadius:BorderRadius.circular(PxTokens.lg),child:Stack(children:[
        c!,Positioned.fill(child:IgnorePointer(child:FractionallySizedBox(alignment:Alignment(-1+2*v,0),widthFactor:.30,
          child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:[Colors.transparent,Colors.white.withValues(alpha:.24),Colors.transparent])))))),
      ]));
      return c!;
    });
  }
}
class _DailyWord extends StatelessWidget{
  final Word word;final Topic topic;
  const _DailyWord({required this.word,required this.topic});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),b=Theme.of(context).brightness,ink=PxTokens.ink(b);
    return PxTile(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text('Word of the day',style:PxText.titleM.copyWith(color:ink)),const SizedBox(height:12),
      InkWell(borderRadius:BorderRadius.circular(PxTokens.md),onTap:()=>openTopic(context,topic,word:word),
        child:PictureCrop(topic:topic,word:word,aspect:16/9,ring:true,meshOnly:true)),
      const SizedBox(height:8),
      Row(children:[
        Expanded(child:InkWell(onTap:()=>openTopic(context,topic,word:word),child:Padding(padding:const EdgeInsets.symmetric(vertical:8),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(word.display,style:PxText.titleL.copyWith(color:ink)),
            Text(topic.title+(hasMeshObject(word)?'':' · Audio and text'),style:PxText.bodyM.copyWith(color:PxTokens.secondary(b))),
          ])))),
        IconButton.filled(tooltip:'Hear word of the day',icon:const Icon(Icons.volume_up_rounded),onPressed:()async{
          final speaker=context.read<Speaker>();p.markSeen(word);await speaker.say(word.speech);
          if(context.mounted&&!speaker.available)PxToast.show(context,'English voice unavailable.');
        }),
        IconButton(tooltip:p.isStarred(word.id)?'Remove saved word':'Save word',icon:Icon(p.isStarred(word.id)?Icons.star_rounded:Icons.star_border_rounded),onPressed:()=>p.toggleStar(word)),
      ]),
    ]));
  }
}
class _WeekStrip extends StatelessWidget{
  final DateTime now;
  const _WeekStrip({required this.now});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),b=Theme.of(context).brightness,ink=PxTokens.ink(b);
    final monday=DateTime(now.year,now.month,now.day-now.weekday+1);
    const names=['M','T','W','T','F','S','S'];
    return Row(children:[for(var i=0;i<7;i++)Expanded(child:Builder(builder:(context){
      final d=DateTime(monday.year,monday.month,monday.day+i),key=dayKey(d);
      final active=p.goalDays.contains(key)||(p.xpByDay[key]??0)>0,today=key==dayKey(now);
      return Semantics(label:'$key: ${active?'active':'not active'}${today?', today':''}',child:ExcludeSemantics(child:Column(children:[
        Text(names[i],style:PxText.label.copyWith(color:ink)),const SizedBox(height:6),
        Container(width:26,height:26,alignment:Alignment.center,decoration:BoxDecoration(shape:BoxShape.circle,
          color:active?PxTokens.sun:PxTokens.surface(b),border:Border.all(color:today?ink:PxTokens.outline(b),width:today?2:1)),
          child:active?const Icon(Icons.local_fire_department_rounded,color:PxTokens.inkLight,size:16):null),
      ])));
    }))]);
  }
}
class _UnitCard extends StatelessWidget{
  final Unit unit;
  const _UnitCard({required this.unit});
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),p=context.watch<ProgressStore>();
    final color=Color.lerp(unit.color,Colors.white,.74)!;
    return SizedBox(width:140,child:PxTile(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:[color,Color.lerp(unit.color,Colors.white,.48)!]),onTap:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>UnitScreen(unit:unit))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(unit.emoji,style:const TextStyle(fontSize:34),textScaler:TextScaler.noScaling),
        const SizedBox(height:8),
        Text(unit.title,style:PxText.bodyM.copyWith(color:PxTokens.inkLight),maxLines:3,overflow:TextOverflow.ellipsis),
        const SizedBox(height:8),
        PxProgressBar(value:p.unitFraction(repo,unit)),
      ])));
  }
}
