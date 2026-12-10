import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/picture_crop.dart';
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
    final featured=previous??repo.learnableTopics.first;
    final unit=repo.unitOfTopic(featured),due=p.dueWords(repo).length;
    final progress=(p.todayXp/p.dailyGoal).clamp(0.0,1.0).toDouble();
    return ListView(key:const PageStorageKey('home'),padding:const EdgeInsets.fromLTRB(20,8,20,24),children:[
      Row(children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('YOUR PICTURE DICTIONARY',style:TextStyle(color:context.subtle,fontSize:11,fontWeight:FontWeight.w800,letterSpacing:1.3)),
        const SizedBox(height:5),Text('Hi, ${p.name.isEmpty?'Explorer':p.name}!',style:Theme.of(context).textTheme.headlineLarge),
        Text('Discover English in pictures.',style:TextStyle(color:context.subtle))
      ])),Container(width:52,height:52,alignment:Alignment.center,decoration:BoxDecoration(
        color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(18)),child:Text(p.avatar,style:const TextStyle(fontSize:29)))]),
      const SizedBox(height:14),
      Wrap(spacing:8,runSpacing:6,children:[StatPill(emoji:'🔥',text:'${p.streak} day streak',color:PX.coral),
        StatPill(emoji:'⚡',text:'${p.xp} XP'),StatPill(emoji:'⭐',text:'Level ${p.level}',color:PX.primary)]),
      const SectionTitle('Continue learning'),
      PxCard(padding:const EdgeInsets.all(10),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        SizedBox(height:190,child:ScenePreview(topic:featured,tint:Colors.white)),
        Padding(padding:const EdgeInsets.fromLTRB(8,12,8,8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(unit.title.toUpperCase(),style:TextStyle(fontSize:11,fontWeight:FontWeight.w800,letterSpacing:.9,color:context.subtle)),
          const SizedBox(height:4),Text(featured.title,style:Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height:6),Text('${featured.words.length} words • ${featured.pages.length} illustrated pages',style:TextStyle(color:context.subtle)),
          const SizedBox(height:10),LinearProgressIndicator(value:p.topicFraction(featured),minHeight:7,borderRadius:BorderRadius.circular(8)),
          const SizedBox(height:12),PxButton(label:previous==null?'Explore this scene':'Continue exploring',icon:Icons.arrow_forward_rounded,onTap:()=>openTopic(context,featured))
        ]))
      ])),
      const SectionTitle('Your daily routine'),
      PxCard(gradient:PX.hero,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[ProgressRing(value:progress,size:64,color:PX.sun,child:Text('${(progress*100).round()}%',style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
          const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(p.goalReached?'Goal reached!':'Today’s goal',style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.w800)),
            Text('${p.todayXp} / ${p.dailyGoal} XP',style:const TextStyle(color:Colors.white))
          ]))]),
        const SizedBox(height:12),PxButton(label:'Daily challenge',color:Colors.white,icon:Icons.bolt_rounded,onTap:()=>unawaited(launchPractice(context,PracticeKind.daily)))
      ])),
      const SizedBox(height:10),PxCard(onTap:due==0?null:()=>unawaited(launchPractice(context,PracticeKind.review)),child:Row(children:[
        const Icon(Icons.refresh_rounded,color:PX.accent,size:30),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text('Smart review',style:Theme.of(context).textTheme.titleLarge),Text(due==0?'You’re caught up!':'$due words ready to revisit')
        ])),if(due>0)const Icon(Icons.chevron_right)])),
      if(today!=null)...[
        const SectionTitle('Word of the day'),
        PxCard(child:Row(children:[
          SizedBox(width:84,height:94,child:today.hasPic?Center(child:WordThumb(topic:repo.topicOfWord(today),word:today,size:84)):ScenePreview(topic:repo.topicOfWord(today),page:today.page)),
          const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(today.display,style:Theme.of(context).textTheme.titleLarge),
            Text(repo.topicOfWord(today).title,style:TextStyle(color:context.subtle)),
            TextButton(onPressed:()=>openTopic(context,repo.topicOfWord(today),word:today),child:const Text('Explore word'))
          ])),IconButton.filled(tooltip:'Hear word of the day',icon:const Icon(Icons.volume_up_rounded),onPressed:()async{
            final speaker=context.read<Speaker>();p.markSeen(today);await speaker.say(today.speech);
            if(!context.mounted)return;if(!speaker.available)showSnack(context,'English voice unavailable.');
          })
        ]))
      ],
      SectionTitle('Explore worlds',action:'See all',onAction:onLibrary),
      SizedBox(height:228,child:ListView.separated(scrollDirection:Axis.horizontal,itemCount:repo.units.length,
        separatorBuilder:(_,_)=>const SizedBox(width:12),itemBuilder:(context,i){
          final u=repo.units[i],t=repo.topicsOf(u).first;
          return SizedBox(width:174,child:PxCard(padding:const EdgeInsets.all(9),onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>UnitScreen(unit:u))),
            child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
              SizedBox(height:104,width:double.infinity,child:ScenePreview(topic:t,tint:Color.alphaBlend(u.color.withValues(alpha:.1),context.cardColor))),
              const SizedBox(height:8),Expanded(child:Text(u.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15))),
              Text('${u.topicIds.length} topics',style:TextStyle(color:context.subtle,fontSize:12)),
              const SizedBox(height:6),LinearProgressIndicator(value:p.unitFraction(repo,u),minHeight:5)
            ])));
        })),
      const SizedBox(height:12),Text('${repo.wordCount} entries • ${repo.topics.length} topics • ${repo.units.length} units',textAlign:TextAlign.center,style:TextStyle(color:context.subtle))
    ]);
  }
}
