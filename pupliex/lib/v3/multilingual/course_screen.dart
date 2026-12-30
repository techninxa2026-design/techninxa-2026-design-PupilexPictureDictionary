import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../../l10n/ui_locale.dart';
import '../../l10n/ui_text.dart';
import '../../theme/haptic_prefs.dart';

import '../../core/audio.dart';
import '../../screens/speak_screen.dart' show DeviceSpeechRecognition, SpeechRecognition;
import 'course_recognition.dart';
import 'course_badges.dart';
import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../data/database.dart';
import '../preview/edition.dart';
import '../preview/sample_lessons.dart';
import '../preview/study_path.dart';
import '../guided/guided_learning.dart';
import '../guided/guided_screen.dart';
import '../data/foundation.dart';
import '../data/models.dart';
import '../data/packs.dart';
import '../transition/reviewed_startup.dart';
import 'course_engine.dart';
import 'course_progress_screen.dart';
import 'course_progress.dart';
import 'course_speech.dart';
import 'course_scene_screen.dart';
import 'course_scene_picker.dart';
import 'course_study_scene_screen.dart';
import 'course_visual_picker.dart';
import 'course_visual_question.dart';
import 'reviewed_course_home.dart';
import 'reviewed_course_settings.dart';
import 'course_rewards.dart';
import 'course_lesson_list.dart';
import 'course_flashcard_picker.dart';
import 'course_practice_hub.dart';
import 'course_speech_picker.dart';
import '../guided/focused_practice_picker.dart';
import 'course_startup.dart';
import 'course_import.dart';
import 'bundled_course_bootstrap.dart';
import '../data/pack_transport.dart';
import 'language_rules.dart';
import 'tts_locale_voice.dart';

const _profileId = 'multilingual-local';

String languageName(String tag) => switch(tag.split('-').first) {
  'en'=>'English', 'bn'=>'বাংলা', 'es'=>'Español', _=>tag,
};

/// The offline study edition has its own course picker. Only offer the
/// separate signed-course entry point when a trust configuration exists.
bool get signedCourseConfigured =>
    const String.fromEnvironment('PUPILEX_COURSE_KEY_ID').isNotEmpty &&
    const String.fromEnvironment('PUPILEX_COURSE_PUBLIC_KEY').isNotEmpty;

Future<void> openLanguageCourses(BuildContext context) async {
  await context.read<Speaker>().stop();
  if (!context.mounted) return;
  await Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const LanguageCoursesScreen(),
  ));
  // The platform speech engine is shared with the dictionary.
  if (context.mounted) await context.read<Speaker>().init();
}

class LanguageCoursesScreen extends StatefulWidget {
  const LanguageCoursesScreen({super.key});
  @override
  State<LanguageCoursesScreen> createState()=>_LanguageCoursesScreenState();
}

class _LanguageCoursesScreenState extends State<LanguageCoursesScreen> {
  late Future<({MultilingualEngine? engine,V3Database? database})> _load;
  static const _keyId = String.fromEnvironment('PUPILEX_COURSE_KEY_ID');
  static const _key = String.fromEnvironment('PUPILEX_COURSE_PUBLIC_KEY');
  static const _appVersion = String.fromEnvironment(
    'PUPILEX_APP_VERSION', defaultValue: '0.1.0');
  static const _bundledPin = String.fromEnvironment('PUPILEX_BUNDLED_COURSE_INDEX_SHA256');
  bool get _hasBundled => _bundledPin.isNotEmpty;
  bool _importing = false, _cancelImport = false;
  int _importedBytes = 0, _totalBytes = 0;
  bool get _hasTrust => signedCourseConfigured;

  @override
  void initState() {
    super.initState();
    _load = _open();
  }
  @override
  void dispose() {
    _cancelImport = true;
    super.dispose();
  }

  Future<PackInstaller> _installer() async {
    final foundation = context.read<V3Foundation>();
    final trust = reviewedBuildTrust(_keyId, _key);
    final support = await getApplicationSupportDirectory();
    final db = await foundation.database;
    return PackInstaller(database: db,
      root: Directory('${support.path}${Platform.pathSeparator}v3_packs'),
      trustedKeys: trust, appVersion: _appVersion);
  }

  Future<({MultilingualEngine? engine,V3Database? database})> _open() async {
    if (_hasBundled) {
      requireData(_hasTrust, 'Bundled courses require a trusted signing key');
      _importedBytes = 0;
      _totalBytes = 0;
    } else if (_keyId.isEmpty && _key.isEmpty) {
      return (engine:null,database:null);
    }
    final installer = await _installer();
    final db = installer.database;
    final support = await getApplicationSupportDirectory();
    if (_hasBundled) {
      await installBundledCoursePacks(
        installer: installer, bundle: rootBundle,
        expectedIndexSha256: _bundledPin,
        onProgress: (done, total) {
          if (mounted) setState(() { _importedBytes = done; _totalBytes = total; });
        },
      );
    }
    final installedVersion = await installer.activeVersion(courseCatalogPackId);
    requireData(!_hasBundled || installedVersion != null, 'Bundled catalog unavailable');
    final MultilingualEngine engine;
    if (installedVersion != null) {
      final manifest = await installer.verifyActive(courseCatalogPackId, installedVersion);
      engine = await loadMultilingualCatalog(
        directory: Directory('${installer.root.path}${Platform.pathSeparator}${manifest.id}@${manifest.version}'),
        installer: installer, manifest: manifest);
    } else {
      // Maintain compatibility with the earlier owner-installed directory.
      final directory = Directory('${support.path}${Platform.pathSeparator}reviewed_courses');
      if (!await directory.exists()) return (engine:null,database:null);
      engine = await loadMultilingualCatalog(directory:directory, installer:installer);
    }
    if(engine.courses.isNotEmpty && (await db.db.query('profiles',where:'id=?',whereArgs:[_profileId])).isEmpty) {
      await db.createProfile(_profileId);
    }
    if(engine.courses.isNotEmpty&&mounted) {
      final preferences=context.read<ProgressStore?>();
      if(preferences!=null) {
        await db.setReviewedDailyGoal(_profileId,preferences.dailyGoal,timestamp:DateTime.now().millisecondsSinceEpoch);
      }
    }
    return (engine:engine,database:db);
  }

  String _importText(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    const strings = {
      'import': ['Import signed course pack', 'স্বাক্ষরিত কোর্স প্যাক আমদানি', 'Importar paquete de curso firmado'],
      'instructions': ['Import approved media packs first, then the signed course catalog (.pxpack). No internet is required.', 'প্রথমে অনুমোদিত মিডিয়া প্যাক, তারপর স্বাক্ষরিত কোর্স ক্যাটালগ (.pxpack) আমদানি করুন। ইন্টারনেটের প্রয়োজন নেই।', 'Importa primero los paquetes multimedia aprobados y después el catálogo firmado (.pxpack). No se necesita internet.'],
      'unconfigured': ['This build has no trusted course signing key.', 'এই বিল্ডে বিশ্বস্ত কোর্স স্বাক্ষর কী নেই।', 'Esta versión no tiene una clave de firma de cursos de confianza.'],
      'bundledSetup': ['Verifying included dictionary…','অন্তর্ভুক্ত অভিধান যাচাই করা হচ্ছে…','Verificando el diccionario incluido…'],
      'running': ['Verifying and installing…','যাচাই ও ইনস্টল করা হচ্ছে…','Verificando e instalando…'],
      'cancel': ['Cancel import','আমদানি বাতিল করুন','Cancelar importación'],
      'done': ['Signed pack installed.','স্বাক্ষরিত প্যাক ইনস্টল হয়েছে।','Paquete firmado instalado.'],
      'failed': ['Pack not installed. Check the signature, pack format, dependencies and available storage.', 'প্যাক ইনস্টল হয়নি। স্বাক্ষর, প্যাকের ফরম্যাট, নির্ভরতা ও খালি স্টোরেজ পরীক্ষা করুন।', 'Paquete no instalado. Comprueba la firma, el formato, las dependencias y el espacio disponible.'],
      'cancelled': ['Import cancelled.','আমদানি বাতিল হয়েছে।','Importación cancelada.'],
    };
    return strings[key]![lang == 'bn' ? 1 : lang == 'es' ? 2 : 0];
  }

  Future<void> _import() async {
    if (_importing || !_hasTrust || _hasBundled) return;
    setState(() {
      _importing = true;
      _cancelImport = false;
      _importedBytes = 0;
      _totalBytes = 0;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false, withData: false, withReadStream: true,
        type: FileType.any,
      );
      if (!mounted || _cancelImport || result == null) return;
      final file = result.files.single;
      requireData(file.size > 12 && file.size <= PackManifest.maxBytes + maxPackManifestBytes + 12,
        'Pack file size out of bounds');
      final stream = file.readStream ?? (file.path == null ? null : File(file.path!).openRead());
      requireData(stream != null, 'Selected file is unreadable');
      final installer = await _installer();
      await importCoursePack(installer, stream!,
        cancelled: () => !mounted || _cancelImport,
        onProgress: (done, total) {
          if (mounted && (done == total || done - _importedBytes >= 256 * 1024 || _totalBytes == 0)) {
            setState(() { _importedBytes = done; _totalBytes = total; });
          }
        });
      if (!mounted) return;
      setState(() => _load = _open());
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_importText('done'))));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_importText(_cancelImport ? 'cancelled' : 'failed'))));
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }
  @override
  Widget build(BuildContext context) {
      final locale=context.watch<UiLocaleController>();
      final l=AppLocalizations.of(context);
      final reviewedHome=_hasBundled&&_hasTrust;
      String themeLabel(ThemeMode mode)=>switch((locale.locale.languageCode,mode)){
        ('bn',ThemeMode.system)=>'সিস্টেম',('bn',ThemeMode.light)=>'হালকা',('bn',ThemeMode.dark)=>'গাঢ়',
        ('es',ThemeMode.system)=>'Sistema',('es',ThemeMode.light)=>'Claro',('es',ThemeMode.dark)=>'Oscuro',
        (_,ThemeMode.system)=>'System',(_,ThemeMode.light)=>'Light',(_,ThemeMode.dark)=>'Dark',
      };
      return Scaffold(appBar:AppBar(title:Text(reviewedHome?'Pupilex':l.courseTitle),actions:[
        if(reviewedHome)...[
          PopupMenuButton<String>(key:const ValueKey('reviewed-home-language'),tooltip:l.appInterfaceLanguage,
            icon:const Icon(Icons.language),enabled:!locale.saving,initialValue:locale.locale.languageCode,
            itemBuilder:(_)=>[for(final lang in ['en','bn','es'])PopupMenuItem(value:lang,child:Text(languageName(lang)))],
            onSelected:locale.choose),
          PopupMenuButton<ThemeMode>(key:const ValueKey('reviewed-home-theme'),tooltip:l.ui34,
            icon:const Icon(Icons.brightness_6_outlined),
            initialValue:context.read<ProgressStore>().themeMode,
            itemBuilder:(_)=>[for(final mode in ThemeMode.values)PopupMenuItem(value:mode,child:Text(themeLabel(mode)))],
            onSelected:(mode) async {
              final store=context.read<ProgressStore>();store.updateSettings(theme:mode);await store.flush();
            }),
        ],
      ]),body:SafeArea(
        child:ListView(padding:const EdgeInsets.all(16),children:[
          if(!reviewedHome)...[
            Text(l.appInterfaceLanguage),
            DropdownButton<String>(isExpanded:true,value:locale.locale.languageCode,
              items:[for(final lang in ['en','bn','es']) DropdownMenuItem(value:lang,child:Text(languageName(lang)))],
              onChanged:locale.saving?null:(value) async {if(value!=null) await locale.choose(value);}),
            const SizedBox(height:16),
          ],
          if (_hasTrust && !_hasBundled) ...[
            Text(_importText('instructions')),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('import-signed-course-pack'),
              onPressed: _importing ? null : _import,
              icon: const Icon(Icons.file_download_outlined),
              label: Text(_importText('import')),
            ),
            if (_importing) ...[
              const SizedBox(height: 8),
              Text(_importText('running'), semanticsLabel: _importText('running')),
              LinearProgressIndicator(value: _totalBytes == 0 ? null : _importedBytes / _totalBytes),
              TextButton(onPressed: _cancelImport ? null : () => setState(() => _cancelImport = true),
                child: Text(_importText('cancel'))),
            ],
          ] else if (!_hasTrust && !bundledStudy) Text(_importText('unconfigured')),
          if (!bundledStudy) const SizedBox(height:16),
          if (!bundledStudy) FutureBuilder(future:_load,builder:(context,snapshot){
            if(snapshot.connectionState!=ConnectionState.done) {
              if (_hasBundled) {
                return Column(children:[
                  Text(_importText('bundledSetup')),
                  LinearProgressIndicator(value: _totalBytes == 0 ? null : _importedBytes / _totalBytes),
                ]);
              }
              return const Center(child:CircularProgressIndicator());
            }
            if(snapshot.hasError) {
              return Column(children:[
              Text(l.courseUnavailable),
              TextButton(onPressed:()=>setState(()=>_load=_open()),child:Text(l.retry)),
              ]);
            }
            final data=snapshot.data;
            final engine=data?.engine, db=data?.database;
            if(engine==null||db==null||engine.courses.isEmpty) return Text(l.noCourses);
            return ReviewedCourseHome(engine:engine,languageName:languageName,
              onWords:(course) async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
                  CourseVocabularyScreen(engine:engine,database:db,course:course)));
              },
              onBrowse:(course) async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
                  CourseStudySceneList(engine:engine,courseId:course.id,onOpenWord:(ctx,word) async {
                    await Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(_)=>
                      CourseWordScreen(engine:engine,database:db,course:course,word:word)));
                  })));
              },
              onGuided:(course) async {
                await _openReviewedPracticeHub(context,engine,db,course.id);
              },
              onProgress:(course) async {
                await _openReviewedCourseProgress(context,engine,db,course);
              },
              onLessons:(course) async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
                  CourseLessonListScreen(engine:engine,database:db,profileId:_profileId,courseId:course.id,
                    onOpenLesson:(ctx,lesson)=>Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(_)=>
                      CourseVocabularyScreen(engine:engine,database:db,course:course,lessonId:lesson.id))),
                    onOpenCategory:(ctx,id)=>Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(_)=>
                      CourseVocabularyScreen(engine:engine,database:db,course:course,categoryId:id))))));
              },
              onLoadRewards:(course)=>CourseRewards.load(db,_profileId,course.id,now:DateTime.now()),
              onLoadReview:(course) async {
                final summary=CourseProgressSummary.calculate(engine,course.id,
                  progress:await db.courseProgress(_profileId,course.id),
                  exposures:const {},saved:const {},now:DateTime.now().millisecondsSinceEpoch);
                final guided=await GuidedLearning(database:db,engine:engine,profileId:_profileId,courseId:course.id).load();
                return (dueSkills:summary.actionableDue,dueWords:summary.dueSenseIds.length,
                  blockedDue:summary.blockedDue,resumable:guided!=null&&!guided.complete);
              },
              onReview:(course) async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
                  CourseVocabularyScreen(engine:engine,database:db,course:course,initialFilter:ReviewedWordFilter.due)));
              },
              onResume:(course) async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
                  GuidedLearningScreen(learning:GuidedLearning(database:db,engine:engine,
                    profileId:_profileId,courseId:course.id))));
              },
              onDailyWord:(course,word) async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
                  CourseWordScreen(engine:engine,database:db,course:course,word:word)));
              },
              onDailyChallenge:(course,date) async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
                  GuidedLearningScreen(learning:GuidedLearning(database:db,engine:engine,
                    profileId:_profileId,courseId:course.id,dailyDate:date))));
              },
              onSettings:(course) async {
                await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
                  ReviewedCourseSettings(engine:engine,courseId:course.id,
                    onGoalChanged:(goal)=>db.setReviewedDailyGoal(_profileId,goal,
                      timestamp:DateTime.now().millisecondsSinceEpoch))));
              },
            );
          }),
          if (!_hasTrust && !_hasBundled) ...[
            const SizedBox(height: 16),
            const StudyPathButton(),
            const SampleLessonsButton(),
          ],
        ]),
      ));
  }
}

Future<void> _openReviewedPracticeHub(BuildContext context,MultilingualEngine engine,
  V3Database database,String courseId,{String? lessonId,String? categoryId}) async {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                builder:(_)=>CoursePracticeHubScreen(engine:engine,courseId:courseId,lessonId:lessonId,categoryId:categoryId,
                  onOpenMode:(ctx,mode) async {
                    final Widget target=switch(mode){
                      ReviewedPracticeMode.guided=>lessonId==null&&categoryId==null?GuidedPathScreen(learning:GuidedLearning(
                        database:database,engine:engine,profileId:_profileId,courseId:courseId)):
                        GuidedLearningScreen(learning:GuidedLearning(database:database,engine:engine,
                          profileId:_profileId,courseId:courseId,guidedLessonId:lessonId,guidedCategoryId:categoryId)),
                      ReviewedPracticeMode.flashcards=>CourseFlashcardPicker(engine:engine,database:database,
                        profileId:_profileId,courseId:courseId,initialLessonId:lessonId,initialCategoryId:categoryId),
                      ReviewedPracticeMode.listening||ReviewedPracticeMode.tiles||ReviewedPracticeMode.typing||ReviewedPracticeMode.mixed=>
                        FocusedPracticePicker(engine:engine,database:database,profileId:_profileId,courseId:courseId,initialLessonId:lessonId,initialCategoryId:categoryId,
                          mode:switch(mode){
                            ReviewedPracticeMode.listening=>GuidedFocusMode.listening,
                            ReviewedPracticeMode.tiles=>GuidedFocusMode.tiles,
                            ReviewedPracticeMode.mixed=>GuidedFocusMode.mixed,
                            _=>GuidedFocusMode.typing,
                          }),
                      ReviewedPracticeMode.speaking=>CourseSpeechPicker(engine:engine,database:database,profileId:_profileId,courseId:courseId,initialLessonId:lessonId,initialCategoryId:categoryId,
                        onOpenWord:(ctx,word)=>Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(_)=>
                          CourseWordScreen(engine:engine,database:database,course:engine.courses[courseId]!,word:word,
                            initialPracticeSkill:Skill.speech)))),
                      ReviewedPracticeMode.scene=>CourseScenePickerScreen(engine:engine,database:database,
                        profileId:_profileId,courseId:courseId,initialLessonId:lessonId,initialCategoryId:categoryId),
                      _=>CourseVisualPickerScreen(engine:engine,database:database,profileId:_profileId,
                        courseId:courseId,initialLessonId:lessonId,initialCategoryId:categoryId,
                        initialMode:mode==ReviewedPracticeMode.findPicture||mode==ReviewedPracticeMode.memory?
                          ReviewedVisualMode.wordToPicture:ReviewedVisualMode.pictureToWord,
                        activity:switch(mode){
                          ReviewedPracticeMode.memory=>ReviewedVisualActivity.memory,
                          ReviewedPracticeMode.lightning=>ReviewedVisualActivity.lightning,
                          _=>ReviewedVisualActivity.questions,
                        }),
                    };
                    await Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(_)=>target));
                  })));
}

Future<void> _openReviewedCourseProgress(BuildContext context,MultilingualEngine engine,
  V3Database database,Course course) async {
  await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
    CourseProgressScreen(database:database,engine:engine,profileId:_profileId,courseId:course.id,
      onOpenWords:(ctx,filter)=>Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(_)=>
        CourseVocabularyScreen(engine:engine,database:database,course:course,initialFilter:filter))))));
}

class CourseVocabularyScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final Course course;
  final String? lessonId,categoryId;
  final ReviewedWordFilter initialFilter;
  const CourseVocabularyScreen({super.key,required this.engine,required this.database,required this.course,
    this.lessonId,this.categoryId,this.initialFilter=ReviewedWordFilter.all});
  @override
  State<CourseVocabularyScreen> createState()=>_CourseVocabularyScreenState();
}

class _CourseVocabularyScreenState extends State<CourseVocabularyScreen> {
  final _search=TextEditingController();
  final words=<CourseWord>[];
  bool hasMore=false,loadingFilter=false;
  late ReviewedWordFilter _filter=widget.initialFilter;
  Set<String> _filterIds={};
  late final CourseLesson? _lesson=widget.lessonId==null?null:
    widget.engine.lessons[widget.course.id]!.firstWhere((l)=>l.id==widget.lessonId);
  late final Set<String>? _lessonIds=widget.engine.scopeIds(widget.course.id,lessonId:widget.lessonId,categoryId:widget.categoryId);
  late Future<CourseProgressSummary> _mastery=_loadMastery();

  Future<CourseProgressSummary> _loadMastery() async {
    final db=widget.database,course=widget.course.id;
    return CourseProgressSummary.calculate(widget.engine,course,
      progress:await db.courseProgress(_profileId,course),
      exposures:await db.guidedExposures(_profileId,course),
      saved:const {},now:DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _refresh() async {
    if(!mounted)return;
    setState(()=>_mastery=_loadMastery());
    if(_filter!=ReviewedWordFilter.all)await _setFilter(_filter);
  }

  @override
  void initState() {
    super.initState();
    if(_filter==ReviewedWordFilter.all) {
      _loadNext();
    } else {
      unawaited(_setFilter(_filter));
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _setFilter(ReviewedWordFilter value) async {
    if(loadingFilter)return;
    setState(()=>loadingFilter=true);
    try {
      Set<String> ids;
      if(value==ReviewedWordFilter.all) {
        ids={};
      } else if(value==ReviewedWordFilter.saved) {
        ids=(await widget.database.savedSenses(_profileId,widget.course.id)).toSet();
      } else {
        final summary=await _loadMastery();
        ids=value==ReviewedWordFilter.due?summary.dueSenseIds:summary.weakSenseIds;
      }
      if(mounted) {
        setState((){_filter=value;_filterIds=ids;words.clear();_loadNext();});
      }
    } catch (_) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).saveFailed)));
    } finally {
      if(mounted)setState(()=>loadingFilter=false);
    }
  }

  void _loadNext() {
    final all=_filter==ReviewedWordFilter.all;
    final scope=_lessonIds==null?(all?null:_filterIds):(all?_lessonIds:_lessonIds.intersection(_filterIds));
    final page=widget.engine.search(widget.course.id,_search.text,limit:51,offset:words.length,senseIds:scope);
    hasMore=page.length>50;
    words.addAll(page.take(50));
  }

  String _skillLabel(AppLocalizations l,Skill skill)=>switch(skill){
    Skill.recognition=>l.courseRecognition,Skill.listening=>l.courseListening,Skill.production=>l.courseProduction,
    Skill.speech=>l.courseSpeech,Skill.scene=>l.courseScene,Skill.legacyComposite=>l.courseProgress,
  };
  String _skillStatus(AppLocalizations l,ReviewedSkillStatus status)=>switch(status){
    ReviewedSkillStatus.notLearned=>l.courseNotLearned,ReviewedSkillStatus.learned=>l.courseLearned,
    ReviewedSkillStatus.mastered=>l.courseMastered,
  };

  Future<void> _openWord(CourseWord word,{Skill? initialSkill}) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
      CourseWordScreen(engine:widget.engine,database:widget.database,course:widget.course,
        word:word,initialPracticeSkill:initialSkill)));
    await _refresh();
  }

  Future<void> _reviewWord(CourseWord word,CourseProgressSummary overview) async {
    final due=overview.dueSkills[word.senseId]??const <Skill>{};
    if(due.any((skill)=>[Skill.recognition,Skill.listening,Skill.production].contains(skill))) {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
        GuidedLearningScreen(learning:GuidedLearning(database:widget.database,engine:widget.engine,
          profileId:_profileId,courseId:widget.course.id,focus:GuidedFocus(GuidedFocusMode.mixed,
            lessonId:widget.lessonId,categoryId:widget.categoryId,senseId:word.senseId,dueOnly:true)),startNext:true)));
      await _refresh();
    } else {
      await _openWord(word,initialSkill:due.contains(Skill.speech)?Skill.speech:null);
    }
  }

  Widget _header(AppLocalizations l) => Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Padding(padding:const EdgeInsets.fromLTRB(16,16,16,0),child:FilledButton.icon(
      key:const ValueKey('open-reviewed-practice-hub'),
      onPressed:() async {
        await _openReviewedPracticeHub(context,widget.engine,widget.database,widget.course.id,lessonId:widget.lessonId,categoryId:widget.categoryId);
        await _refresh();
      },icon:const Icon(Icons.school),label:Text(l.practice))),
    Padding(padding:const EdgeInsets.fromLTRB(16,8,16,0),child:Wrap(spacing:8,runSpacing:8,children:[
      OutlinedButton.icon(key:const ValueKey('course-progress'),icon:const Icon(Icons.insights),label:Text(l.courseProgress),
        onPressed:()async {
          await _openReviewedCourseProgress(context,widget.engine,widget.database,widget.course);
          await _refresh();
        }),
      if(widget.engine.studyScenes(widget.course.id).isNotEmpty)
        OutlinedButton.icon(key:const ValueKey('reviewed-picture-dictionary'),
          icon:const Icon(Icons.auto_stories_outlined),label:Text(l.starterScenes),
          onPressed:()async{
            await Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>
              CourseStudySceneList(engine:widget.engine,courseId:widget.course.id,initialLessonId:widget.lessonId,initialCategoryId:widget.categoryId,
                onOpenWord:(ctx,word)=>Navigator.of(ctx).push(MaterialPageRoute<void>(builder:(_)=>
                  CourseWordScreen(engine:widget.engine,database:widget.database,course:widget.course,word:word))))));
            await _refresh();
          }),
    ])),
    Padding(padding:const EdgeInsets.fromLTRB(16,8,16,0),child:Wrap(spacing:8,runSpacing:4,children:[
      for(final filter in [ReviewedWordFilter.saved,ReviewedWordFilter.weak,ReviewedWordFilter.due])
        FilterChip(key:ValueKey('reviewed-words-${filter.name}'),
          label:Text(switch(filter){
            ReviewedWordFilter.saved=>l.courseSavedWords,
            ReviewedWordFilter.weak=>uiText(context,'Weak words'),
            _=>l.courseDue,
          }),selected:_filter==filter,onSelected:loadingFilter?null:(value)=>_setFilter(value?filter:ReviewedWordFilter.all)),
    ])),
    Padding(padding:const EdgeInsets.all(16),child:TextField(controller:_search,
      decoration:InputDecoration(labelText:l.searchWords,prefixIcon:const Icon(Icons.search)),
      onChanged:(_){if(!loadingFilter)setState((){words.clear();_loadNext();});})),
  ]);

  @override
  Widget build(BuildContext context) {
    final l=AppLocalizations.of(context);
    return Scaffold(appBar:AppBar(title:Text(widget.categoryId!=null?uiText(context,widget.engine.categoryTitle(widget.course.id,widget.categoryId!)):_lesson?.objectives.first??'${languageName(widget.course.sourceLocale)} → ${languageName(widget.course.targetLocale)}',maxLines:1,overflow:TextOverflow.ellipsis)),
      body:SafeArea(child:FutureBuilder<CourseProgressSummary>(future:_mastery,builder:(context,snapshot){
        final summary=snapshot.connectionState==ConnectionState.done?snapshot.data:null;
        final rows=loadingFilter||words.isEmpty?1:words.length+(hasMore?1:0);
        return ListView.builder(itemCount:rows+1,itemBuilder:(context,index){
          if(index==0)return _header(l);
          if(loadingFilter)return const Center(child:CircularProgressIndicator());
          if(words.isEmpty)return Center(child:Text(l.courseNoMatches));
          final i=index-1;
          if(i==words.length)return TextButton(onPressed:()=>setState(_loadNext),child:Text(l.nextWords));
          final word=words[i],picture=widget.engine.pictures[widget.course.id]?[word.senseId];
          return ListTile(
            leading:picture==null?null:SizedBox(width:56,height:56,child:VerifiedCoursePicture(
              key:ValueKey(picture.sha256),picture:picture,onReady:(_){},height:56,cacheWidth:160)),
            title:LexemeText(word.target),
            subtitle:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
              LexemeText(word.source),
              if(summary!=null)
                for(final skill in summary.statusFor(word.senseId).entries)
                  Text('${_skillLabel(l,skill.key)}: ${_skillStatus(l,skill.value)}'),
              if(snapshot.hasError)Text(l.courseSkillUnavailable),
            ]),
            trailing:summary!=null&&(_filter==ReviewedWordFilter.due||_filter==ReviewedWordFilter.weak)&&
              summary.dueSenseIds.contains(word.senseId)?IconButton(key:ValueKey('review-word:${word.senseId}'),
                tooltip:l.practice,icon:const Icon(Icons.play_arrow),onPressed:()=>_reviewWord(word,summary)):null,
            onTap:()=>_openWord(word),
          );
        });
      })));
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
  final V3Repository database;
  final Course course;
  final CourseWord word;
  final SpeechRecognition? recognition;
  final CourseSpeech? speechService;
  final Skill? initialPracticeSkill;
  const CourseWordScreen({super.key,required this.engine,required this.database,required this.course,required this.word,this.recognition,this.speechService,this.initialPracticeSkill});
  @override
  State<CourseWordScreen> createState()=>_CourseWordScreenState();
}
class _CourseWordScreenState extends State<CourseWordScreen> with WidgetsBindingObserver {
  final answer=TextEditingController();
  late final CourseSpeech speech;
  late final recognition=CourseRecognition(widget.recognition ?? DeviceSpeechRecognition());
  int _recognitionTicket=0;
  bool listening=false;
  bool speechAnswer=false;
  bool speechOnly=false,typingFallback=false;
  final session='course-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1<<30)}';
  bool busy=false,revealed=false,practice=false,rewarded=true;
  bool savingWord=false, savedLoadFailed=false, savingReminder=false;
  bool? savedWord;
  Future<void> _loadSavedWord() async {
    try {
      final ids=await widget.database.savedSenses(_profileId,widget.course.id);
      if(mounted) {
        setState((){
          savedWord=ids.contains(widget.word.senseId);
          savedLoadFailed=false;
        });
      }
    } catch (_) {
      if(mounted) setState(()=>savedLoadFailed=true);
    }
  }
  Future<void> _toggleSavedWord() async {
    if(savingWord||savedWord==null) return;
    final next=!savedWord!;
    setState(()=>savingWord=true);
    try {
      await widget.database.saveSense(_profileId,widget.course.id,widget.word.senseId,next,
        timestamp:DateTime.now().millisecondsSinceEpoch);
      if(mounted) setState(()=>savedWord=next);
    } catch (_) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).saveFailed)));
    } finally {
      if(mounted) setState(()=>savingWord=false);
    }
  }
  Future<void> _rateSelf(bool know) async {
    final database=widget.database;
    if(database is! FlashcardRepository||savingReminder)return;
    setState(()=>savingReminder=true);
    try{
      final updated=await (database as FlashcardRepository).rateFlashcard(_profileId,widget.course.id,
        widget.word.senseId,know:know,timestamp:DateTime.now().millisecondsSinceEpoch);
      if(mounted) {
        final lang=Localizations.localeOf(context).languageCode;
        final message=switch((lang,updated)){
          ('bn',true)=>'পর্যালোচনার স্মরণিকা হালনাগাদ হয়েছে।',
          ('bn',false)=>'স্মরণিকা ইতিমধ্যেই নির্ধারিত।',
          ('es',true)=>'Recordatorio de repaso actualizado.',
          ('es',false)=>'El recordatorio ya está programado.',
          (_,true)=>'Review reminder updated.',
          (_,false)=>'Review reminder is already scheduled.',
        };
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
      }
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).saveFailed)));
    }finally{
      if(mounted)setState(()=>savingReminder=false);
    }
  }
  bool get productionApproved => widget.engine.directRecallAvailable(
    widget.course.id, widget.word.senseId, Skill.production);
  bool get canType => !speechOnly&&productionApproved;
  bool get canSpeak => !typingFallback&&widget.engine.directRecallAvailable(
    widget.course.id, widget.word.senseId, Skill.speech);
  bool get canSubmit => speechAnswer ? canSpeak : canType;
  Outcome? outcome;
  String? pendingAnswer;
  int? pendingTime;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    speech=widget.speechService ?? CourseSpeech(TtsLocaleVoice(context.read<ProgressStore>()));
    if(widget.initialPracticeSkill==Skill.speech&&canSpeak) {
      practice=true;
      speechOnly=true;
    }
    unawaited(_loadSavedWord());
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if(state!=AppLifecycleState.resumed) {
      ++_recognitionTicket;
      unawaited(speech.stop());
      unawaited(recognition.cancel());
      if(mounted) setState(()=>listening=false);
    }
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ++_recognitionTicket;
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
    if(!canSubmit||busy||listening||revealed||outcome!=null||answerKey(answer.text).isEmpty||!answer.value.composing.isCollapsed) return;
    pendingAnswer??=answer.text;
    pendingTime??=DateTime.now().millisecondsSinceEpoch;
    setState(()=>busy=true);
    try {
      final result=speechAnswer?widget.engine.gradeSpeech(widget.course.id,widget.word.senseId,pendingAnswer!):widget.engine.grade(widget.course.id,widget.word.senseId,pendingAnswer!);
      final recorded=await widget.engine.recordProduction(widget.database,profileId:_profileId,
        courseId:widget.course.id,senseId:widget.word.senseId,eventId:'$session-answer',
        sessionId:session,answer:pendingAnswer!,timestamp:pendingTime!,firstAttempt:true,skill:speechAnswer?Skill.speech:Skill.production);
      if(recorded)unawaited(CourseBadges.afterRecordedDrill(widget.database,widget.engine,_profileId,widget.course.id));
      if(mounted) {
        HapticPrefs.play(context,result==Outcome.correct?PxHaptic.light:PxHaptic.medium);
        setState((){outcome=result;revealed=true;rewarded=recorded;});
      }
    } catch (_) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).saveFailed)));
    } finally {
      if(mounted) setState(()=>busy=false);
    }
  }
  Future<void> _recognize() async {
    if(!canSpeak||listening||busy||revealed||pendingAnswer!=null) return;
    final ticket=++_recognitionTicket;
    setState(()=>listening=true);
    await speech.stop();
    if(!mounted||!listening||ticket!=_recognitionTicket) return;
    final heard=await recognition.recognize(widget.word.target.locale);
    if(!mounted||!listening||ticket!=_recognitionTicket) return;
    setState((){
      listening=false;
      if(heard!=null) {
        answer.text=heard;
        speechAnswer=true;
      }
    });
    if(heard==null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(AppLocalizations.of(context).recognitionUnavailable)));
    }
    // The learner sees the transcript before submitting. A cancellation or
    // unconfirmed recognition never changes the course's progress.
  }

  Future<void> _cancelRecognition() async {
    final ticket=++_recognitionTicket;
    await recognition.cancel();
    if(mounted&&ticket==_recognitionTicket) setState(()=>listening=false);
  }

  @override
  Widget build(BuildContext context) {
    final l=AppLocalizations.of(context);
    final word=widget.word;
    final picture=widget.engine.pictures[widget.course.id]?[word.senseId];
    final scene=widget.engine.sceneFor(widget.course.id,word.senseId);
    return Scaffold(appBar:AppBar(title:widget.initialPracticeSkill==Skill.speech&&!typingFallback?
      const UiText('Speak it'):Text(l.practice)),body:SafeArea(child:ListView(
      padding:const EdgeInsets.all(20),children:[
        if ((!practice || revealed) && picture != null)
          VerifiedCoursePicture(
            key: ValueKey(picture.sha256), picture: picture, onReady: (_) {},
          ),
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
        if(!practice) ...[
          if(savedLoadFailed) TextButton(onPressed:_loadSavedWord,child:Text(l.retry))
          else OutlinedButton.icon(key:const ValueKey('save-course-word'),
            onPressed:savingWord||savedWord==null?null:_toggleSavedWord,
            icon:Icon(savedWord==true?Icons.bookmark:Icons.bookmark_border),
            label:Text(savedWord==true?l.courseRemoveSaved:l.courseSaveWord)),
        ],
        if(!practice&&widget.database is FlashcardRepository)...[
          const UiText('Self-check only: no automatic grade or XP.'),
          Wrap(spacing:8,children:[
            OutlinedButton(key:const ValueKey('reviewed-word-know'),onPressed:savingReminder?null:()=>_rateSelf(true),
              child:const UiText('I know it')),
            TextButton(key:const ValueKey('reviewed-word-again'),onPressed:savingReminder?null:()=>_rateSelf(false),
              child:const UiText('Practice again')),
          ]),
        ],
        if(!practice && (canType || canSpeak))
          FilledButton(onPressed:()=>setState(()=>practice=true),child:Text(l.practice)),
        if(!practice && scene!=null)
          OutlinedButton.icon(key:const ValueKey('open-course-scene'),icon:const Icon(Icons.image_search),
            label:Text(l.courseScene),onPressed:() async {
              await speech.stop();
              if(!context.mounted) return;
              final sceneSession='scene-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1<<30)}';
              int? timestamp;
              await Navigator.of(context).push(MaterialPageRoute<void>(
                builder:(_)=>CourseScenePracticeScreen(prompt:scene,
                  onListen:()=>_speak(word.target),
                  onRecord:(point) async {
                    final recorded=await widget.engine.recordScene(widget.database,
                      profileId:_profileId,courseId:widget.course.id,senseId:word.senseId,
                      eventId:sceneSession,sessionId:sceneSession,point:point,
                      timestamp:timestamp??=DateTime.now().millisecondsSinceEpoch);
                    if(recorded)unawaited(CourseBadges.afterRecordedDrill(widget.database,widget.engine,_profileId,widget.course.id));
                    return recorded;
                  })));
              await speech.stop();
            }),
        if(!practice && !canType && !canSpeak && scene==null) Text(l.directRecallUnavailable),
        if(practice&&!revealed) ...[
          TextField(controller:answer,readOnly:!canType,enabled:!busy&&!listening&&pendingAnswer==null,
            textDirection:localeIsRtl(word.target.locale)?TextDirection.rtl:TextDirection.ltr,
            decoration:InputDecoration(labelText:l.answer),
            onChanged:(_)=>setState(()=>speechAnswer=false),
            onSubmitted:(_)=>_check(),
          ),
          FilledButton(onPressed:busy||listening||!canSubmit?null:_check,child:Text(l.checkAnswer)),
          if(canSpeak) Text(l.recognitionNote),
          if(speechAnswer) const UiText('Review the recognized text, then check your answer.'),
          if(canSpeak) OutlinedButton.icon(onPressed:busy||pendingAnswer!=null?null:listening?_cancelRecognition:_recognize,icon:Icon(listening?Icons.stop:Icons.mic),label:Text(listening?l.stopListening:l.startMicrophone)),
          if(speechOnly&&productionApproved) TextButton(key:const ValueKey('course-speech-type-fallback'),
            onPressed:busy||listening||pendingAnswer!=null?null:()=>setState((){
              speechOnly=false;typingFallback=true;speechAnswer=false;answer.clear();
            }),child:const UiText('Type it')),
          TextButton(onPressed:busy||listening||pendingAnswer!=null?null:()=>setState(()=>revealed=true),child:Text(l.showAnswer)),
        ],
        if(outcome!=null) Text(outcome==Outcome.correct?l.correctAnswer:l.wrongAnswer),
        if(outcome!=null&&!rewarded) const UiText('Self-check only: no automatic grade or XP.'),
      ],
    )));
  }
}


