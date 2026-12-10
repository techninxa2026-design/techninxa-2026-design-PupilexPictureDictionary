import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/picture_crop.dart';
import '../widgets/cover_art.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../illustrations/vector_art.dart';
import '../widgets/common.dart';
import 'library_screen.dart';
import 'topic_screen.dart';

/// Keep the date-based word selection stable across process restarts.
Word? wordOfDay(Repository repo,DateTime date){
  if(repo.allWords.isEmpty)return null;
  final day=DateTime.utc(date.year,date.month,date.day).difference(DateTime.utc(2000)).inDays;
  return repo.allWords[day%repo.allWords.length];
}
class HomeScreen extends StatelessWidget{
  final VoidCallback onLibrary;
  const HomeScreen({super.key,required this.onLibrary});
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),p=context.watch<ProgressStore>();
    final previous=repo.topicOrNull(p.lastTopicId),today=wordOfDay(repo,DateTime.now());
    final featured=previous??repo.learnableTopics.first;
    final stats=p.topicStats(featured),due=p.dueWords(repo).length;
    final goal=(p.todayXp/p.dailyGoal).clamp(0.0,1.0).toDouble();
    final scheme=Theme.of(context).colorScheme;
    final available=vectorWords(featured).length;
    return CustomScrollView(key:const PageStorageKey('home'),slivers:[
      SliverPadding(padding:const EdgeInsets.fromLTRB(22,14,22,26),sliver:SliverList(delegate:SliverChildListDelegate([
        Text(p.name.isEmpty?'Ready to explore?':'Hello, '+p.name+'.',style:Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height:6),
        Text('A little English, every day.',style:Theme.of(context).textTheme.bodyLarge?.copyWith(color:context.subtle)),
        const SizedBox(height:22),
        // One quiet, compact status line rather than three competing badges.
        Row(children:[
          Icon(Icons.local_fire_department_rounded,color:context.isDark?PX.sun:PX.coral,size:22),
          const SizedBox(width:5),Expanded(child:Text('${p.streak} day streak',style:const TextStyle(fontWeight:FontWeight.w600))),
          Icon(Icons.bolt_rounded,color:scheme.primary,size:20),const SizedBox(width:4),
          Text('${p.xp} XP',style:const TextStyle(fontWeight:FontWeight.w700)),
        ]),
        const SizedBox(height:12),
        Row(children:[Expanded(child:LinearProgressIndicator(value:goal,minHeight:5,borderRadius:BorderRadius.circular(6))),
          const SizedBox(width:12),Text('${p.todayXp}/${p.dailyGoal} XP today',style:TextStyle(color:context.subtle,fontSize:12))]),
        const SizedBox(height:28),
        Text(previous==null?'Your first lesson':'Pick up where you left off',style:Theme.of(context).textTheme.titleLarge),
        const SizedBox(height:12),
        // Editorial lesson feature: art, title, progress, one clear action.
        ClipRRect(borderRadius:BorderRadius.circular(22),child:ColoredBox(color:scheme.primaryContainer,
          child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            SizedBox(height:188,child:Padding(padding:const EdgeInsets.all(8),child:ClipRRect(borderRadius:BorderRadius.circular(16),child:TopicCover(topic:featured)))),
            Padding(padding:const EdgeInsets.fromLTRB(19,16,19,20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(repo.unitOfTopic(featured).title+(available==0?' · Category preview':''),style:TextStyle(color:scheme.onPrimaryContainer,fontSize:13,fontWeight:FontWeight.w600)),
              const SizedBox(height:4),Text(featured.title,style:Theme.of(context).textTheme.headlineMedium?.copyWith(color:scheme.onPrimaryContainer)),
              const SizedBox(height:8),Text('${stats.seen} of ${stats.total} words explored',style:TextStyle(color:scheme.onPrimaryContainer)),
              const SizedBox(height:10),LinearProgressIndicator(value:p.topicFraction(featured),minHeight:5,borderRadius:BorderRadius.circular(5),backgroundColor:scheme.onPrimaryContainer.withValues(alpha:.13)),
              const SizedBox(height:16),PxButton(label:previous==null?'Start exploring':'Continue learning',icon:Icons.arrow_forward_rounded,onTap:()=>openTopic(context,featured))
            ]))
          ]))),
        const SectionTitle('Practice today'),
        _HomeAction(art:'daily',title:'Daily challenge',detail:p.goalReached?'Daily goal reached':'A short session toward your goal',
          onTap:()=>unawaited(launchPractice(context,PracticeKind.daily))),
        const Divider(height:1),
        _HomeAction(art:'review',title:'Smart review',detail:due==0?'You’re caught up!':'$due words ready to revisit',
          onTap:due==0?null:()=>unawaited(launchPractice(context,PracticeKind.review))),
        if(today!=null)...[
          const SectionTitle('Word of the day'),
          Row(children:[
            if(hasVectorArt(today))WordThumb(topic:repo.topicOfWord(today),word:today,size:78)
            else SizedBox(width:78,height:78,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:CategoryCover(category:repo.topicOfWord(today).unitId))),
            const SizedBox(width:14),
            Expanded(child:InkWell(borderRadius:BorderRadius.circular(12),onTap:()=>openTopic(context,repo.topicOfWord(today),word:today),
              child:Padding(padding:const EdgeInsets.symmetric(vertical:10),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text(today.display,style:Theme.of(context).textTheme.titleLarge),
                const SizedBox(height:4),Text(repo.topicOfWord(today).title+(hasVectorArt(today)?'':' · Category preview'),style:TextStyle(color:context.subtle)),
              ])))),
            IconButton.filledTonal(tooltip:'Hear word of the day',icon:const Icon(Icons.volume_up_rounded),onPressed:()async{
              final speaker=context.read<Speaker>();p.markSeen(today);await speaker.say(today.speech);
              if(!context.mounted)return;if(!speaker.available)showSnack(context,'English voice unavailable.');
            })
          ]),
        ],
        SectionTitle('Browse the dictionary',action:'See all',onAction:onLibrary),
        LayoutBuilder(builder:(context,box){
          final columns=box.maxWidth>=650?3:2;
          final width=(box.maxWidth-(columns-1)*12)/columns;
          return Wrap(spacing:12,runSpacing:12,children:[for(final u in repo.units)
            SizedBox(width:width,child:IllustratedUnitCard(unit:u))]);
        }),
        const SizedBox(height:12),
        OutlinedButton.icon(onPressed:onLibrary,icon:const Icon(Icons.grid_view_rounded),label:const Text('All learning worlds')),
      ])))
    ]);
  }
}
class _HomeAction extends StatelessWidget{
  final String art,title,detail;final VoidCallback? onTap;
  const _HomeAction({required this.art,required this.title,required this.detail,this.onTap});
  @override Widget build(BuildContext context){
    final scheme=Theme.of(context).colorScheme;
    return ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:0,vertical:7),
      leading:SizedBox(width:70,height:52,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:CategoryCover(category:art))),
      title:Text(title,style:const TextStyle(fontWeight:FontWeight.w700)),
      subtitle:Text(detail,style:TextStyle(color:context.subtle)),
      trailing:onTap==null?Icon(Icons.check_circle_outline,color:scheme.primary):Icon(Icons.chevron_right_rounded,color:context.subtle),
      enabled:onTap!=null,onTap:onTap);
  }
}
