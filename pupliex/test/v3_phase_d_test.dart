import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/packs.dart';
import 'package:pupliex/v3/multilingual/course_startup.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/multilingual/language_rules.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'v3_phase_a_test.dart' show fixtureCatalog;

Json approvedFixture() {
    final raw=fixtureCatalog();
    for(final key in ['rights','senses','lexemes','courses']) {
      for(final row in records(raw,key)) {
        row['reviewStatus']='approved';
        if(key=='rights') {
          row['commercialUse']=true;row['redistribution']=true;
          row['reviewerId']='synthetic-test-only';row['reviewedAt']=1;
        }
        if(key=='lexemes') {
          final s=row['senseId']=='bank-finance';
          row['headword']=switch(row['locale']) {
            'en'=>'bank','bn'=>s?'ব্যাংক':'তীর','es'=>s?'banco':'orilla',_=>throw StateError('locale'),
          };
        }
      }
    }
    return raw;
}

// Independent synthetic prompt identities and explicitly approved skills.
Json approvedDirectFixture() {
  final raw = approvedFixture();
  for (final group in ['courses', 'lessons']) {
    for (final row in records(raw, group)) {
      row['capabilities'] = ['recognition', 'production', 'speech'];
    }
  }
  for (final row in records(raw, 'lexemes')) {
    if (row['locale'] == 'en') {
      row['headword'] = row['senseId'] == 'bank-finance' ? 'financial bank' : 'river bank';
    }
  }
  return raw;
}

void main() {
  test('Spanish accents normalize canonically but are never dropped for scoring',(){
    expect(answerKey('  ÁRBOL  '),answerKey('árbol'));
    expect(answerKey('si'),isNot(answerKey('sí')));
    expect(searchKey('Árbol','es'),'arbol');
    expect(searchKey('año','es'),isNot(searchKey('ano','es')));
  });
  test('Bengali signs are retained and input uses grapheme boundaries',(){
    expect(answerKey('কাল'),isNot(answerKey('কল')));
    expect(graphemeTiles('কা'),hasLength(1));
    expect(graphemeTiles('á'),['á']);
    expect(searchKey('কাল','bn'),isNot(searchKey('কল','bn')));
  });
  test('Voice selection never silently switches languages; direction respects script',(){
    expect(matchingVoiceLocale('bn-BD',['en_US','bn_IN','bn_BD']),'bn_BD');
    expect(matchingVoiceLocale('es-MX',['es_ES','en_US']),'es_ES');
    expect(matchingVoiceLocale('bn',['en_US']),isNull);
    expect(localeIsRtl('ar'),isTrue);
    expect(localeIsRtl('az-Arab'),isTrue);
    expect(localeIsRtl('ar-Latn'),isFalse);
    expect(localeIsRtl('bn'),isFalse);
  });
  test('Pending or unverified courses never become advertised learning courses',(){
    final c=Catalog.parse(fixtureCatalog());
    expect(MultilingualEngine.fromCatalog(c,verifiedActivePacks:{'fixture-pack@1.0.0'}).courses,isEmpty);
  });
  test('Synthetic approved catalog preserves source/target direction and homographs',(){
    final raw=approvedFixture();
    final c=Catalog.parse(raw);
    expect(MultilingualEngine.fromCatalog(c,verifiedActivePacks:{}).courses,isEmpty);
    final e=MultilingualEngine.fromCatalog(c,verifiedActivePacks:{'fixture-pack@1.0.0'});
    expect(e.courses,hasLength(3));
    expect(e.search('en-bn','bank'),hasLength(2));
    expect(e.search('en-bn','banco'),isEmpty);
    expect(e.grade('en-bn','bank-finance','ব্যাংক'),Outcome.correct);
    expect(e.grade('en-bn','bank-finance','bank'),Outcome.incorrect);
    expect(e.grade('bn-en','bank-finance','bank'),Outcome.correct);
    expect(e.grade('en-es','bank-river','orilla'),Outcome.correct);
    expect(e.grade('en-es','bank-river','banco'),Outcome.incorrect);
  });

  test('Direct recall fails closed for ambiguous or unsupported prompts', () {
    final raw = approvedFixture();
    for (final group in ['courses','lessons']) {
      for (final row in records(raw,group)) {
        row['capabilities'] = ['recognition','production'];
      }
    }
    final engine = MultilingualEngine.fromCatalog(Catalog.parse(raw),
      verifiedActivePacks:{'fixture-pack@1.0.0'});
    expect(engine.directRecallAvailable('en-bn','bank-finance',Skill.production),isFalse);
    expect(engine.directRecallAvailable('en-es','bank-river',Skill.production),isFalse);
    expect(engine.directRecallAvailable('bn-en','bank-finance',Skill.production),isTrue);
    expect(engine.directRecallAvailable('bn-en','bank-finance',Skill.speech),isFalse);
    final unique = MultilingualEngine.fromCatalog(Catalog.parse(approvedDirectFixture()),
      verifiedActivePacks:{'fixture-pack@1.0.0'});
    expect(unique.directRecallAvailable('en-es','bank-finance',Skill.production),isTrue);
    expect(unique.directRecallAvailable('en-es','bank-finance',Skill.speech),isTrue);
  });

  test('Reviewed speech transcript uses grapheme similarity without loosening typing or accepting another sense', () {
    final raw=approvedDirectFixture();
    for(final row in records(raw,'lexemes')) {
      if(row['senseId']=='bank-finance'&&row['locale']=='es') {
        row['headword']='canta'; row['acceptedVariants']=['cantar'];
      }
      if(row['senseId']=='bank-river'&&row['locale']=='es') row['headword']='canto';
    }
    final e=MultilingualEngine.fromCatalog(Catalog.parse(raw),verifiedActivePacks:{'fixture-pack@1.0.0'});
    expect(speechTranscriptSimilarity('canta','canta'),1);
    expect(speechTranscriptSimilarity('canta','cantx'),closeTo(.8,.0001));
    expect(speechTranscriptSimilarity('কা','ক'),0);
    expect(speechTranscriptSimilarity('ÁRBOL','árbol'),1);
    expect(e.gradeSpeech('en-es','bank-finance','cantx'),Outcome.incorrect);
    expect(e.gradeSpeech('en-es','bank-finance','cantaz'),Outcome.correct);
    expect(e.gradeSpeech('en-es','bank-finance','canto'),Outcome.incorrect);
    expect(e.gradeSpeech('en-es','bank-finance','cant'),Outcome.incorrect);
    expect(e.gradeSpeech('en-es','bank-finance','cánta'),Outcome.incorrect);
    expect(e.gradeSpeech('en-es','bank-finance',''),Outcome.ungraded);
    expect(e.grade('en-es','bank-finance','cantx'),Outcome.incorrect);
    expect(e.gradeSpeech('en-bn','bank-finance','ব্যাংক'),Outcome.correct);
    expect(e.gradeSpeech('bn-en','bank-finance','financial bank'),Outcome.correct);
  });

  test('Signed active packs load real catalog and isolate production across three directions', () async {
    sqfliteFfiInit();
    final dir=await Directory.systemTemp.createTemp('phase-d-');
    final database=await V3Database.open(databaseFactoryFfi,'${dir.path}/test.sqlite');
    try {
      final signer=Ed25519();
      final pair=await signer.newKeyPair();
      final key=await pair.extractPublicKey();
      final installer=PackInstaller(database:database,root:Directory('${dir.path}/packs'),trustedKeys:{'test-key':key.bytes},appVersion:'0.1.0');
      Future<PackManifest> signed(String id,String name,List<int> bytes,{List<Json> deps=const []}) async {
        final raw=<String,dynamic>{
          'packId':id,'version':'1.0.0','locale':'en','compatibility':'v3-exchange-1',
          'bytes':bytes.length,'files':[{'path':name,'bytes':bytes.length,'sha256':crypto.sha256.convert(bytes).toString()}],
          'licenseRightsIds':['fixture-rights'],'minimumAppVersion':'0.1.0','dependencies':deps,
        };
        final sig=await signer.sign(utf8.encode(canonicalJson(raw)),keyPair:pair);
        return PackManifest.parse({...raw,'signature':{'algorithm':'Ed25519','keyId':'test-key','value':base64Encode(sig.bytes)}});
      }
      final payload=utf8.encode('test-only content');
      final pack=await signed('fixture-pack','content.json',payload);
      await installer.install(pack,Stream.value(PackEntry('content.json',Stream.value(payload))));
      final raw=approvedDirectFixture();
      raw['packs']=[pack.toJson()];
      final bytes=utf8.encode(jsonEncode(raw));
      final catalog=await signed('catalog','catalog.json',bytes,deps:[{'packId':'fixture-pack','version':'1.0.0'}]);
      final location=Directory('${dir.path}/catalog');
      await location.create();
      await File('${location.path}/catalog.json').writeAsBytes(bytes);
      await File('${location.path}/pack_manifest.json').writeAsString(jsonEncode(catalog.toJson()));
      final engine=await loadMultilingualCatalog(directory:location,installer:installer);
      expect(engine.courses,hasLength(3));
      await database.createProfile('test-local');
      Future<bool> answer(String course,String text)=>engine.recordProduction(database,
        profileId:'test-local',courseId:course,senseId:'bank-finance',
        eventId:'answer-$course',sessionId:'session-$course',answer:text,timestamp:1000,firstAttempt:true);
      expect(await answer('en-bn','ব্যাংক'),isTrue);
      expect(await answer('en-bn','ব্যাংক'),isFalse);
      expect(await database.progress('test-local','bn-en','bank-finance',Skill.production),isNull);
      expect(await database.progress('test-local','en-es','bank-finance',Skill.production),isNull);
      expect(await answer('bn-en','financial bank'),isTrue);
      expect(await answer('en-es','bank'),isTrue);
      expect((await database.progress('test-local','en-es','bank-finance',Skill.production))!['wrong'],1);
      expect((await database.progress('test-local','en-bn','bank-finance',Skill.production))!['correct'],1);
      expect((await database.db.rawQuery('SELECT SUM(earned_xp) AS xp FROM events')).single['xp'],20);
      await File('${installer.root.path}/fixture-pack@1.0.0/content.json').writeAsString('tampered');
      await expectLater(loadMultilingualCatalog(directory:location,installer:installer),throwsA(isA<DataViolation>()));
    } finally {
      await database.close();
      await dir.delete(recursive:true);
    }
  });

  testWidgets('Arabic and Bengali lexeme text retain their own direction in LTR and RTL containers',(t) async {
    Lexeme lex(String locale,String word)=>Lexeme.fromJson({
      'lexemeId':'test-$locale','senseId':'fixture','locale':locale,'headword':word,
      'partOfSpeech':'noun','rightsId':'fixture','reviewStatus':'pending',
      'acceptedVariants':<String>[],'examples':<String>[],
    });
    for(final dir in [TextDirection.ltr,TextDirection.rtl]) {
      await t.pumpWidget(MaterialApp(home:Directionality(textDirection:dir,child:Scaffold(body:Column(children:[
        LexemeText(lex('ar','كتاب')),
        LexemeText(lex('bn','বই')),
      ])))));
      expect(t.widget<Text>(find.text('كتاب')).textDirection,TextDirection.rtl);
      expect(t.widget<Text>(find.text('বই')).textDirection,TextDirection.ltr);
      expect(t.takeException(),isNull);
    }
  });

  test('All pilot translation drafts retain pending status and exact pilot sense IDs',() {
    final candidate=jsonMap(jsonDecode(File('content/v3_pilot/lexeme_review_candidates.json').readAsStringSync()));
    final pilot=jsonMap(jsonDecode(File('content/v3_pilot/candidates.json').readAsStringSync()));
    final ids=records(pilot,'media').where((x)=>x['type']!='scene').map((x)=>x['senseId']).toSet();
    final rows=records(candidate,'records');
    expect(rows,hasLength(100));
    expect(rows.map((r)=>r['senseId']).toSet(),ids);
    for(final row in rows) {
      final lexemes=records(row,'lexemes');
      expect(lexemes.map((x)=>x['locale']).toSet(),{'en','bn','es'});
      expect(lexemes.every((x)=>x['reviewStatus']=='pending'&&x['reviewerId']==null),isTrue);
    }
  });
}

