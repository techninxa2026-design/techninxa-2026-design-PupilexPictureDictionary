import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/l10n/ui_locale.dart';
import 'package:pupliex/l10n/ui_text.dart';
import 'package:pupliex/widgets/px_button.dart';
import 'package:pupliex/widgets/interface_language_picker.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'v3_phase_d_test.dart' show approvedFixture, approvedDirectFixture;
import 'v3_phase_d_recognition_test.dart' show FakeRecognition;
import 'v3_phase_d_speech_test.dart' show FakeVoice;

class RecordingCourseRepository implements V3Repository {
  final events = <LearningEvent>[];
  final saves = <String,Set<String>>{};
  @override
  Future<bool> recordEvent(LearningEvent event) async {
    events.add(event);
    return true;
  }
  @override
  Future<void> importCatalog(Catalog catalog) async {}
  @override
  Future<List<Json>> lexemesFor(String courseId,String locale,{int limit=50,int offset=0}) async => [];
  @override
  Future<Json?> progress(String profileId,String courseId,String senseId,Skill skill) async => null;
  @override
  Future<void> saveSense(String profileId,String courseId,String senseId,bool saved,{required int timestamp}) async {
    final set=saves.putIfAbsent(courseId,()=>{});
    if(saved) {set.add(senseId);} else {set.remove(senseId);}
  }
  @override
  Future<List<String>> savedSenses(String profileId,String courseId) async => saves[courseId]?.toList()??[];
}

class NearRecognition extends FakeRecognition {
  @override
  Future<void> listen(String locale,{required void Function(double) onLevel,required void Function(String,bool) onResult}) async {
    selected.add(locale);
    onResult('bancx',true);
  }
}

void main() {
  test('Interface language persists independently from course selection',() async {
    SharedPreferences.setMockInitialValues({'pupilex.v3.selectedCourse':'en-bn'});
    final controller=UiLocaleController();
    addTearDown(controller.dispose);
    expect(await controller.choose('bn'),isTrue);
    expect(await UiLocaleController.load(),'bn');
    expect(await controller.choose('es'),isTrue);
    expect(await UiLocaleController.load(),'es');
    expect(await controller.choose('unknown'),isFalse);
    final prefs=await SharedPreferences.getInstance();
    expect(prefs.getString('pupilex.v3.selectedCourse'),'en-bn');
    expect(controller.locale.languageCode,'es');
  });
  testWidgets('Localized copy updates on the existing route without changing learning text',(t) async {
    SharedPreferences.setMockInitialValues({});
    final controller=UiLocaleController();
    addTearDown(controller.dispose);
    await t.pumpWidget(ChangeNotifierProvider.value(value:controller,
      child:Consumer<UiLocaleController>(builder:(context,locale,_)=>MaterialApp(
        locale:locale.locale,
        supportedLocales:AppLocalizations.supportedLocales,
        localizationsDelegates:pupilexLocalizationDelegates,
        home:const Scaffold(body:Column(children:[
          UiText('Discover words.'),
          PxButton(label:'Continue'),
          Text('apple'),
        ])),
      ))));
    await t.pumpAndSettle();
    expect(find.text('Discover words.'),findsOneWidget);
    expect(await controller.choose('bn'),isTrue);
    await t.pumpAndSettle();
    expect(find.text('শব্দ আবিষ্কার করুন।'),findsOneWidget);
    expect(MaterialLocalizations.of(t.element(find.byType(Scaffold))).backButtonTooltip, isNot('Back'));
    expect(find.text('চালিয়ে যান'),findsOneWidget);
    expect(find.text('apple'),findsOneWidget);
    expect(await controller.choose('es'),isTrue);
    await t.pumpAndSettle();
    expect(find.text('Descubre palabras.'),findsOneWidget);
    expect(find.text('Continuar'),findsOneWidget);
    expect(find.text('apple'),findsOneWidget);
    expect(t.takeException(),isNull);
  });

  testWidgets('Language picker switches labels and counts without translating the answer',(t) async {
    SharedPreferences.setMockInitialValues({});
    final controller=UiLocaleController();
    addTearDown(controller.dispose);
    await t.pumpWidget(ChangeNotifierProvider.value(
      value:controller,
      child:Consumer<UiLocaleController>(
        builder:(context,locale,_)=>MaterialApp(
          locale:locale.locale,
          supportedLocales:AppLocalizations.supportedLocales,
          localizationsDelegates:pupilexLocalizationDelegates,
          home:Scaffold(
            appBar:AppBar(actions:const [InterfaceLanguagePicker()]),
            body:Builder(builder:(context)=>Column(children:[
              const UiText('Picture gallery'),
              Text(uiArgs(context,'Word {a} of {b}',[2,10])),
              const Text('Save'), // A vocabulary answer, not an interface label.
            ])),
          ),
        ),
      ),
    ));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('interface-language-picker')));
    await t.pumpAndSettle();
    await t.tap(find.text('বাংলা'));
    await t.pumpAndSettle();
    expect(find.text('ছবির গ্যালারি'),findsOneWidget);
    expect(find.text('10-এর মধ্যে শব্দ 2'),findsOneWidget);
    expect(find.text('Save'),findsOneWidget);
    await t.tap(find.byKey(const ValueKey('interface-language-picker')));
    await t.pumpAndSettle();
    await t.tap(find.text('Español'));
    await t.pumpAndSettle();
    expect(find.text('Galería de imágenes'),findsOneWidget);
    expect(find.text('Palabra 2 de 10'),findsOneWidget);
    expect(find.text('Save'),findsOneWidget);
    expect(await UiLocaleController.load(),'es');
    expect(t.takeException(),isNull);
  });

  testWidgets('A study-only word cannot enter unapproved or ambiguous practice',(t) async {
    final catalog = Catalog.parse(approvedFixture());
    final engine = MultilingualEngine.fromCatalog(catalog,
      verifiedActivePacks:{'fixture-pack@1.0.0'});
    final course = engine.courses['en-es']!;
    final recorder = RecordingCourseRepository();
    await t.pumpWidget(MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:AppLocalizations.localizationsDelegates,
      home:CourseWordScreen(engine:engine,database:recorder,course:course,
        word:engine.word(course.id,'bank-finance'),
        recognition:FakeRecognition(),speechService:CourseSpeech(FakeVoice())),
    ));
    await t.pumpAndSettle();
    expect(find.widgetWithText(FilledButton,'Practice'),findsNothing);
    expect(find.text('Direct recall is unavailable for this word. Study the word or use an eligible guided exercise.'),findsOneWidget);
    expect(find.byType(TextField),findsNothing);
    expect(recorder.events,isEmpty);
  });

  testWidgets('Course word save and remove are scoped to the displayed course',(t) async {
    final engine=MultilingualEngine.fromCatalog(Catalog.parse(approvedDirectFixture()),
      verifiedActivePacks:{'fixture-pack@1.0.0'});
    final course=engine.courses['en-es']!;
    final recorder=RecordingCourseRepository();
    await t.pumpWidget(MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:AppLocalizations.localizationsDelegates,
      home:CourseWordScreen(engine:engine,database:recorder,course:course,
        word:engine.word(course.id,'bank-finance'),speechService:CourseSpeech(FakeVoice())),
    ));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('save-course-word')));
    await t.pumpAndSettle();
    expect(find.text('Remove saved word'),findsOneWidget);
    expect(recorder.saves['en-es'],{'bank-finance'});
    expect(recorder.saves['en-bn'],isNull);
    await t.tap(find.byKey(const ValueKey('save-course-word')));
    await t.pumpAndSettle();
    expect(find.text('Save word'),findsOneWidget);
    expect(recorder.saves['en-es'],isEmpty);
    expect(recorder.events,isEmpty);
  });

  testWidgets('Reviewed speech grades confirmed near transcript, not edited typing',(t) async {
    final engine=MultilingualEngine.fromCatalog(Catalog.parse(approvedDirectFixture()),verifiedActivePacks:{'fixture-pack@1.0.0'});
    final course=engine.courses['en-es']!;
    final recorder=RecordingCourseRepository();
    final microphone=NearRecognition();
    await t.pumpWidget(MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:pupilexLocalizationDelegates,
      home:CourseWordScreen(engine:engine,database:recorder,course:course,word:engine.word(course.id,'bank-finance'),
        recognition:microphone,speechService:CourseSpeech(FakeVoice())),
    ));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton,'Practice'));
    await t.pumpAndSettle();
    await t.tap(find.text('Start microphone'));
    await t.pumpAndSettle();
    expect(recorder.events,isEmpty);
    expect(microphone.selected,['es_ES']);
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text,'bancx');
    await t.tap(find.text('Check answer'));
    await t.pumpAndSettle();
    expect(recorder.events,hasLength(1));
    expect(recorder.events.single.skill,Skill.speech);
    expect(recorder.events.single.outcome,Outcome.correct);
    expect(recorder.events.single.earnedXp,10);
    expect(find.text('Correct!'),findsOneWidget);
    expect(t.takeException(),isNull);
  });

  testWidgets('Recognized text requires confirmation; an edited transcript counts as typing',(t) async {
    final catalog=Catalog.parse(approvedDirectFixture());
    final engine=MultilingualEngine.fromCatalog(catalog,
      verifiedActivePacks:{'fixture-pack@1.0.0'});
    final course=engine.courses['en-es']!;
    final word=engine.words(course.id).firstWhere((w)=>w.senseId=='bank-finance');
    final recorder=RecordingCourseRepository();
    final microphone=FakeRecognition();
    await t.pumpWidget(MaterialApp(
      supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:pupilexLocalizationDelegates,
      home:CourseWordScreen(engine:engine,database:recorder,course:course,word:word,
        recognition:microphone,speechService:CourseSpeech(FakeVoice())),
    ));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton,'Practice'));
    await t.pumpAndSettle();
    await t.tap(find.text('Start microphone'));
    await t.pumpAndSettle();
    expect(recorder.events,isEmpty);
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text,'manzana');
    expect(find.text('Review the recognized text, then check your answer.'),findsOneWidget);
    await t.enterText(find.byType(TextField),'banco');
    await t.pumpAndSettle();
    await t.tap(find.text('Check answer'));
    await t.pumpAndSettle();
    expect(recorder.events,hasLength(1));
    expect(recorder.events.single.skill,Skill.production);
    expect(recorder.events.single.outcome,Outcome.correct);
    expect(t.takeException(),isNull);
  });
}

