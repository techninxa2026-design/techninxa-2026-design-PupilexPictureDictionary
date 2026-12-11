import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/motion.dart';
import '../worlds/kitchen_screen.dart';
import '../widgets/picture_crop.dart';
import '../widgets/cover_art.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../illustrations/vector_art.dart';
import '../widgets/common.dart';
import 'guided_lesson_screen.dart';
import 'library_screen.dart';
import 'topic_screen.dart';

Word? wordOfDay(Repository repo,DateTime date){
  if(repo.allWords.isEmpty)return null;
  final day=DateTime.utc(date.year,date.month,date.day).difference(DateTime.utc(2000)).inDays;
  return repo.allWords[day%repo.allWords.length];
}
class HomeScreen extends StatelessWidget{
  final VoidCallback onLibrary;
  const HomeScreen({super.key,required this.onLibrary});
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),p=context.watch<ProgressStore>(),theme=Theme.of(context);
    final featured=recommendedWorld(repo,p),today=wordOfDay(repo,DateTime.now());
    final due=p.dueWords(repo).length,scheme=theme.colorScheme;
    final worlds=meshWorldTopicIds.where((id)=>id!=featured?.id).map(repo.topicOrNull).whereType<Topic>().where((t)=>t.words.isNotEmpty).toList();
    final goal=(p.todayXp/p.dailyGoal).clamp(0.0,1.0).toDouble();
    return CustomScrollView(key:const PageStorageKey('home'),slivers:[
      SliverPadding(padding:const EdgeInsets.fromLTRB(20,10,20,28),sliver:SliverList(delegate:SliverChildListDelegate([
        Text(p.name.isEmpty?'Ready to explore?':'Hello, '+p.name+'.',style:theme.textTheme.headlineMedium),
        const SizedBox(height:8),
        Row(children:[
          Icon(Icons.local_fire_department_rounded,color:context.isDark?PX.sun:PX.coral,size:20),
          const SizedBox(width:5),Expanded(child:Text('${p.streak} day streak',style:const TextStyle(fontWeight:FontWeight.w600))),
          Text(p.goalReached?'Goal reached':'${p.todayXp} / ${p.dailyGoal} XP today',style:TextStyle(color:context.subtle,fontWeight:FontWeight.w600,fontSize:12)),
        ]),
        const SizedBox(height:8),MotionProgress(value:goal,minHeight:5,borderRadius:BorderRadius.circular(6)),
        if(featured!=null)...[
          const SizedBox(height:22),
          Row(children:[Expanded(child:Text('Your next adventure',style:theme.textTheme.titleLarge)),Text('DISCOVER · RECALL',style:TextStyle(color:scheme.primary,fontSize:10,fontWeight:FontWeight.w800,letterSpacing:.6))]),
          const SizedBox(height:10),
          _WorldMission(topic:featured),
          const SizedBox(height:8),
          TextButton.icon(onPressed:()=>openTopic(context,featured),icon:const Icon(Icons.explore_outlined),label:const Text('Explore this world freely')),
        ],
        if(worlds.isNotEmpty)...[
          const SectionTitle('Explore 3D worlds'),
          SizedBox(height:170,child:ListView.separated(
            scrollDirection:Axis.horizontal,itemCount:worlds.length,
            separatorBuilder:(_,__)=>const SizedBox(width:10),
            itemBuilder:(context,index){
              final world=worlds[index];
              return SizedBox(width:150,child:PxCard(
                onTap:()=>openTopic(context,world),padding:const EdgeInsets.all(8),
                child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                  Expanded(child:ClipRRect(borderRadius:BorderRadius.circular(12),child:TopicCover(topic:world))),
                  const SizedBox(height:8),Text(world.title,maxLines:2,overflow:TextOverflow.ellipsis,style:theme.textTheme.titleSmall),
                ]),
              ));
            })),
        ],
        const SectionTitle('Keep it fresh'),
        _HomeAction(art:'review',title:'Smart review',detail:due==0?'You’re caught up!':'$due words ready to revisit',onTap:due==0?null:()=>unawaited(launchPractice(context,PracticeKind.review))),
        const Divider(height:1),
        _HomeAction(art:'daily',title:'Daily challenge',detail:p.goalReached?'Daily goal reached':'A mix of familiar and new words',onTap:()=>unawaited(launchPractice(context,PracticeKind.daily))),
        if(today!=null)...[
          const SectionTitle('Word of the day'),
          Row(children:[
            WordThumb(topic:repo.topicOfWord(today),word:today,size:74),
            const SizedBox(width:14),
            Expanded(child:InkWell(borderRadius:BorderRadius.circular(12),onTap:()=>openTopic(context,repo.topicOfWord(today),word:today),
              child:Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(today.display,style:theme.textTheme.titleLarge),
                const SizedBox(height:4),Text(repo.topicOfWord(today).title+(hasVectorArt(today)?'':' · Audio and text'),style:TextStyle(color:context.subtle)),
              ])))),
            IconButton.filledTonal(tooltip:'Hear word of the day',icon:const Icon(Icons.volume_up_rounded),
              onPressed:()async{final speaker=context.read<Speaker>();p.markSeen(today);await speaker.say(today.speech);
                if(!context.mounted)return;if(!speaker.available)showSnack(context,'English voice unavailable.');}),
          ]),
        ],
        SectionTitle('Browse the dictionary',action:'See all',onAction:onLibrary),
        LayoutBuilder(builder:(context,box){
          final columns=box.maxWidth>=650?3:2,width=(box.maxWidth-(columns-1)*12)/columns;
          // Home is a starting point, not a duplicate of the full library.
          return Wrap(spacing:12,runSpacing:12,children:[for(final u in repo.units.take(4))
            SizedBox(width:width,child:IllustratedUnitCard(unit:u))]);
        }),
        const SizedBox(height:12),
        OutlinedButton.icon(onPressed:onLibrary,icon:const Icon(Icons.grid_view_rounded),label:const Text('All learning worlds')),
      ])))
    ]);
  }
}
class _WorldMission extends StatelessWidget{
  final Topic topic;
  const _WorldMission({required this.topic});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),theme=Theme.of(context),scheme=theme.colorScheme;
    final words=planGuidedWords(topic,p),stats=p.topicStats(topic);
    final n=words.length,illustrated=topic.words.any(hasVectorArt);
    return ClipRRect(borderRadius:BorderRadius.circular(24),child:ColoredBox(color:scheme.primaryContainer,
      child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        SizedBox(height:supportsMeshWorld(topic)?220:124,child:TopicCover(topic:topic)),
        Padding(padding:const EdgeInsets.fromLTRB(16,14,16,16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(topic.title,style:theme.textTheme.headlineMedium?.copyWith(color:scheme.onPrimaryContainer)),
          const SizedBox(height:5),Text(supportsMeshWorld(topic)?'3D discovery · Tap, listen and find':'$n words · Look, listen and remember',style:TextStyle(color:scheme.onPrimaryContainer,fontSize:13)),
          if(!illustrated)Text('Topic preview · audio and text lesson',style:TextStyle(color:scheme.onPrimaryContainer,fontSize:12)),
          const SizedBox(height:12),
          Row(children:[
            Expanded(child:MotionProgress(value:stats.total==0?0:stats.seen/stats.total,minHeight:5,
              borderRadius:BorderRadius.circular(6),backgroundColor:scheme.onPrimaryContainer.withValues(alpha:.12))),
            const SizedBox(width:10),Text('${stats.seen}/${stats.total} explored',style:TextStyle(color:scheme.onPrimaryContainer,fontSize:12))
          ]),
          const SizedBox(height:14),
          PxButton(label:'Start learning',icon:Icons.play_arrow_rounded,onTap:n==0?null:()=>openGuidedLesson(context,topic))
        ]))
      ])));
  }
}
class _HomeAction extends StatelessWidget{
  final String art,title,detail;final VoidCallback? onTap;
  const _HomeAction({required this.art,required this.title,required this.detail,this.onTap});
  @override Widget build(BuildContext context)=>ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:0,vertical:5),
    leading:SizedBox(width:68,height:50,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:ActivityCover(activity:art))),
    title:Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text(detail,style:TextStyle(color:context.subtle)),
    trailing:Icon(onTap==null?Icons.check_circle_outline:Icons.chevron_right_rounded,color:context.subtle),enabled:onTap!=null,onTap:onTap);
}
