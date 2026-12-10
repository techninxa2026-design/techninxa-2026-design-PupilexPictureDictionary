import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'catalog.dart';
import 'learning.dart';

const ink=Color(0xff20354b);
const mint=Color(0xff087e72);
const gold=Color(0xffffc66b);
final tts=FlutterTts();
Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 final state=Learning(await SharedPreferences.getInstance())..load();
 runApp(Pupilex(state));
}
Future<void> speak(BuildContext context,String word) async {
 try {
   await tts.stop();
   await tts.setLanguage('en-US');
   await tts.setSpeechRate(.43);
   final result=await tts.speak(word);
   if(result!=1 && context.mounted) throw StateError('Voice unavailable');
 } catch (_) {
  if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('English voice unavailable. Check Android text-to-speech settings.')));
 }
}
class Pupilex extends StatelessWidget {
 final Learning state;
 const Pupilex(this.state,{super.key});
 ThemeData theme(Brightness b) {
  final scheme=ColorScheme.fromSeed(seedColor:mint,brightness:b);
  return ThemeData(useMaterial3:true,colorScheme:scheme,scaffoldBackgroundColor:b==Brightness.light?const Color(0xfff7f9f5):null,
   appBarTheme:const AppBarTheme(centerTitle:false),
   cardTheme:CardThemeData(elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24))),
   inputDecorationTheme:InputDecorationTheme(border:OutlineInputBorder(borderRadius:BorderRadius.circular(18))),
   filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(0,52),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18)))),
  );
 }
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:state,builder:(context,_)=>MaterialApp(
  title:'Pupilex - Picture Dictionary',debugShowCheckedModeBanner:false,theme:theme(Brightness.light),darkTheme:theme(Brightness.dark),
  themeMode:state.dark?ThemeMode.dark:ThemeMode.light,home:Home(state)));
}
void open(BuildContext context,Widget page)=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>page));
Widget heading(BuildContext c,String title,String detail)=>Padding(padding:const EdgeInsets.only(top:20,bottom:12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(title,style:Theme.of(c).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w800)),const SizedBox(height:4),Text(detail,style:Theme.of(c).textTheme.bodyMedium)]));
class Home extends StatefulWidget {
 final Learning state;
 const Home(this.state,{super.key});
 @override State<Home> createState()=>_HomeState();
}
class _HomeState extends State<Home> {
 int tab=0; bool importing=false; String query='';
 Learning get s=>widget.state;
 Future<void> importPdf() async {
  if(importing)return;
  setState(()=>importing=true);
  File? dest;
  try {
    final picked=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['pdf'],withData:false);
    final path=picked?.files.single.path;
    if(path==null)return;
    final dir=await getApplicationDocumentsDirectory();
    dest=File('${dir.path}/source_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await File(path).copy(dest.path);
    final doc=await PdfDocument.openFile(dest.path);
    try { if(doc.pagesCount!=181) throw FormatException('Select the supplied 181-page edition.'); } finally {await doc.close();}
    final previous=s.pdfPath;
    await s.source(dest.path);
    if(previous!=null&&previous!=dest.path){try{await File(previous).delete();}catch(_){}}
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Picture dictionary imported.')));
  }catch(e){
   if(dest!=null&&dest.path!=s.pdfPath){try{await dest.delete();}catch(_){}}
   if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Import failed: $e')));
  }finally{if(mounted)setState(()=>importing=false);}
 }
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:s,builder:(c,_){
  final pages=[home(c),explore(c),practice(c),profile(c)];
  return Scaffold(appBar:AppBar(title:Row(children:[
   const Icon(Icons.auto_stories_rounded,color:mint,size:30),const SizedBox(width:10),
   const Text('Pupilex',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:-.7)),const Spacer(),
   IconButton(tooltip:'Dark mode',onPressed:()=>s.theme(!s.dark),icon:Icon(s.dark?Icons.light_mode:Icons.dark_mode_outlined))
  ])),body:SafeArea(child:AnimatedSwitcher(duration:const Duration(milliseconds:220),child:KeyedSubtree(key:ValueKey(tab),child:pages[tab]))),
  bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [
   NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Home'),
   NavigationDestination(icon:Icon(Icons.explore_outlined),selectedIcon:Icon(Icons.explore_rounded),label:'Explore'),
   NavigationDestination(icon:Icon(Icons.extension_outlined),selectedIcon:Icon(Icons.extension),label:'Practice'),
   NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person),label:'Progress')
  ]));
 });
 Widget scroll(List<Widget> children)=>ListView(padding:const EdgeInsets.fromLTRB(20,8,20,24),children:children);
 Widget home(BuildContext c)=>scroll([
  Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(borderRadius:BorderRadius.circular(30),gradient:const LinearGradient(colors:[Color(0xff075e55),Color(0xff087e72)])),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   const Text('YOUR WORD WORLD',style:TextStyle(color:Color(0xffd4fff4),fontSize:11,fontWeight:FontWeight.w700,letterSpacing:2)),
   const SizedBox(height:12),const Text('Small words.\nBig adventures.',style:TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w900,height:1.05)),
   const SizedBox(height:12),const Text('See it. Say it. Remember it.',style:TextStyle(color:Colors.white70,fontSize:16)),
   const SizedBox(height:20),
   LinearProgressIndicator(value:(s.todayXp/50).clamp(0,1).toDouble(),minHeight:8,borderRadius:BorderRadius.circular(8),color:gold,backgroundColor:Colors.white24),
   const SizedBox(height:8),Text('${s.todayXp} / 50 XP today · ${s.streak} day streak',style:const TextStyle(color:Colors.white)),const SizedBox(height:12),
   FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:gold,foregroundColor:ink),onPressed:(){final pending=lessons.where((l)=>s.words(l).any((w)=>!s.records.containsKey(w.id)));open(c,LessonScreen(s,pending.isEmpty?lessons.first:pending.first));},icon:const Icon(Icons.play_arrow_rounded),label:const Text('Start learning')),
  ])),
  const SizedBox(height:16),Wrap(spacing:8,runSpacing:8,children:[stat(c,'${s.xp}','XP',Icons.bolt),stat(c,'${s.studied}','Practiced',Icons.school),stat(c,'${s.review.length}','Due',Icons.schedule)]),
  heading(c,'Your picture dictionary','Connect the original illustrated resource.'),
  Card(child:ListTile(contentPadding:const EdgeInsets.all(14),leading:const CircleAvatar(child:Icon(Icons.picture_as_pdf_outlined)),title:Text(s.pdfPath==null?'Import your PDF':'Dictionary connected'),subtitle:Text(s.pdfPath==null?'Use the supplied 181-page edition.':'Open any lesson to see the original pictures.'),trailing:importing?const SizedBox.square(dimension:24,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.chevron_right),onTap:importing?null:importPdf)),
  heading(c,'Explore your world','12 themes • ${lessons.length} illustrated pages'),
  ...List.generate(4,(i)=>unitTile(c,i)),
  TextButton(onPressed:()=>setState(()=>tab=1),child:const Text('See all themes')),
 ]);
 Widget stat(BuildContext c,String n,String label,IconData icon)=>Card(child:Padding(padding:const EdgeInsets.all(12),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,color:Theme.of(c).colorScheme.primary),const SizedBox(width:8),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(n,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),Text(label)])])));
 Widget unitTile(BuildContext c,int i){
  final list=lessons.where((l)=>l.unit==units[i]).toList();
  final words=list.expand(s.words).toList();
  final done=words.where((w)=>s.level(w)>=4).length;
  return Padding(padding:const EdgeInsets.only(bottom:10),child:Card(child:ListTile(contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:10),
   leading:CircleAvatar(radius:25,child:Text(unitIcons[i],style:const TextStyle(fontSize:25))),title:Text(units[i],style:const TextStyle(fontWeight:FontWeight.w800)),
   subtitle:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${list.length} pages · ${words.length} cards'),const SizedBox(height:8),LinearProgressIndicator(value:words.isEmpty?0:done/words.length,borderRadius:BorderRadius.circular(8))]),
   trailing:const Icon(Icons.chevron_right),onTap:()=>open(c,UnitScreen(s,units[i])))));
 }
 Widget explore(BuildContext c){
  final q=normalize(query);
  final matches=q.isEmpty?<Word>[]:s.all.where((w)=>normalize(w.text).contains(q)).take(150).toList();
  return scroll([heading(c,'Discover words','Search or explore a theme.'),TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search vocabulary')),
   const SizedBox(height:16),
   if(q.isEmpty)...List.generate(units.length,(i)=>unitTile(c,i)) else ...[
    Text('${matches.length} results (up to 150)'),
    for(final w in matches) Card(child:ListTile(title:Text(w.text),subtitle:Text('PDF page ${w.page}'),leading:IconButton(icon:const Icon(Icons.volume_up_outlined),onPressed:()=>speak(c,w.text)),trailing:const Icon(Icons.chevron_right),onTap:()=>open(c,LessonScreen(s,lessons.firstWhere((l)=>l.page==w.page)))))
   ]]);
 }
 Widget practice(BuildContext c)=>scroll([heading(c,'Train your memory','Short challenges, lasting progress.'),
  game(c,'Review due words','${s.review.length} words ready',Icons.refresh,s.review,'mixed'),
  game(c,'Flashcards','Reveal, listen and recall',Icons.style,s.all,'flash'),
  game(c,'Spelling challenge','Type the word you hear',Icons.keyboard,s.all,'spell'),
  game(c,'Listening quiz','Choose the word you hear',Icons.headphones,s.all,'listen'),
  game(c,'Picture quiz','Recognize selected illustrated objects',Icons.image,s.all.where((w)=>cropFor(s,w)!=null).toList(),'picture'),
  game(c,'Word worlds','Match words to their vocabulary themes',Icons.category_outlined,s.categoryWords,'category'),
  game(c,'Saved words','Your personal collection',Icons.bookmark,s.all.where((w)=>s.saved.contains(w.id)).toList(),'mixed')
 ]);
 Widget game(BuildContext c,String title,String detail,IconData icon,List<Word> words,String mode)=>Padding(padding:const EdgeInsets.only(bottom:12),child:Card(child:ListTile(contentPadding:const EdgeInsets.all(14),leading:CircleAvatar(child:Icon(icon)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(detail),
 trailing:const Icon(Icons.play_circle_outline),onTap:(){
 if(words.isEmpty||(mode=='picture'&&s.pdfPath==null)){ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(mode=='picture'?'Import the PDF and mark a picture first.':'No words available for this challenge yet.')));return;}
 open(c,Quiz(s,sessionWords(words),mode));
 })));
 Widget profile(BuildContext c)=>scroll([heading(c,'Your progress','Every little step counts.'),Wrap(spacing:8,runSpacing:8,children:[stat(c,'${s.xp}','XP earned',Icons.bolt),stat(c,'${s.mastered}','Mastered',Icons.emoji_events),stat(c,'${s.saved.length}','Saved',Icons.bookmark)]),
 heading(c,'Daily garden','Earn 50 XP each day to grow your garden.'),Wrap(spacing:8,runSpacing:8,children:[stat(c,'${s.todayXp}/50','Today',Icons.eco),stat(c,'${s.streak}','Day streak',Icons.local_fire_department),stat(c,s.xp>=500?'Explorer':s.xp>=100?'First steps':'Seedling','Badge',Icons.military_tech)]),
 heading(c,'Mastery journey','Correct answers build mastery; missed answers return sooner.'),LinearProgressIndicator(value:s.all.isEmpty?0:s.mastered/s.all.length,minHeight:12,borderRadius:BorderRadius.circular(8)),
 const SizedBox(height:12),Text('${s.mastered} / ${s.all.length} cards mastered'),
 heading(c,'Settings','Your data stays on this device.'),SwitchListTile(title:const Text('Dark theme'),value:s.dark,onChanged:s.theme),
 ListTile(leading:const Icon(Icons.picture_as_pdf),title:const Text('Replace source PDF'),onTap:importing?null:importPdf),
 const ListTile(leading:Icon(Icons.info_outline),title:Text('Pupilex 0.1'),subtitle:Text('Independent learning app. Not affiliated with Oxford University Press.'))]);
}
class UnitScreen extends StatelessWidget {
 final Learning s;final String unit;
 const UnitScreen(this.s,this.unit,{super.key});
 @override Widget build(BuildContext c)=>ListenableBuilder(listenable:s,builder:(c,_)=>Scaffold(appBar:AppBar(title:Text(unit)),body:ListView.separated(padding:const EdgeInsets.all(20),itemCount:lessons.where((l)=>l.unit==unit).length,separatorBuilder:(_,_)=>const SizedBox(height:10),itemBuilder:(c,i){
  final l=lessons.where((l)=>l.unit==unit).elementAt(i);
  return Card(child:ListTile(contentPadding:const EdgeInsets.all(14),leading:CircleAvatar(child:Text('${i+1}')),title:Text(l.title,style:const TextStyle(fontWeight:FontWeight.w700)),subtitle:Text('${s.words(l).length} cards • PDF ${l.page}'),trailing:const Icon(Icons.chevron_right),onTap:()=>open(c,LessonScreen(s,l))));
 })));
}
class LessonScreen extends StatelessWidget {
 final Learning s;final Lesson l;
 const LessonScreen(this.s,this.l,{super.key});
 Future<void> add(BuildContext c) async {
  String value='';
  final result=await showDialog<String>(context:c,builder:(d)=>AlertDialog(title:const Text('Add a vocabulary word'),content:TextField(autofocus:true,onChanged:(v)=>value=v,onSubmitted:(v)=>Navigator.pop(d,v),decoration:const InputDecoration(hintText:'Word from the picture')),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,value),child:const Text('Add'))]));
  if(result!=null)await s.add(l,result);
 }
 @override Widget build(BuildContext c)=>ListenableBuilder(listenable:s,builder:(c,_){
 final words=s.words(l);
 return Scaffold(appBar:AppBar(title:Text(l.title)),body:ListView(padding:const EdgeInsets.all(20),children:[
 Text(l.unit.toUpperCase(),style:TextStyle(color:Theme.of(c).colorScheme.primary,fontWeight:FontWeight.w800,letterSpacing:1)),
 const SizedBox(height:10),Text('Look closely. Learn the words.',style:Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w800)),
 const SizedBox(height:16),
 if(s.pdfPath!=null) Card(clipBehavior:Clip.antiAlias,child:InkWell(onTap:()=>open(c,SourceReader(s.pdfPath!,l.page)),child:Column(children:[
  SizedBox(height:240,child:PagePicture(s.pdfPath!,l.page)),const Padding(padding:EdgeInsets.all(12),child:Text('Tap to zoom and explore original picture'))
 ]))) else const Card(child:Padding(padding:EdgeInsets.all(20),child:Text('Import the source PDF from Home to view its illustrations.'))),
 const SizedBox(height:16),Wrap(spacing:8,runSpacing:8,children:[
 FilledButton.icon(onPressed:words.isEmpty?null:()=>open(c,Quiz(s,sessionWords(words),'mixed')),icon:const Icon(Icons.play_arrow),label:const Text('Practice lesson')),
 if(s.pdfPath!=null)OutlinedButton.icon(onPressed:()=>open(c,SceneExplorer(s,l)),icon:const Icon(Icons.touch_app_outlined),label:const Text('Interactive scene')),
 OutlinedButton.icon(onPressed:()=>add(c),icon:const Icon(Icons.add),label:const Text('Add word'))
 ]),
 heading(c,'Vocabulary','${words.length} cards · tap a word for flashcard'),
 if(words.isEmpty)const Text('This page is indexed but not transcribed yet. Add words from the source image to practice them.'),
 for(final w in words) Padding(padding:const EdgeInsets.only(bottom:8),child:Card(child:ListTile(leading:IconButton(tooltip:'Hear pronunciation',icon:const Icon(Icons.volume_up_outlined),onPressed:()=>speak(c,w.text)),title:Text(w.text,style:const TextStyle(fontWeight:FontWeight.w700)),
 subtitle:Text('Mastery ${s.level(w)}/5'),trailing:PopupMenuButton<String>(tooltip:'Word actions',onSelected:(action){
 if(action=='save'){s.toggle(w);}else if(action=='picture'&&s.pdfPath!=null){open(c,CropEditor(s,w));}
 },itemBuilder:(_)=>[
 PopupMenuItem(value:'save',child:Text(s.saved.contains(w.id)?'Remove bookmark':'Save word')),
 PopupMenuItem(value:'picture',enabled:s.pdfPath!=null,child:const Text('Link an object picture'))
 ]),onTap:()=>open(c,Quiz(s,[w],'flash')))))
 ]));
 });
}

class SceneExplorer extends StatefulWidget {
 final Learning s;final Lesson lesson;
 const SceneExplorer(this.s,this.lesson,{super.key});
 @override State<SceneExplorer> createState()=>_SceneExplorerState();
}
class _SceneExplorerState extends State<SceneExplorer>{
 Word? selected;
 @override Widget build(BuildContext c){
  final s=widget.s,path=s.pdfPath;
  final words=s.words(widget.lesson).where((w)=>cropFor(s,w)!=null).toList();
  return Scaffold(appBar:AppBar(title:Text(widget.lesson.title)),body:SafeArea(child:Column(children:[
   Padding(padding:const EdgeInsets.all(12),child:Text(words.isEmpty?'No linked objects yet. Use a word’s menu to link an illustration.':'Tap a glowing dot to discover its word. Pinch to zoom.')),
   Expanded(child:path==null?const Center(child:Text('Import the source first.')):InteractiveViewer(maxScale:5,child:Center(child:AspectRatio(aspectRatio:595/842,child:LayoutBuilder(builder:(c,b)=>Stack(fit:StackFit.expand,children:[
    PagePicture(path,widget.lesson.page),
    for(final w in words)Positioned(
      left:(cropFor(s,w)!.center.dx*b.maxWidth-24).clamp(0.0,max(0.0,b.maxWidth-48)).toDouble(),
      top:(cropFor(s,w)!.center.dy*b.maxHeight-24).clamp(0.0,max(0.0,b.maxHeight-48)).toDouble(),
      width:48,height:48,
      child:Semantics(button:true,label:'Discover ${w.text}',child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:(){setState(()=>selected=w);speak(c,w.text);},child:Center(child:AnimatedContainer(duration:const Duration(milliseconds:180),width:selected?.id==w.id?30:20,height:selected?.id==w.id?30:20,decoration:BoxDecoration(shape:BoxShape.circle,color:selected?.id==w.id?Colors.orange:mint,border:Border.all(color:Colors.white,width:2),boxShadow:const [BoxShadow(color:Colors.black45,blurRadius:5)]),child:const Icon(Icons.add,color:Colors.white,size:13)))))
    )
   ])))))),
   if(selected!=null)Padding(padding:const EdgeInsets.all(16),child:Card(child:ListTile(leading:const Icon(Icons.volume_up),title:Text(selected!.text,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w800)),subtitle:const Text('Tap to hear again'),onTap:()=>speak(c,selected!.text),trailing:IconButton(tooltip:'Save word',icon:Icon(s.saved.contains(selected!.id)?Icons.bookmark:Icons.bookmark_border),onPressed:()async{await s.toggle(selected!);if(mounted)setState((){});}))))
  ])));
 }
}

class SourceReader extends StatefulWidget{
 final String path;final int page;
 const SourceReader(this.path,this.page,{super.key});
 @override State<SourceReader> createState()=>_SourceReaderState();
}
class _SourceReaderState extends State<SourceReader>{
 late int page=widget.page;
 @override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:Text('Source · page $page')),body:Column(children:[
 Expanded(child:InteractiveViewer(maxScale:5,child:Center(child:PagePicture(widget.path,page)))),
 SafeArea(top:false,child:Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
 IconButton(tooltip:'Previous page',onPressed:page>1?()=>setState(()=>page--):null,icon:const Icon(Icons.arrow_back)),
 Text('$page / 181'),IconButton(tooltip:'Next page',onPressed:page<181?()=>setState(()=>page++):null,icon:const Icon(Icons.arrow_forward))
 ]))
 ]));
}
const crops=<String,Rect>{
 '59:grapes':Rect.fromLTRB(.18,.15,.36,.27),
 '59:bananas':Rect.fromLTRB(.78,.13,.93,.29),
 '59:pineapples':Rect.fromLTRB(.45,.24,.59,.33),
 '59:watermelons':Rect.fromLTRB(.13,.55,.37,.61),
 '60:carrots':Rect.fromLTRB(.26,.32,.37,.41),
 '60:tomatoes':Rect.fromLTRB(.76,.48,.88,.56),
 '60:corn':Rect.fromLTRB(.45,.57,.62,.625),
 '60:garlic':Rect.fromLTRB(.78,.55,.88,.625),
 '142:goat':Rect.fromLTRB(0.08,0.19,0.2,0.27),
 '142:donkey':Rect.fromLTRB(0.2,0.17,0.36,0.28),
 '142:cow':Rect.fromLTRB(0.37,0.17,0.6,0.29),
 '142:horse':Rect.fromLTRB(0.62,0.15,0.86,0.3),
 '142:pig':Rect.fromLTRB(0.11,0.27,0.27,0.35),
 '142:sheep':Rect.fromLTRB(0.33,0.29,0.5,0.36),
 '142:rooster':Rect.fromLTRB(0.55,0.27,0.67,0.36),
 '142:hen':Rect.fromLTRB(0.74,0.28,0.84,0.36),
 '142:rabbit':Rect.fromLTRB(0.5,0.45,0.67,0.54),
 '142:goldfish':Rect.fromLTRB(0.65,0.53,0.77,0.6),
 '142:cat':Rect.fromLTRB(0.1,0.45,0.32,0.54),
 '142:kitten':Rect.fromLTRB(0.08,0.52,0.24,0.6),
 '142:dog':Rect.fromLTRB(0.31,0.45,0.49,0.58),
 '142:puppy':Rect.fromLTRB(0.25,0.52,0.42,0.61),
 '142:guinea pig':Rect.fromLTRB(0.5,0.54,0.64,0.6),
 '142:parakeet':Rect.fromLTRB(0.73,0.44,0.84,0.55),
 '142:mouse':Rect.fromLTRB(0.08,0.68,0.19,0.75),
 '142:rat':Rect.fromLTRB(0.17,0.7,0.33,0.78),
 '142:gopher':Rect.fromLTRB(0.34,0.68,0.48,0.76),
 '142:chipmunk':Rect.fromLTRB(0.47,0.7,0.59,0.77),
 '142:squirrel':Rect.fromLTRB(0.58,0.68,0.74,0.77),
 '142:prairie dog':Rect.fromLTRB(0.75,0.68,0.87,0.78),
 '59:apples':Rect.fromLTRB(.13,.34,.23,.43),
 '59:peaches':Rect.fromLTRB(.23,.34,.31,.43),
 '59:pears':Rect.fromLTRB(.31,.34,.39,.43),
 '59:plums':Rect.fromLTRB(.39,.39,.49,.46),
 '59:grapefruit':Rect.fromLTRB(.47,.34,.58,.46),
 '59:oranges':Rect.fromLTRB(.60,.32,.70,.38),
 '59:lemons':Rect.fromLTRB(.70,.32,.78,.38),
 '59:avocados':Rect.fromLTRB(.79,.31,.93,.46),
 '144:giraffe':Rect.fromLTRB(0.32,0.25,0.5,0.42),
 '144:zebra':Rect.fromLTRB(0.36,0.34,0.53,0.42),
 '144:lion':Rect.fromLTRB(0.4,0.41,0.58,0.51),
 '144:tiger':Rect.fromLTRB(0.47,0.13,0.6,0.23),
 '144:camel':Rect.fromLTRB(0.66,0.13,0.84,0.23),
 '144:panda':Rect.fromLTRB(0.59,0.25,0.7,0.33),
 '144:elephant':Rect.fromLTRB(0.69,0.24,0.84,0.36),
 '144:hippopotamus':Rect.fromLTRB(0.55,0.32,0.7,0.42),
 '144:kangaroo':Rect.fromLTRB(0.6,0.42,0.7,0.51),
 '144:koala':Rect.fromLTRB(0.73,0.38,0.83,0.46),
 '141:owl':Rect.fromLTRB(.47,.17,.59,.25),
 '141:eagle':Rect.fromLTRB(.76,.29,.93,.39),
 '141:penguin':Rect.fromLTRB(.42,.28,.51,.43),
 '141:duck':Rect.fromLTRB(.14,.31,.32,.39),
 '141:goose':Rect.fromLTRB(.14,.36,.42,.47),
 '141:peacock':Rect.fromLTRB(.29,.40,.66,.50),
 '141:butterfly':Rect.fromLTRB(.13,.69,.32,.78),
 '141:moth':Rect.fromLTRB(.31,.64,.48,.72),
 '141:grasshopper':Rect.fromLTRB(.42,.70,.61,.80),
 '141:scorpion':Rect.fromLTRB(.78,.63,.93,.69),
 '141:spider':Rect.fromLTRB(.72,.70,.86,.81),
};
Rect? cropFor(Learning s,Word w){
 final custom=s.pictureRects[w.id];
 if(custom!=null&&custom.length==4)return Rect.fromLTRB(custom[0],custom[1],custom[2],custom[3]);
 return crops[w.id];
}
class CropEditor extends StatefulWidget {
 final Learning s;final Word word;
 const CropEditor(this.s,this.word,{super.key});
 @override State<CropEditor> createState()=>_CropEditorState();
}
class _CropEditorState extends State<CropEditor>{
 Offset? start,end;
 Rect? get selection=>start==null||end==null?null:Rect.fromPoints(start!,end!);
 Offset normalized(Offset p,Size size)=>Offset((p.dx/size.width).clamp(0.0,1.0).toDouble(),(p.dy/size.height).clamp(0.0,1.0).toDouble());
 @override Widget build(BuildContext c){
  final r=selection;
  return Scaffold(appBar:AppBar(title:Text('Picture: ${widget.word.text}')),body:SafeArea(child:Column(children:[
   const Padding(padding:EdgeInsets.all(16),child:Text('Drag a rectangle around only the object, excluding its written answer. This links the picture to this word on your device.')),
   Expanded(child:Center(child:AspectRatio(aspectRatio:595/842,child:LayoutBuilder(builder:(c,b){
    final size=Size(b.maxWidth,b.maxHeight);
    return GestureDetector(behavior:HitTestBehavior.opaque,onPanStart:(e)=>setState(()=>start=end=normalized(e.localPosition,size)),
     onPanUpdate:(e)=>setState(()=>end=normalized(e.localPosition,size)),
     child:Stack(fit:StackFit.expand,children:[
      PagePicture(widget.s.pdfPath!,widget.word.page),
      if(r!=null)Positioned(left:r.left*size.width,top:r.top*size.height,width:r.width*size.width,height:r.height*size.height,
       child:IgnorePointer(child:DecoratedBox(decoration:BoxDecoration(color:mint.withValues(alpha:.15),border:Border.all(color:mint,width:3)))))
     ]));
   })))),
   Padding(padding:const EdgeInsets.all(16),child:FilledButton.icon(onPressed:r==null||r.width<.01||r.height<.01?null:()async{
     await widget.s.linkPicture(widget.word,[r.left,r.top,r.right,r.bottom]);if(c.mounted)Navigator.pop(c);
   },icon:const Icon(Icons.check),label:const Text('Save picture link')))
  ])));
 }
}
class PagePicture extends StatefulWidget{
 final String path;final int page;final Rect? crop;
 const PagePicture(this.path,this.page,{this.crop,super.key});
 @override State<PagePicture> createState()=>_PagePictureState();
}
class _PagePictureState extends State<PagePicture>{
 late Future<Uint8List> data=render();
 Future<Uint8List> render() async {
  final path=widget.path;final number=widget.page;final crop=widget.crop;
  final doc=await PdfDocument.openFile(path);
  try{
   final p=await doc.getPage(number);
   try{
    const width=1500.0;final height=width*p.height/p.width;
    final result=await p.render(width:width,height:height,format:PdfPageImageFormat.png,cropRect:crop==null?null:Rect.fromLTRB(crop.left*width,crop.top*height,crop.right*width,crop.bottom*height));
    if(result==null)throw StateError('Image unavailable');
    return result.bytes;
   }finally{await p.close();}
  }finally{await doc.close();}
 }
 @override void didUpdateWidget(covariant PagePicture old){super.didUpdateWidget(old);if(old.page!=widget.page||old.path!=widget.path||old.crop!=widget.crop){data=render();}}
 @override Widget build(BuildContext c)=>FutureBuilder<Uint8List>(future:data,builder:(c,snap){
  if(snap.connectionState!=ConnectionState.done)return const Center(child:Padding(padding:EdgeInsets.all(20),child:CircularProgressIndicator()));
  if(snap.hasError||!snap.hasData)return const Center(child:Padding(padding:EdgeInsets.all(16),child:Text('Unable to display picture. Re-import the PDF if needed.')));
  return Image.memory(snap.data!,fit:BoxFit.contain,gaplessPlayback:false);
 });
}
class Quiz extends StatefulWidget {
 final Learning s;final List<Word> words;final String mode;
 const Quiz(this.s,this.words,this.mode,{super.key});
 @override State<Quiz> createState()=>_QuizState();
}
class _QuizState extends State<Quiz>{
 int i=0,score=0; bool revealed=false,answered=false,correct=false,busy=false;String selected='';
 final input=TextEditingController();
 final random=Random();
 late List<String> choices;late String mode;
 String get correctAnswer=>mode=='category'?unitFor(target):target.text;
 Word get target=>widget.words[i];
 @override void initState(){super.initState();prepare();}
 void prepare(){
  mode=widget.mode=='mixed'?(i%3==0?'flash':i%3==1?'listen':'spell'):widget.mode;
  final pool=widget.s.all.where((w)=>w.page==target.page).toList();
  choices=mode=='category'?categoryOptions(target,random:random):options(target,pool.length>=4?pool:widget.s.all,random:random);
  revealed=false;answered=false;correct=false;selected='';input.clear();
 }
 @override void dispose(){input.dispose();tts.stop();super.dispose();}
 Future<void> check(bool result,[String answer='']) async {
  if(answered||busy)return;
  if(mode=='spell'&&answer.trim().isEmpty){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Type your answer first.')));return;}
  setState((){answered=true;busy=true;correct=result;selected=answer;if(result)score++;});
  if(result)HapticFeedback.lightImpact();
  try {await widget.s.answer(target,result);}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Progress could not be saved.')));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 void next(){if(!answered||busy)return;setState((){i++;if(i<widget.words.length)prepare();});}
 @override Widget build(BuildContext c){
 final total=widget.words.length;
 if(i>=total)return Scaffold(appBar:AppBar(title:const Text('Session complete')),body:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(24),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
 TweenAnimationBuilder<double>(tween:Tween(begin:.5,end:1),duration:const Duration(milliseconds:450),curve:Curves.easeOutBack,builder:(c,v,child)=>Transform.scale(scale:v,child:child),child:const Text('🏆',style:TextStyle(fontSize:90))),
 Text('Great effort!',style:Theme.of(c).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900)),const SizedBox(height:10),Text('$score of $total correct · +${score*10} XP'),const SizedBox(height:12),const Text('Missed words return in your review queue.'),const SizedBox(height:22),FilledButton(onPressed:()=>Navigator.pop(c),child:const Text('Finish'))
 ]))));
 return Scaffold(appBar:AppBar(title:Text('Challenge ${i+1} / $total')),body:SafeArea(child:ListView(padding:const EdgeInsets.all(20),children:[
 LinearProgressIndicator(value:i/total,minHeight:10,borderRadius:BorderRadius.circular(8)),const SizedBox(height:24),
 Text(mode=='category'?'Which world does this word belong to?':mode=='picture'?'Which word matches this picture?':mode=='spell'?'Listen and type the word':mode=='listen'?'Listen and choose the word':'Recall the word',style:Theme.of(c).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w900)),
 const SizedBox(height:20),
 AnimatedSwitcher(duration:const Duration(milliseconds:250),child:Card(key:ValueKey('$i:$revealed'),child:Padding(padding:const EdgeInsets.all(24),child:Column(children:[
 if(mode=='category')Text(target.text,textAlign:TextAlign.center,style:Theme.of(c).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w900)),
 if(mode=='picture'&&widget.s.pdfPath!=null&&cropFor(widget.s,target)!=null) SizedBox(height:180,child:PagePicture(widget.s.pdfPath!,target.page,crop:cropFor(widget.s,target))),
 if(mode=='flash')...[
 if(widget.s.pdfPath!=null&&cropFor(widget.s,target)!=null)SizedBox(height:150,child:PagePicture(widget.s.pdfPath!,target.page,crop:cropFor(widget.s,target))),
 Text(revealed||answered?target.text:'Try to say what you hear',textAlign:TextAlign.center,style:Theme.of(c).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.w800)),
 if(!revealed&&!answered)TextButton(onPressed:()=>setState(()=>revealed=true),child:const Text('Reveal word'))
 ],
 if((mode!='picture'&&mode!='category')||answered) IconButton.filledTonal(iconSize:36,tooltip:'Play English pronunciation',onPressed:()=>speak(c,target.text),icon:const Icon(Icons.volume_up_rounded)),
 if(mode=='listen'||mode=='spell')const Text('Tap the speaker to hear the word.')
 ])))),
 const SizedBox(height:16),
 if(mode=='flash'&&!answered)Row(children:[Expanded(child:OutlinedButton(onPressed:revealed?()=>check(false):null,child:const Text('Still learning'))),const SizedBox(width:10),Expanded(child:FilledButton(onPressed:revealed?()=>check(true):null,child:const Text('I knew it')))]),
 if(mode=='spell')...[
 TextField(controller:input,enabled:!answered,autocorrect:false,enableSuggestions:false,textInputAction:TextInputAction.done,onSubmitted:(v)=>check(normalize(v)==normalize(target.text),v),decoration:const InputDecoration(hintText:'Type your answer')),
 const SizedBox(height:12),if(!answered)FilledButton(onPressed:()=>check(normalize(input.text)==normalize(target.text),input.text),child:const Text('Check answer'))
 ],
 if(mode=='listen'||mode=='picture'||mode=='category')for(final option in choices) Padding(padding:const EdgeInsets.only(bottom:10),child:OutlinedButton(
 style:OutlinedButton.styleFrom(minimumSize:const Size(double.infinity,54),backgroundColor:answered?(option==correctAnswer?Colors.green.withValues(alpha:.16):option==selected?Colors.red.withValues(alpha:.14):null):null),
 onPressed:answered?null:()=>check(option==correctAnswer,option),child:Text(option))),
 if(answered)...[
 const SizedBox(height:12),Card(color:correct?Theme.of(c).colorScheme.primaryContainer:Theme.of(c).colorScheme.errorContainer,child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(correct?'Correct! +10 XP':'Keep practicing',style:const TextStyle(fontWeight:FontWeight.w900,fontSize:20)),Text('Answer: $correctAnswer'),Text(correct?'Scheduled for later review.':'This word returns in 10 minutes.')
 ]))),const SizedBox(height:12),FilledButton(onPressed:busy?null:next,child:Text(i+1==total?'See results':'Continue'))
 ]
 ])));
 }
}
