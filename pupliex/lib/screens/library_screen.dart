import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/picture_crop.dart';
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
    final artTopics=topics.where((t)=>t.words.any(hasVectorArt));
    final preview=artTopics.isEmpty?null:artTopics.first;
    return PxCard(onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>UnitScreen(unit:unit))),
      child:Row(children:[
        SizedBox(width:86,height:86,child:preview==null?DecoratedBox(decoration:BoxDecoration(color:Theme.of(context).colorScheme.primaryContainer,borderRadius:BorderRadius.circular(14)),child:Icon(Icons.auto_stories_outlined,color:Theme.of(context).colorScheme.onPrimaryContainer,size:32)):ScenePreview(topic:preview,tint:const Color(0xfff4f1e9))),
        const SizedBox(width:14),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(unit.title,style:Theme.of(context).textTheme.titleLarge),
          Text('${topics.length} topics • $count words',style:TextStyle(color:context.subtle)),
          const SizedBox(height:8),LinearProgressIndicator(value:p.unitFraction(repo,unit),minHeight:5,borderRadius:BorderRadius.circular(6))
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
      SizedBox(width:100,height:108,child:ScenePreview(topic:topic)),const SizedBox(width:12),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(topic.title,style:Theme.of(context).textTheme.titleLarge),const SizedBox(height:5),
        Text(topic.words.isEmpty?'Reference topic':'${stats.total} words • ${vectorWords(topic).length} illustrated',style:TextStyle(color:context.subtle)),
        if(topic.words.isNotEmpty)...[const SizedBox(height:8),LinearProgressIndicator(value:p.topicFraction(topic),minHeight:5,borderRadius:BorderRadius.circular(8))]
      ])),const Icon(Icons.chevron_right_rounded)
    ]));
  }
}
