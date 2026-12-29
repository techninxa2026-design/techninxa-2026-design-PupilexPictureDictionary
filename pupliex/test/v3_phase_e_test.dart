import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/l10n/ui_locale.dart';
import 'package:pupliex/v3/guided/guided_screen.dart';
import 'package:pupliex/v3/multilingual/language_rules.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/guided/guided_learning.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_d_test.dart' show approvedFixture;
import 'v3_phase_d_speech_test.dart' show FakeVoice;

Json guidedFixture() {
  final raw=approvedFixture();
  final capabilities=['recognition','listening','production'];
  for(final row in [...records(raw,'courses'),...records(raw,'lessons')]) {
    row['capabilities']=capabilities;
  }
  for(final row in records(raw,'lexemes')) {
    if(row['senseId']=='bank-river'&&row['locale']=='en') row['headword']='river bank';
    if(row['senseId']=='bank-finance') row['acceptedVariants']=[switch(row['locale']) {'bn'=>'ব্যাঙ্ক','en'=>'financial bank','es'=>'entidad bancaria',_=>throw StateError('locale')}];
  }
  // Six additional distinct synthetic senses exercise quotas without
  // injecting any production-reviewed content.
  for(var i=0;i<6;i++) {
    final id='fixture-sense-$i';
    (raw['concepts'] as List).add({...records(raw,'concepts').first,'conceptId':'fixture-concept-$i','legacyWordIds':<String>[]});
    (raw['senses'] as List).add({...records(raw,'senses').first,'senseId':id,'conceptId':'fixture-concept-$i','legacyWordIds':<String>[]});
    for(final lang in ['en','bn','es']) {
      (raw['lexemes'] as List).add({...records(raw,'lexemes').first,'lexemeId':'$id-$lang',
        'senseId':id,'locale':lang,'headword':'synthetic-$lang-$i','acceptedVariants':<String>[]});
    }
    for(final lesson in records(raw,'lessons')) {
      (lesson['orderedSenseIds'] as List).add(id);
    }
  }
  return raw;
}

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late V3Database db;
  late MultilingualEngine engine;
  late GuidedLearning learning;
  const profile='guided-test-profile',course='en-bn';
  var now=1000000;
  Future<V3Database> reopen()=>V3Database.open(databaseFactoryFfi,'${dir.path}/test.sqlite');
  GuidedLearning service(V3Database d,{String direction=course})=>GuidedLearning(database:d,engine:engine,profileId:profile,courseId:direction,clock:()=>now,random:Random(12));

  setUp(() async {
    now=1000000;
    dir=await Directory.systemTemp.createTemp('phase-e-');
    db=await reopen();
    final catalog=Catalog.parse(guidedFixture());
    engine=MultilingualEngine.fromCatalog(catalog,verifiedActivePacks:{'fixture-pack@1.0.0'});
    await db.importCatalog(catalog);
    await db.createProfile(profile);
    learning=service(db);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive:true);
  });
  for (final direction in ['en-bn','bn-en','en-es']) {
    testWidgets('Reviewed production supports variant IME and grapheme tiles: $direction',(t) async {
      final active=service(db,direction:direction);
      final target=engine.word(direction,'bank-finance').target;
      final second=engine.word(direction,'bank-river').target;
      final seeded=GuidedSession(id:'fixture-production-$direction',revision:0,tasks:[
        GuidedTask('bank-finance',GuidedKind.production),
        GuidedTask('bank-river',GuidedKind.production),
      ]);
      await t.runAsync(() => db.writeGuidedCheckpoint(profile:profile,course:direction,
        session:seeded.id,expectedRevision:null,payload:seeded.toJson()));
      SharedPreferences.setMockInitialValues({});
      final store=await ProgressStore.load();
      addTearDown(store.dispose);
      await t.binding.setSurfaceSize(const Size(360,640));
      addTearDown(()=>t.binding.setSurfaceSize(null));
      final speech=CourseSpeech(FakeVoice());
      Future<void> until(bool Function() predicate) async {
        for(var i=0;i<100;i++) {
          await t.runAsync(()=>Future<void>.delayed(const Duration(milliseconds:20)));
          await t.pump(const Duration(milliseconds:40));
          if(predicate()) return;
        }
        fail('Reviewed production did not reach expected state');
      }
      Finder k(String key)=>find.byKey(ValueKey(key));
      Future<void> tap(String key) async {
        await until(()=>k(key).evaluate().isNotEmpty);
        await t.ensureVisible(k(key));
        await t.pumpAndSettle();
        await t.tap(k(key));
        await t.pump();
      }
      await t.runAsync(()=>t.pumpWidget(ChangeNotifierProvider<ProgressStore>.value(
        value:store,child:MaterialApp(
          supportedLocales:AppLocalizations.supportedLocales,
          localizationsDelegates:pupilexLocalizationDelegates,
          builder:(context,child)=>MediaQuery(
            data:MediaQuery.of(context).copyWith(
              disableAnimations:direction=='en-es',
              textScaler:TextScaler.linear(direction=='en-es'?2:1),
              viewInsets:direction=='en-es'?const EdgeInsets.only(bottom:260):EdgeInsets.zero,
            ),child:child!,
          ),
          home:GuidedLearningScreen(learning:active,speechService:speech),
        ),
      )));
      await until(()=>k('guided-answer').evaluate().isNotEmpty);
      final field=t.widget<TextField>(k('guided-answer'));
      expect(field.hintLocales,[Locale(target.locale)]);
      await tap('guided-production-hint');
      expect(k('guided-production-hint-text'),findsOneWidget);
      final answer=target.variants.first;
      final controller=field.controller!;
      controller.value=TextEditingValue(text:answer,selection:TextSelection.collapsed(offset:answer.length),composing:TextRange(start:0,end:answer.length));
      await t.pumpAndSettle();
      expect(t.widget<FilledButton>(k('guided-production-check')).onPressed,isNull);
      controller.value=TextEditingValue(text:answer,selection:TextSelection.collapsed(offset:answer.length));
      await t.pumpAndSettle();
      expect(t.widget<FilledButton>(k('guided-production-check')).onPressed,isNotNull);
      await tap('guided-production-check');
      await until(()=>k('guided-advance').evaluate().isNotEmpty);
      expect((await t.runAsync(()=>active.load()))!.feedback,Outcome.correct);
      await tap('guided-advance');
      await until(()=>k('guided-answer').evaluate().isNotEmpty);
      await tap('guided-production-tiles');
      final tiles=graphemeTiles(second.headword);
      expect(find.byWidgetPredicate((w)=>w is OutlinedButton&&w.key.toString().contains('guided-tile:')),findsNWidgets(tiles.length));
      // Wrong first attempt, undo, clear, then a reversed order if possible.
      await tap('guided-tile:0');
      await tap('guided-tile-undo');
      expect(t.widget<OutlinedButton>(k('guided-tile:0')).onPressed,isNotNull);
      for(var i=tiles.length-1;i>=0;i--) { await tap('guided-tile:$i'); }
      await tap('guided-production-check');
      await until(()=>k('guided-advance').evaluate().isNotEmpty);
      expect((await t.runAsync(()=>active.load()))!.feedback,Outcome.incorrect);
      expect(k('guided-production-shake'),direction=='en-es'?findsNothing:findsOneWidget);
      await tap('guided-advance');
      await until(()=>k('guided-answer').evaluate().isNotEmpty);
      await tap('guided-production-tiles');
      for(var i=0;i<tiles.length;i++) { await tap('guided-tile:$i'); }
      await tap('guided-production-check');
      await until(()=>k('guided-advance').evaluate().isNotEmpty);
      final result=(await t.runAsync(()=>active.load()))!;
      expect(result.feedback,Outcome.correct);
      expect(result.xp,10);
      expect(result.correct,1);
      expect(t.takeException(),isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  test('deterministic new lesson teaches five before testing; unique choices and sense slots',() {
    final planner=GuidedPlanner(engine,course);
    final a=planner.plan(progress:[],exposures:{},now:now,seed:42);
    final b=planner.plan(progress:[],exposures:{},now:now,seed:42);
    expect(a.map((t)=>t.toJson()).toList(),b.map((t)=>t.toJson()).toList());
    expect(a.take(5).every((t)=>t.kind==GuidedKind.teach),isTrue);
    expect(a.skip(5).map((t)=>t.kind),everyElement(GuidedKind.recognition));
    expect(a.take(5).map((t)=>t.senseId),a.skip(5).map((t)=>t.senseId));
    for(final task in a.skip(5)) {
      expect(task.options,contains(task.senseId));
      expect(task.options.toSet(),hasLength(task.options.length));
    }
  });
  test('homographs and overlapping accepted answers never form ambiguous recognition tasks',() {
    final raw=guidedFixture();
    for(final row in records(raw,'lexemes')) {
      if(row['locale']=='en'&&row['senseId']=='bank-river') row['headword']='bank';
      if(row['locale']=='bn'&&row['senseId']=='fixture-sense-0') row['acceptedVariants']=['ব্যাংক'];
    }
    final e=MultilingualEngine.fromCatalog(Catalog.parse(raw),verifiedActivePacks:{'fixture-pack@1.0.0'});
    final planner=GuidedPlanner(e,course);
    expect(planner.exercise(e.word(course,'bank-finance'),GuidedKind.recognition,Random(1)),isNull);
    expect(planner.exercise(e.word(course,'bank-finance'),GuidedKind.production,Random(1)),isNull);
    final task=planner.exercise(e.word(course,'fixture-sense-1'),GuidedKind.recognition,Random(1))!;
    expect(task.options.toSet().containsAll(['bank-finance','fixture-sense-0']),isFalse);
    expect(task.options.toSet().length,task.options.length);
  });
  test('no bypass or duplicate credit across concurrent submits, wrong retry, close and resume',() async {
    var s=(await learning.start())!;
    await expectLater(learning.answer(s,'anything'),throwsA(isA<DataViolation>()));
    expect(()=>learning.skip(s),throwsA(isA<DataViolation>()));
    while(s.current.kind==GuidedKind.teach) {
      s=await learning.advance(s);
    }
    expect(await db.guidedExposures(profile,course),hasLength(5));
    expect(await db.courseProgress(profile,course),isEmpty);
    expect(await db.db.query('activity'),hasLength(1));
    expect(await db.db.query('events'),isEmpty);
    final task=s.current;
    final wrong=task.options.firstWhere((id)=>id!=task.senseId);
    final responses=await Future.wait([learning.answer(s,wrong),learning.answer(s,task.senseId)]);
    s=responses.first;
    expect(s.stage,GuidedStage.feedback);
    expect((await db.db.query('events')).length,1);
    expect(s.xp,0);
    expect(s.feedback,Outcome.incorrect);
    final revision=s.revision;
    await db.close();
    db=await reopen();
    learning=service(db);
    s=(await learning.start())!;
    expect(s.stage,GuidedStage.feedback);
    expect(s.revision,revision);
    expect(s.current.senseId,task.senseId);
    s=await learning.advance(s);
    expect(s.stage,GuidedStage.retry);
    s=await learning.answer(s,task.senseId);
    expect(s.stage,GuidedStage.retryFeedback);
    expect(s.correct,0);
    expect(s.xp,0);
    final p=(await db.progress(profile,course,task.senseId,Skill.recognition))!;
    expect(p['wrong'],1);expect(p['correct'],0);expect(p['box'],0);
    expect(p['due_at'],now+600000);
    s=await learning.advance(s);
    final second=s.current;
    s=await learning.answer(s,second.senseId);
    expect(s.xp,10);
    s=await learning.advance(s);
    s=await learning.skip(s);
    expect(s.skipped,1);
    expect((await db.db.rawQuery('SELECT SUM(earned_xp) AS xp FROM events')).single['xp'],10);
    expect(await db.recordEvent(LearningEvent(id:'repeat-early',profileId:profile,courseId:course,
      senseId:second.senseId,sessionId:'reopened-word',skill:Skill.recognition,outcome:Outcome.correct,
      firstAttempt:true,timestamp:now+1,earnedXp:10)),isFalse);
    expect((await db.db.rawQuery('SELECT SUM(earned_xp) AS xp FROM events')).single['xp'],10);
    expect(await db.progress(profile,'en-es',task.senseId,Skill.recognition),isNull);
    expect(await db.guidedExposures(profile,'en-es'),isEmpty);
    final other=(await service(db,direction:'en-es').start())!;
    expect(other.cursor,0);
    expect(other.xp,0);
  });
  test('due weak review and next eligible skill; no premature repeat of graded skill',() async {
    Future<void> event(String sense,Outcome outcome)=>db.recordEvent(LearningEvent(
      id:'event-$sense',profileId:profile,courseId:course,senseId:sense,sessionId:'previous',
      skill:Skill.recognition,outcome:outcome,firstAttempt:true,timestamp:now,earnedXp:outcome==Outcome.correct?10:0)).then((_) {});
    await event('bank-finance',Outcome.incorrect);
    await event('bank-river',Outcome.correct);
    final planner=GuidedPlanner(engine,course);
    Future<List<GuidedTask>> plan()=>db.courseProgress(profile,course).then((rows)=>planner.plan(progress:rows,exposures:{},now:now,seed:1));
    var tasks=await plan();
    expect(tasks.any((x)=>x.senseId=='bank-finance'),isFalse);
    expect(tasks.any((x)=>x.senseId=='bank-river'&&x.kind==GuidedKind.recognition),isFalse);
    expect(tasks.any((x)=>x.senseId=='bank-river'&&x.kind==GuidedKind.listening),isTrue);
    now+=600000;
    tasks=await plan();
    expect(tasks.any((x)=>x.senseId=='bank-finance'&&x.kind==GuidedKind.recognition),isTrue);
  });
  test('failed checkpoint transaction rolls back event and exposure, preserving original cursor',() async {
    final s=(await learning.start())!;
    final event=LearningEvent(id:'rollback-test',profileId:profile,courseId:course,
      senseId:'bank-finance',sessionId:s.id,skill:Skill.recognition,outcome:Outcome.correct,
      firstAttempt:true,timestamp:now,earnedXp:10);
    await expectLater(db.writeGuidedCheckpoint(profile:profile,course:course,session:s.id,
      expectedRevision:s.revision,payload:s.toJson(),event:event,exposure:'bank-finance',
      beforeCommit:() async=>throw StateError('simulated interruption')),throwsStateError);
    expect(await db.db.query('events'),isEmpty);
    expect(await db.guidedExposures(profile,course),isEmpty);
    expect((await learning.load())!.revision,s.revision);
  });
  test('completed session advances to listening, requires audio cue, and skip creates no grade',() async {
    var s=(await learning.start())!;
    while(!s.complete) {
      if(s.stage==GuidedStage.prompt&&s.current.kind!=GuidedKind.teach) {
        s=await learning.answer(s,s.current.senseId);
      } else {
        s=await learning.advance(s);
      }
    }
    expect(s.xp,75);
    expect(s.correct,5);
    final finished=s.id;
    expect((await learning.start())!.id,finished);
    s=(await learning.start(next:true))!;
    expect(s.id,isNot(finished));
    while(s.current.kind==GuidedKind.teach) {s=await learning.advance(s);}
    expect(s.current.kind,GuidedKind.listening);
    final sense=s.current.senseId;
    await expectLater(learning.answer(s,sense),throwsA(isA<DataViolation>()));
    s=await learning.skip(s);
    expect(await db.progress(profile,course,sense,Skill.listening),isNull);
    expect(s.skipped,1);
    expect(s.current.kind,GuidedKind.listening);
    final heard=s.current.senseId;
    s=await learning.answer(s,heard,cueReady:true);
    expect((await db.progress(profile,course,heard,Skill.listening))!['correct'],1);
    expect((await db.progress(profile,course,heard,Skill.recognition))!['correct'],1);
    expect(s.xp,10);
    final next=GuidedPlanner(engine,course).plan(progress:await db.courseProgress(profile,course),
      exposures:await db.guidedExposures(profile,course),now:now,seed:42);
    expect(next.any((t)=>t.senseId==heard&&t.kind==GuidedKind.production),isTrue);
  });

  test('picture prompt must report verified decoded cue before accepting a choice',() async {
    final catalog=Catalog.parse(guidedFixture());
    final pictured=MultilingualEngine.fromCatalog(catalog,
      verifiedActivePacks:{'fixture-pack@1.0.0'},
      verifiedPictures:{course:{'bank-finance':const CoursePicture('test-only.webp','test',1)}});
    final service=GuidedLearning(database:db,engine:pictured,profileId:profile,courseId:course,clock:()=>now,random:Random(1));
    var s=(await service.start())!;
    while(s.current.kind==GuidedKind.teach) {s=await service.advance(s);}
    expect(s.current.senseId,'bank-finance');
    expect(s.current.picture,isTrue);
    await expectLater(service.answer(s,s.current.senseId),throwsA(isA<DataViolation>()));
    expect(await db.db.query('events'),isEmpty);
    s=await service.skip(s);
    expect(s.skipped,1);
    expect(await db.db.query('events'),isEmpty);
  });

  testWidgets('guided entry shows teach-first screen and persists Next action on rebuild',(t) async {
    const nextKey=ValueKey('guided-advance');
    final voice=CourseSpeech(FakeVoice());
    Widget app()=>MaterialApp(supportedLocales:AppLocalizations.supportedLocales,
      localizationsDelegates:pupilexLocalizationDelegates,
      home:GuidedLearningScreen(learning:learning,speechService:voice));
    Future<void> waitFor( String label) async {
      for(var i=0;i<60;i++) {
        await t.runAsync(()=>Future<void>.delayed(const Duration(milliseconds:20)));
        await t.pump(const Duration(milliseconds:40));
        if(find.text(label).evaluate().isNotEmpty) return;
      }
      fail('Timed out waiting for $label');
    }
    await t.runAsync(()=>t.pumpWidget(app()));
    await waitFor('Step 1 of 10');
    expect(find.text('Meet a new word'),findsOneWidget);
    expect(find.text('Check answer'),findsNothing);
    await t.runAsync(()=>t.tap(find.byKey(nextKey)));
    await waitFor('Step 2 of 10');
    await t.pumpWidget(const SizedBox.shrink());
    await t.runAsync(()=>t.pumpWidget(app()));
    await waitFor('Step 2 of 10');
    expect(t.takeException(),isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  for (final (direction, expectedLocale, autoSpeak, available) in [
    ('en-bn', 'bn-BD', true, true),
    ('bn-en', 'en-US', true, true),
    ('en-es', 'es-ES', true, true),
    ('en-bn', 'bn-BD', false, true),
    ('en-bn', 'bn-BD', true, false),
  ]) {
    testWidgets('Listening uses the target voice and gates answers ($direction, auto: $autoSpeak, voice: $available)', (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = await ProgressStore.load();
      store.updateSettings(autoSpeak: autoSpeak);
      addTearDown(store.dispose);
      final active = service(db, direction: direction);
      final voice = FakeVoice()..allow = available;
      final speech = CourseSpeech(voice);
      final data = await t.runAsync(() async {
        var s = (await active.start())!;
        while (!s.complete) {
          if (s.stage == GuidedStage.prompt && s.current.kind != GuidedKind.teach) {
            s = await active.answer(s, s.current.senseId);
          } else {
            s = await active.advance(s);
          }
        }
        s = (await active.start(next: true))!;
        while (s.current.kind == GuidedKind.teach) {
          s = await active.advance(s);
        }
        return (session: s, eventCount: (await db.db.query('events')).length);
      });
      final s = data!.session;
      expect(s.current.kind, GuidedKind.listening);
      final target = engine.word(direction, s.current.senseId).target;
      final say = 'say:${target.headword}:false';
      final option = find.byKey(ValueKey('guided-option:${s.current.senseId}'));
      final listen = find.byKey(const ValueKey('guided-listen'));
      bool optionEnabled() => option.evaluate().isNotEmpty &&
          t.widget<OutlinedButton>(option).onPressed != null;
      Future<void> waitUntil(bool Function() predicate) async {
        for (var i = 0; i < 80; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await t.pump(const Duration(milliseconds: 40));
          if (predicate()) return;
        }
        fail('Listening cue did not reach expected state');
      }
      await t.runAsync(() => t.pumpWidget(
        ChangeNotifierProvider<ProgressStore>.value(
          value: store,
          child: MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: pupilexLocalizationDelegates,
            home: GuidedLearningScreen(learning: active, speechService: speech),
          ),
        ),
      ));
      await waitUntil(() => listen.evaluate().isNotEmpty);
      if (autoSpeak && available) {
        await waitUntil(optionEnabled);
        expect(voice.calls, containsAllInOrder(['locale:$expectedLocale', say]));
        expect(voice.calls.where((call) => call == say), hasLength(1));
      } else {
        if (autoSpeak) {
          await waitUntil(() => voice.calls.contains('locale:$expectedLocale'));
        } else {
          await t.pump(const Duration(milliseconds: 400));
          expect(voice.calls.where((call) => call.startsWith('locale:')), isEmpty);
        }
        expect(optionEnabled(), isFalse);
        expect(voice.calls.where((call) => call == say), isEmpty);
        voice.allow = true;
        await waitUntil(() => t.widget<OutlinedButton>(listen).onPressed != null);
        await t.tap(listen);
        await waitUntil(optionEnabled);
        expect(voice.calls, containsAllInOrder(['locale:$expectedLocale', say]));
      }
      final priorCount = voice.calls.where((call) => call == say).length;
      await t.tap(listen);
      await waitUntil(() => optionEnabled() &&
          voice.calls.where((call) => call == say).length == priorCount + 1);
      expect(await t.runAsync(() async => (await db.db.query('events')).length), data.eventCount);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump();
      await store.flush();
    });
  }

  test('v1 schema upgrades in place; existing profile and data survive',() async {
    final event=LearningEvent(id:'before-upgrade',profileId:profile,courseId:course,senseId:'bank-finance',
      sessionId:'original',skill:Skill.production,outcome:Outcome.correct,firstAttempt:true,timestamp:now,earnedXp:10);
    await db.recordEvent(event);
    await db.db.execute('DROP TABLE reviewed_badges');
    await db.db.execute('DROP TABLE reviewed_memory_matches');
    await db.db.execute('DROP TABLE reviewed_lightning_steps');
    await db.db.execute('DROP TABLE reviewed_bonus_events');
    await db.db.execute('DROP TABLE reviewed_round_results');
    await db.db.execute('DROP TABLE reviewed_goal_preferences');
    await db.db.execute('DROP TABLE course_goal_days');
    await db.db.execute('DROP INDEX reviewed_events_course_time');
    await db.db.execute('DROP TABLE focused_guided_sessions');
    await db.db.execute('DROP TABLE flashcard_reviews');
    await db.db.execute('DROP TABLE guided_exposure');
    await db.db.execute('DROP TABLE guided_sessions');
    await db.db.execute('PRAGMA user_version=1');
    await db.close();
    db=await reopen();
    expect((await db.progress(profile,course,'bank-finance',Skill.production))!['correct'],1);
    expect((await db.db.query('events')).single['id'],'before-upgrade');
    expect(await db.guidedCheckpoint(profile,course),isNull);
    expect(await db.guidedExposures(profile,course),isEmpty);
    expect(await db.db.getVersion(),V3Database.version);
  });
}

