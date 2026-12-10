import 'package:flutter/material.dart';
import '../widgets/motion.dart';
import 'package:provider/provider.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/cover_art.dart';
import '../illustrations/vector_art.dart';
import 'topic_screen.dart';

class LibraryScreen extends StatefulWidget{
  const LibraryScreen({super.key});
  @override State<LibraryScreen> createState()=>_LibraryScreenState();
}
class _LibraryScreenState extends State<LibraryScreen>{
  final search=TextEditingController();
  String query='';
  bool savedOnly=false;
  @override void dispose(){search.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),p=context.watch<ProgressStore>(),q=normalizedText(query);
    final matchingUnits=q.isEmpty?repo.units:repo.units.where((u)=>normalizedText(u.title).contains(q)).toList();
    final matchingTopics=q.isEmpty?<Topic>[]:repo.topics.where((t)=>normalizedText(t.title).contains(q)).toList();
    final matchingWords=savedOnly?p.starredWords(repo).where((w)=>q.isEmpty||normalizedText(w.text).contains(q)).toList():
      q.isEmpty?<Word>[]:repo.search(q,limit:150);
    return Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(20,12,20,8),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Picture library',style:Theme.of(context).textTheme.headlineLarge),
        Text('${repo.units.length} worlds to explore',style:TextStyle(color:context.subtle)),
        const SizedBox(height:10),TextField(controller:search,onChanged:(v)=>setState(()=>query=v),
          decoration:InputDecoration(hintText:'Search words, topics or units',prefixIcon:const Icon(Icons.search_rounded),
            suffixIcon:query.isEmpty?null:IconButton(tooltip:'Clear search',onPressed:(){search.clear();setState(()=>query='');},icon:const Icon(Icons.close)))),
        const SizedBox(height:8),
        Wrap(spacing:8,children:[
          ChoiceChip(label:const Text('All vocabulary'),selected:!savedOnly,onSelected:(_)=>setState(()=>savedOnly=false)),
          ChoiceChip(label:const Text('Saved words'),selected:savedOnly,onSelected:(_)=>setState(()=>savedOnly=true))
        ])
      ])),
      Expanded(child:CustomScrollView(key:const PageStorageKey('library'),slivers:[
        if(!savedOnly&&matchingUnits.isNotEmpty)...[
          if(q.isNotEmpty)const SliverToBoxAdapter(child:Padding(padding:EdgeInsets.symmetric(horizontal:20),child:SectionTitle('Units'))),
          SliverPadding(padding:const EdgeInsets.fromLTRB(16,4,16,8),sliver:SliverList(delegate:SliverChildBuilderDelegate(
            (context,i)=>Padding(padding:const EdgeInsets.only(bottom:10),child:UnitTile(unit:matchingUnits[i])),childCount:matchingUnits.length)))
        ],
        if(!savedOnly&&matchingTopics.isNotEmpty)...[
          const SliverToBoxAdapter(child:Padding(padding:EdgeInsets.symmetric(horizontal:20),child:SectionTitle('Topics'))),
          SliverPadding(padding:const EdgeInsets.symmetric(horizontal:16),sliver:SliverList(delegate:SliverChildBuilderDelegate(
            (context,i)=>TopicTile(topic:matchingTopics[i]),childCount:matchingTopics.length)))
        ],
        if(matchingWords.isNotEmpty)...[
          SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.symmetric(horizontal:20),child:SectionTitle(savedOnly?'Saved collection':'Vocabulary matches'))),
          SliverPadding(padding:const EdgeInsets.fromLTRB(16,0,16,20),sliver:SliverList(delegate:SliverChildBuilderDelegate((context,i){
            final w=matchingWords[i],t=repo.topicOfWord(w);
            return Padding(padding:const EdgeInsets.only(bottom:8),child:VocabularyRow(word:w,topic:t,onOpen:()=>openTopic(context,t,word:w)));
          },childCount:matchingWords.length))),
          if(!savedOnly&&matchingWords.length==150)const SliverToBoxAdapter(child:Padding(padding:EdgeInsets.all(16),child:Text('Showing the first 150 matches. Refine your search for more precise results.')))
        ],
        if((savedOnly&&matchingWords.isEmpty)||(!savedOnly&&matchingUnits.isEmpty&&matchingTopics.isEmpty&&matchingWords.isEmpty))
          SliverToBoxAdapter(child:EmptyState(emoji:savedOnly?'⭐':'🔎',title:savedOnly?'No saved matches':'No matches',
            message:savedOnly?'Save words in the library or change your search.':'Try a different word or topic.'))
      ]))
    ]);
  }
}
class UnitTile extends StatelessWidget{
  final Unit unit;
  const UnitTile({super.key,required this.unit});
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),p=context.watch<ProgressStore>();
    final topics=repo.topicsOf(unit),count=topics.fold<int>(0,(n,t)=>n+t.words.length);
    return PxCard(onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>UnitScreen(unit:unit))),
      child:Row(children:[
        SizedBox(width:108,height:82,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:CategoryCover(category:unit.id))),
        const SizedBox(width:14),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(unit.title,style:Theme.of(context).textTheme.titleLarge),
          Text('${topics.length} topics • $count words',style:TextStyle(color:context.subtle)),
          const SizedBox(height:8),MotionProgress(value:p.unitFraction(repo,unit),minHeight:5,borderRadius:BorderRadius.circular(6))
        ])),const Icon(Icons.chevron_right)
      ]));
  }
}
class UnitScreen extends StatelessWidget{
  final Unit unit;const UnitScreen({super.key,required this.unit});
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),topics=repo.topicsOf(unit);
    return Scaffold(appBar:AppBar(title:Text(unit.title)),body:SafeArea(child:ListView.separated(
      padding:const EdgeInsets.all(16),itemCount:topics.length,
      separatorBuilder:(_,_)=>const SizedBox(height:8),itemBuilder:(context,i)=>TopicTile(topic:topics[i]))));
  }
}
class TopicTile extends StatelessWidget{
  final Topic topic;const TopicTile({super.key,required this.topic});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),stats=p.topicStats(topic);
    return PxCard(padding:const EdgeInsets.all(10),onTap:()=>openTopic(context,topic),child:Row(children:[
      SizedBox(width:108,height:88,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:TopicCover(topic:topic))),const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(topic.title,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:5),
        Text(topic.words.isEmpty?'Reference topic':'${stats.total} words • ${vectorWords(topic).length} illustrated',style:TextStyle(color:context.subtle)),
        if(!topic.words.any(hasVectorArt))Text('Topic preview',style:Theme.of(context).textTheme.labelSmall?.copyWith(color:context.subtle)),
        if(topic.words.isNotEmpty)...[const SizedBox(height:8),MotionProgress(value:p.topicFraction(topic),minHeight:5,borderRadius:BorderRadius.circular(8))]
      ])),const Icon(Icons.chevron_right_rounded)
    ]));
  }
}

/// Illustrated category tile shared by the home dictionary browser.
class IllustratedUnitCard extends StatelessWidget{
  final Unit unit;
  const IllustratedUnitCard({super.key,required this.unit});
  @override Widget build(BuildContext context){
    final repo=context.read<Repository>(),p=context.watch<ProgressStore>();
    final scheme=Theme.of(context).colorScheme;
    return PxCard(padding:const EdgeInsets.all(9),
      onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>UnitScreen(unit:unit))),
      child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        AspectRatio(aspectRatio:1.65,child:ClipRRect(borderRadius:BorderRadius.circular(12),child:CategoryCover(category:unit.id))),
        const SizedBox(height:10),
        Text(unit.title,style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w700)),
        const SizedBox(height:3),
        Row(children:[
          Expanded(child:Text('${unit.topicIds.length} topics',style:Theme.of(context).textTheme.bodySmall?.copyWith(color:context.subtle))),
          Icon(Icons.arrow_outward_rounded,size:16,color:scheme.primary),
        ]),
        const SizedBox(height:9),MotionProgress(value:p.unitFraction(repo,unit),minHeight:4,borderRadius:BorderRadius.circular(6)),
        const SizedBox(height:3),
      ]));
  }
}
