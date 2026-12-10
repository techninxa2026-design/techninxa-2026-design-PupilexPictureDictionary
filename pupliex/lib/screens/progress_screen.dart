import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'settings_screen.dart';
import 'topic_screen.dart';

List<DateTime> recentDays(DateTime now,{int count=14})=>[
  for(var i=count-1;i>=0;i--)DateTime(now.year,now.month,now.day-i)
];
class ProgressScreen extends StatelessWidget{
  final DateTime? asOf;
  const ProgressScreen({super.key,this.asOf});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),repo=context.read<Repository>();
    final weak=p.weakWords(repo,limit:10),days=recentDays(asOf??DateTime.now());
    return ListView(padding:const EdgeInsets.fromLTRB(20,12,20,24),children:[
      Row(children:[Expanded(child:Text('Your learning journey',style:Theme.of(context).textTheme.headlineLarge)),
        IconButton(tooltip:'Settings',onPressed:()=>Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const SettingsScreen())),icon:const Icon(Icons.settings_outlined))]),
      const SizedBox(height:16),
      PxCard(gradient:PX.hero,child:Row(children:[
        ProgressRing(value:p.levelFraction,color:PX.sun,size:76,child:Text('${p.level}',style:const TextStyle(fontSize:26,color:Colors.white,fontWeight:FontWeight.w900))),
        const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(p.levelTitle,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w800,fontSize:22)),
          Text('${p.xp} XP • ${p.xpForNext-p.xp} to next level',style:const TextStyle(color:Colors.white))
        ]))
      ])),
      const SizedBox(height:12),
      LayoutBuilder(builder:(context,c){
        final cols=MediaQuery.textScalerOf(context).scale(16)>23?1:2,width=(c.maxWidth-10*(cols-1))/cols;
        final stats=[(Icons.auto_stories_outlined,'${p.wordsSeen}','Words explored'),(Icons.check_circle_outline,'${p.wordsMastered}','Words mastered'),
          (Icons.local_fire_department_outlined,'${p.streak}','Day streak • best ${p.bestStreak}'),(Icons.flag_outlined,'${p.sessions}','Sessions completed')];
        return Wrap(spacing:10,runSpacing:10,children:[for(final stat in stats)SizedBox(width:width,child:PxCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Icon(stat.$1,color:Theme.of(context).colorScheme.primary),const SizedBox(height:8),Text(stat.$2,style:Theme.of(context).textTheme.headlineMedium),
          Text(stat.$3,style:TextStyle(color:context.subtle))
        ])))]);
      }),
      const SizedBox(height:8),Text('${p.wordsSeen} of ${repo.wordCount} entries explored • ${p.dueWords(repo).length} due for review',style:TextStyle(color:context.subtle)),
      const SectionTitle('Last 14 days'),
      PxCard(child:LayoutBuilder(builder:(context,c){
        final width=(c.maxWidth-6*6)/7;
        return Wrap(spacing:6,runSpacing:10,children:[
          for(final d in days)SizedBox(width:width,child:Column(children:[
            Semantics(label:'${dayKey(d)}: ${p.goalDays.contains(dayKey(d))?'goal reached':'goal not reached'}, ${p.xpByDay[dayKey(d)]??0} XP',
              child:Container(height:36,alignment:Alignment.center,decoration:BoxDecoration(
                color:p.goalDays.contains(dayKey(d))?PX.good:Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius:BorderRadius.circular(9)),child:Icon(p.goalDays.contains(dayKey(d))?Icons.check:Icons.remove,
                  color:p.goalDays.contains(dayKey(d))?Colors.white:context.subtle,size:18))),
            const SizedBox(height:4),Text('${d.day}',style:const TextStyle(fontSize:12))
          ]))
        ]);
      })),
      const SectionTitle('Achievements'),
      Text('${badgeDefs.where((b)=>p.badges.contains(b.id)).length} / ${badgeDefs.length} unlocked'),
      const SizedBox(height:10),
      LayoutBuilder(builder:(context,c){
        final cols=c.maxWidth>=520?3:2,width=(c.maxWidth-10*(cols-1))/cols;
        return Wrap(spacing:10,runSpacing:10,children:[
          for(final b in badgeDefs)SizedBox(width:width,child:PxCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Row(children:[Text(b.emoji,style:const TextStyle(fontSize:30)),const Spacer(),
              Icon(p.badges.contains(b.id)?Icons.check_circle:Icons.lock_outline,color:p.badges.contains(b.id)?PX.good:context.subtle,size:18)]),
            const SizedBox(height:8),Text(b.title,style:const TextStyle(fontWeight:FontWeight.w800)),
            Text(b.desc,style:TextStyle(color:context.subtle,fontSize:12))
          ])))
        ]);
      }),
      const SectionTitle('Unit progress'),
      for(final u in repo.units)Padding(padding:const EdgeInsets.only(bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[Expanded(child:Text(u.title)),Text('${(p.unitFraction(repo,u)*100).round()}%')]),
        const SizedBox(height:5),LinearProgressIndicator(value:p.unitFraction(repo,u),borderRadius:BorderRadius.circular(6))
      ])),
      const SectionTitle('Weak vocabulary'),
      if(weak.isEmpty)const Text('Words you find difficult will appear here.')
      else ...[
        for(final w in weak)Card(child:ListTile(title:Text(w.display),subtitle:Text(repo.topicOfWord(w).title),
          trailing:const Icon(Icons.chevron_right),onTap:()=>openTopic(context,repo.topicOfWord(w),word:w))),
        const SizedBox(height:8),PxButton(label:'Practice weak words',onTap:()=>unawaited(launchPractice(context,PracticeKind.mixed,words:weak)))
      ],
      const SectionTitle('Appearance'),
      Wrap(spacing:8,runSpacing:8,children:[for(final mode in ThemeMode.values)
        ChoiceChip(label:Text(mode.name),selected:p.themeMode==mode,onSelected:(_)=>p.updateSettings(theme:mode))]),
      if(p.saveError!=null)const Padding(padding:EdgeInsets.only(top:12),child:Text('Local storage could not be updated.'))
    ]);
  }
}
