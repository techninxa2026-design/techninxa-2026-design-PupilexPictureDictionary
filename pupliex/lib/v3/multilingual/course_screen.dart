import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/audio.dart';
import '../../screens/speak_screen.dart' show DeviceSpeechRecognition;
import 'course_recognition.dart';
import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../data/database.dart';
import '../data/foundation.dart';
import '../data/models.dart';
import '../data/packs.dart';
import '../transition/reviewed_startup.dart';
import 'course_engine.dart';
import 'course_speech.dart';
import 'course_startup.dart';
import 'language_rules.dart';
import 'tts_locale_voice.dart';

const _profileId = 'multilingual-local';
const _uiKey = 'pupilex.v3.course.uiLocale';

String languageName(String tag) => switch(tag.split('-').first) {
  'en'=>'English', 'bn'=>'বাংলা', 'es'=>'Español', _=>tag,
};

Future<void> openLanguageCourses(BuildContext context) async {
  await context.read<Speaker>().stop();
  if (!context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const LanguageCoursesScreen(),
  ));
}

class LanguageCoursesScreen extends StatefulWidget {
  const LanguageCoursesScreen({super.key});
  @override
  State<LanguageCoursesScreen> createState()=>_LanguageCoursesScreenState();
}

class _LanguageCoursesScreenState extends State<LanguageCoursesScreen> {
  late Future<({MultilingualEngine? engine,V3Database? database})> _load;
  Locale _locale = const Locale('en');
  bool _localeBusy=false;
  @override
  void initState() {
    super.initState();
    _load = _open();
    unawaited(_restoreLocale());
  }
  Future<void> _restoreLocale() async {
    final prefs=await SharedPreferences.getInstance();
    final value=prefs.getString(_uiKey);
    if(mounted && !_localeBusy && ['en','bn','es'].contains(value)) {
      setState(()=>_locale=Locale(value!));
    }
  }
  Future<void> _setLocale(String? value) async {
    if(value==null||_localeBusy) return;
    setState(()=>_localeBusy=true);
    try {
      final prefs=await SharedPreferences.getInstance();
      if(await prefs.setString(_uiKey,value)&&mounted) setState(()=>_locale=Locale(value));
    } finally {
      if(mounted) setState(()=>_localeBusy=false);
    }
  }
  Future<({MultilingualEngine? engine,V3Database? database})> _open() async {
    const keyId=String.fromEnvironment('PUPILEX_CONTENT_KEY_ID');
    const key=String.fromEnvironment('PUPILEX_CONTENT_PUBLIC_KEY');
    if(keyId.isEmpty&&key.isEmpty) return (engine:null,database:null);
    final foundation=context.read<V3Foundation>();
    final trust=reviewedBuildTrust(keyId,key);
    final support=await getApplicationSupportDirectory();
    final db=await foundation.database;
    final directory=Directory('${support.path}${Platform.pathSeparator}reviewed_courses');
    if(!await directory.exists()) return (engine:null,database:null);
    final engine=await loadMultilingualCatalog(directory:directory,installer:PackInstaller(
      database:db,root:Directory('${support.path}${Platform.pathSeparator}v3_packs'),
      trustedKeys:trust,appVersion:const String.fromEnvironment('PUPILEX_APP_VERSION',defaultValue:'0.1.0'),
    ));
    if(engine.courses.isNotEmpty && (await db.db.query('profiles',where:'id=?',whereArgs:[_profileId])).isEmpty) {
      await db.createProfile(_profileId);
    }
    return (engine:engine,database:db);
  }
  @override
  Widget build(BuildContext context)=>Localizations.override(
    context:context,locale:_locale,delegates:AppLocalizations.localizationsDelegates,
    child:Builder(builder:(context) {
      final l=AppLocalizations.of(context);
      return Scaffold(appBar:AppBar(title:Text(l.courseTitle)),body:SafeArea(
        child:ListView(padding:const EdgeInsets.all(16),children:[
          Text(l.interfaceLanguage),
          DropdownButton<String>(isExpanded:true,value:_locale.languageCode,
            items:[for(final lang in ['en','bn','es']) DropdownMenuItem(value:lang,child:Text(languageName(lang)))],
            onChanged:_localeBusy?null:_setLocale),
          const SizedBox(height:16),
          FutureBuilder(future:_load,builder:(context,snapshot){
            if(snapshot.connectionState!=ConnectionState.done) return const Center(child:CircularProgressIndicator());
            if(snapshot.hasError) return Column(children:[
              Text(l.courseUnavailable),
              TextButton(onPressed:()=>setState(()=>_load=_open()),child:Text(l.retry)),
            ]);
            final data=snapshot.data;
            final engine=data?.engine, db=data?.database;
            if(engine==null||db==null||engine.courses.isEmpty) return Text(l.noCourses);
            return Column(children:[
              for(final course in engine.courses.values)
                ListTile(key:ValueKey('course:${course.id}'),
                  title:Text('${languageName(course.sourceLocale)} → ${languageName(course.targetLocale)}'),
                  subtitle:Text('${engine.words(course.id).length}'),
                  trailing:const Icon(Icons.chevron_right),
                  onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(
                    builder:(_)=>Localizations.override(context:context,locale:_locale,
                      delegates:AppLocalizations.localizationsDelegates,
                      child:CourseVocabularyScreen(engine:engine,database:db,course:course)),
                  ))),
            ]);
          }),
        ]),
      ));
    }),
  );
}

class CourseVocabularyScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final Course course;
  const CourseVocabularyScreen({super.key,required this.engine,required this.database,required this.course});
  @override
  State<CourseVocabularyScreen> createState()=>_CourseVocabularyScreenState();
}
class _CourseVocabularyScreenState extends State<CourseVocabularyScreen> {
  String query='';
  int limit=50;
  @override
  Widget build(BuildContext context) {
    final l=AppLocalizations.of(context);
    final words=<CourseWord>[];
    for(var offset=0;offset<limit;offset+=50) {
      final page=widget.engine.search(widget.course.id,query,limit:50,offset:offset);
      words.addAll(page);
      if(page.length<50) break;
    }
    final hasMore=words.length==limit&&widget.engine.search(widget.course.id,query,limit:1,offset:limit).isNotEmpty;
    return Scaffold(appBar:AppBar(title:Text('${languageName(widget.course.sourceLocale)} → ${languageName(widget.course.targetLocale)}')),
      body:SafeArea(child:Column(children:[
        Padding(padding:const EdgeInsets.all(16),child:TextField(
          decoration:InputDecoration(labelText:l.searchWords,prefixIcon:const Icon(Icons.search)),
          onChanged:(value)=>setState((){query=value;limit=50;}),
        )),
        Expanded(child:ListView.builder(itemCount:words.length+(hasMore?1:0),itemBuilder:(context,i){
          if(i==words.length) return TextButton(onPressed:()=>setState(()=>limit+=50),child:Text(l.nextWords));
          final word=words[i];
          return ListTile(
            title:LexemeText(word.target),
            subtitle:LexemeText(word.source),
            onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
              Localizations.override(context:context,locale:Localizations.localeOf(context),
                delegates:AppLocalizations.localizationsDelegates,
                child:CourseWordScreen(engine:widget.engine,database:widget.database,course:widget.course,word:word)))),
          );
        })),
      ])));
  }
}

class LexemeText extends StatelessWidget {
  final Lexeme lexeme;
  const LexemeText(this.lexeme,{super.key});
  @override
  Widget build(BuildContext context)=>Text(lexeme.headword,
    textDirection:localeIsRtl(lexeme.locale)?TextDirection.rtl:TextDirection.ltr,
    locale:Locale(lexeme.locale.split('-').first),
    style:const TextStyle(fontFamilyFallback:['Noto Sans Bengali','Noto Sans Arabic','sans-serif']),
  );
}

class CourseWordScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final Course course;
  final CourseWord word;
  const CourseWordScreen({super.key,required this.engine,required this.database,required this.course,required this.word});
  @override
  State<CourseWordScreen> createState()=>_CourseWordScreenState();
}
class _CourseWordScreenState extends State<CourseWordScreen> with WidgetsBindingObserver {
  final answer=TextEditingController();
  late final CourseSpeech speech;
  late final recognition=CourseRecognition(DeviceSpeechRecognition());
  bool listening=false;
  bool speechAnswer=false;
  final session='course-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1<<30)}';
  bool busy=false,revealed=false,practice=false;
  Outcome? outcome;
  String? pendingAnswer;
  int? pendingTime;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    speech=CourseSpeech(TtsLocaleVoice(context.read<ProgressStore>()));
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if(state!=AppLifecycleState.resumed) {
      unawaited(speech.stop());
      unawaited(recognition.cancel());
      if(mounted) setState(()=>listening=false);
    }
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(speech.stop());
    unawaited(recognition.cancel());
    answer.dispose();
    super.dispose();
  }
  Future<void> _speak(Lexeme word,{bool slow=false}) async {
    final ok=await speech.say(word.headword,word.locale,slow:slow);
    if(!ok&&mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).voiceUnavailable)));
  }
  Future<void> _check() async {
    if(busy||listening||revealed||outcome!=null||answerKey(answer.text).isEmpty) return;
    pendingAnswer??=answer.text;
    pendingTime??=DateTime.now().millisecondsSinceEpoch;
    setState(()=>busy=true);
    try {
      final result=widget.engine.grade(widget.course.id,widget.word.senseId,pendingAnswer!);
      await widget.engine.recordProduction(widget.database,profileId:_profileId,
        courseId:widget.course.id,senseId:widget.word.senseId,eventId:'$session-answer',
        sessionId:session,answer:pendingAnswer!,timestamp:pendingTime!,firstAttempt:true,skill:speechAnswer?Skill.speech:Skill.production);
      if(mounted) setState((){outcome=result;revealed=true;});
    } catch (_) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).saveFailed)));
    } finally {
      if(mounted) setState(()=>busy=false);
    }
  }
  Future<void> _recognize() async {
    if(listening||busy||revealed||pendingAnswer!=null) return;
    setState(()=>listening=true);
    await speech.stop();
    if(!mounted||!listening) return;
    final heard=await recognition.recognize(widget.word.target.locale);
    if(!mounted||!listening) return;
    setState(()=>listening=false);
    if(heard==null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).recognitionUnavailable)));
      return;
    }
    answer.text=heard;
    speechAnswer=true;
    await _check();
  }

  @override
  Widget build(BuildContext context) {
    final l=AppLocalizations.of(context);
    final word=widget.word;
    return Scaffold(appBar:AppBar(title:Text(l.practice)),body:SafeArea(child:ListView(
      padding:const EdgeInsets.all(20),children:[
        LexemeText(word.source),
        Wrap(children:[TextButton.icon(onPressed:listening?null:()=>_speak(word.source),icon:const Icon(Icons.volume_up),label:Text(l.listen))]),
        if(!practice||revealed) ...[
          LexemeText(word.target),
          if(word.target.plural!=null) Text('${l.plural}: ${word.target.plural}'),
          if(word.target.gender!=null) Text(word.target.gender!),
          if(word.target.examples.isNotEmpty) Text(l.contextExamples),
          for(final example in word.target.examples) Text(example),
          Wrap(children:[
            TextButton.icon(onPressed:()=>_speak(word.target),icon:const Icon(Icons.volume_up),label:Text(l.listen)),
            TextButton(onPressed:()=>_speak(word.target,slow:true),child:Text(l.slow)),
          ]),
        ],
        if(!practice) FilledButton(onPressed:()=>setState(()=>practice=true),child:Text(l.practice)),
        if(practice&&!revealed) ...[
          TextField(controller:answer,enabled:!busy&&!listening&&pendingAnswer==null,
            textDirection:localeIsRtl(word.target.locale)?TextDirection.rtl:TextDirection.ltr,
            decoration:InputDecoration(labelText:l.answer),
            onChanged:(_)=>speechAnswer=false,
            onSubmitted:(_)=>_check(),
          ),
          FilledButton(onPressed:busy||listening?null:_check,child:Text(l.checkAnswer)),
          Text(l.recognitionNote),
          OutlinedButton.icon(onPressed:busy||pendingAnswer!=null?null:listening?() async {await recognition.cancel();if(mounted) setState(()=>listening=false);}:_recognize,icon:Icon(listening?Icons.stop:Icons.mic),label:Text(listening?l.stopListening:l.startMicrophone)),
          TextButton(onPressed:busy||listening||pendingAnswer!=null?null:()=>setState(()=>revealed=true),child:Text(l.showAnswer)),
        ],
        if(outcome!=null) Text(outcome==Outcome.correct?l.correctAnswer:l.wrongAnswer),
      ],
    )));
  }
}
