import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'library_screen.dart';
import 'topic_screen.dart';

/// Calendar day, independent of timezone offsets/DST or process hash seeds.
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
    final due=p.dueWords(repo).length;
    return ListView(key:const PageStorageKey('home'),padding:const EdgeInsets.fromLTRB(20,12,20,24),children:[
      Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Hi, ${p.name.isEmpty?'Explorer':p.name}!',style:Theme.of(context).textTheme.headlineMedium),
        Text('Ready to discover something new?',style:TextStyle(color:context.subtle))
      ])),Text(p.avatar,style:const TextStyle(fontSize:40))]),
      const SizedBox(height:14),
      Wrap(spacing:8,runSpacing:8,children:[
        StatPill(emoji:'🔥',text:'${p.streak} day streak',color:PX.coral),
        StatPill(emoji:'⚡',text:'${p.xp} XP'),
        StatPill(emoji:'⭐',text:'Level ${p.level}',color:PX.primary)
      ]),
      const SizedBox(height:16),
      PxCard(gradient:PX.hero,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('YOUR DAILY ADVENTURE',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.w800,letterSpacing:1)),
        const SizedBox(height:14),
        Row(children:[
          ProgressRing(value:p.todayXp/p.dailyGoal,size:76,color:PX.sun,child:Text('${(p.todayXp/p.dailyGoal*100).clamp(0,100).round()}%',
            style:const TextStyle(color:Colors.white,fontSize:17,fontWeight:FontWeight.w900))),
          const SizedBox(width:16),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(p.goalReached?'Goal reached!':'Today’s goal',style:const TextStyle(color:Colors.white,fontSize:21,fontWeight:FontWeight.w800)),
            Text('${p.todayXp} / ${p.dailyGoal} XP',style:const TextStyle(color:Colors.white))
          ]))
        ]),
        const SizedBox(height:16),
        PxButton(label:'Daily challenge',color:Colors.white,icon:Icons.bolt_rounded,onTap:()=>unawaited(launchPractice(context,PracticeKind.daily)))
      ])),
      const SizedBox(height:12),
      PxCard(onTap:due==0?null:()=>unawaited(launchPractice(context,PracticeKind.review)),child:Row(children:[
        const Icon(Icons.refresh_rounded,color:PX.accent,size:32),const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Smart review',style:TextStyle(fontWeight:FontWeight.w800,fontSize:18)),
          Text(due==0?'You’re caught up!':'$due words ready to revisit')
        ])),if(due>0)const Icon(Icons.chevron_right)
      ])),
      if(today!=null)...[
        const SectionTitle('Word of the day'),
        PxCard(child:Row(children:[
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(today.display,style:Theme.of(context).textTheme.titleLarge),
            Text(repo.topicOfWord(today).title,style:TextStyle(color:context.subtle)),
            TextButton(onPressed:()=>openTopic(context,repo.topicOfWord(today),word:today),child:const Text('Explore word'))
          ])),
          IconButton.filled(tooltip:'Hear word of the day',icon:const Icon(Icons.volume_up_rounded),onPressed:()async{
            final speaker=context.read<Speaker>();p.markSeen(today);await speaker.say(today.speech);
            if(!context.mounted)return;if(!speaker.available)showSnack(context,'English voice unavailable.');
          })
        ]))
      ],
      const SectionTitle('Continue learning'),
      PxCard(onTap:previous==null?onLibrary:()=>openTopic(context,previous),child:Row(children:[
        Text(previous?.emoji??'📖',style:const TextStyle(fontSize:32)),const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(previous?.title??'Start exploring',style:Theme.of(context).textTheme.titleLarge),
          const SizedBox(height:6),
          if(previous!=null)LinearProgressIndicator(value:p.topicFraction(previous))else const Text('Choose your first topic')
        ])),const Icon(Icons.chevron_right)
      ])),
      SectionTitle('Explore worlds',action:'See all',onAction:onLibrary),
      SizedBox(height:152,child:ListView.separated(scrollDirection:Axis.horizontal,itemCount:repo.units.length,
        separatorBuilder:(_,_)=>const SizedBox(width:10),itemBuilder:(context,i){
          final u=repo.units[i];return SizedBox(width:150,child:PxCard(color:Color.alphaBlend(u.color.withValues(alpha: .14),context.cardColor),
            onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>UnitScreen(unit:u))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              Text(u.emoji,style:const TextStyle(fontSize:28)),const SizedBox(height:4),
              Expanded(child:Text(u.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800))),
              Text('${u.topicIds.length} topics',style:TextStyle(color:context.subtle,fontSize:12)),
              const SizedBox(height:6),LinearProgressIndicator(value:p.unitFraction(repo,u),color:PX.primary)
            ])));
        })),
      const SizedBox(height:10),
      Text('${repo.wordCount} entries • ${repo.topics.length} topics • ${repo.units.length} units',textAlign:TextAlign.center,style:TextStyle(color:context.subtle))
    ]);
  }
}
