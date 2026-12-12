import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/data/pack_manifest.dart';
import 'package:pupliex/v3/transition/reviewed_bindings.dart';
import 'package:pupliex/v3/transition/reviewed_startup.dart';

// Only this test creates ephemeral test approvals and a signing key. Neither
// the generated manifest nor the test signing key enters the content bundle.
Repository repositoryFixture({String cupText = 'cup'}) => Repository.fromJson({
  'units': [
    {'id':'u','title':'Fixture','emoji':'x','color':'087C9D','topics':['t','gallery']},
  ],
  'topics': [
    {'id':'t','unit':'u','title':'Fixture','emoji':'x',
     'pages':[{'image':'p1.webp','w':100,'h':100,'book':1},{'image':'p2.webp','w':100,'h':100,'book':2}],
     'words':[
       {'id':'old-cup','label':'1','text':cupText,'kind':'word','page':0,'hx':.8,'hy':.8},
       {'id':'old-apple','label':'2','text':'apple','kind':'word','page':1,'hx':.8,'hy':.8},
       // Three text aliases deliberately share the cup sense but no page hotspot.
       for(final i in [1,2,3]) {'id':'alias-$i','label':'alias-$i','text':'cup alias $i','kind':'word','page':0},
     ]},
    {'id':'gallery','unit':'u','title':'Reference','emoji':'x',
     'pages':[{'image':'p3.webp','w':100,'h':100,'book':3}],'words':<Json>[]},
  ],
});

Future<PackManifest> signFiles(Directory directory, KeyPair key, List<String> paths) async {
  final files=<Json>[];
  for(final path in paths) {
    final bytes=await File('${directory.path}/$path').readAsBytes();
    files.add({'path':path,'bytes':bytes.length,'sha256':crypto.sha256.convert(bytes).toString()});
  }
  final raw=<String,dynamic>{
    'packId':'fixture-c','version':'1.0.0','locale':'en','compatibility':'v3-exchange-1',
    'minimumAppVersion':'0.1.0','bytes':files.fold<int>(0,(a,f)=>a+(f['bytes'] as int)),
    'files':files,'licenseRightsIds':['synthetic-test-rights'],'dependencies':<Json>[],
  };
  final sig=await Ed25519().sign(utf8.encode(canonicalJson(raw)),keyPair:key);
  return PackManifest.parse({...raw,'signature':{'algorithm':'Ed25519','keyId':'synthetic-test-key','value':base64Encode(sig.bytes)}});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('real local WebP fixture, signed mapping, distinct scene grading and reference gallery; reject corrupt and incomplete packs',() async {
    final source=Directory('content/v3_pilot/compiled');
    final input=jsonMap(jsonDecode(await File('${source.path}/manifest.json').readAsString()));
    final temp=await Directory.systemTemp.createTemp('v3-c-signed-fixture-');
    addTearDown(()=>temp.delete(recursive:true));
    final paths=<String>['manifest.json','legacy_bindings.json'];
    final picked=<Json>[];
    final sourceAssets={for(final m in records(input,'media')) m['assetId']:m};
    final chosen=['pilot-cup','pilot-apple','pilot-kitchen-scene','pilot-market-scene','pilot-home-scene'];
    for(final id in chosen) {
      final a=jsonMap(jsonDecode(jsonEncode(sourceAssets[id])));
      final variants=records(a,'variants');
      for(final v in variants) {
        final path=v['path'] as String;
        final dest=File('${temp.path}/$path');
        await dest.parent.create(recursive:true);
        await File('${source.path}/$path').copy(dest.path);
        paths.add(path);
      }
      // Test-only permissions; production candidate registry is untouched.
      picked.add({...a,'rightsId':'synthetic-test-rights','visualReview':'approved',
        'rightsReview':'approved','gradedReview':'approved',
        'gradedCapabilities':[a['type']=='scene'?'scene':'recognition'],
        'reviewerId':'synthetic-test-reviewer','reviewedAt':1,
        'reviewedMasterSha256':a['masterSha256'],
        'reviewedVariantHashes':variants.map((v)=>v['sha256']).toList(),
      });
    }
    final scenes=<Json>[];
    final sourceScenes={for(final s in records(input,'scenes')) s['sceneId']:s};
    for(final entry in {'kitchen-scene':'v3-cup','market-scene':'v3-apple'}.entries) {
      final s=sourceScenes[entry.key]!;
      scenes.add({...s,'hotspots':records(s,'hotspots').where((r)=>r['senseId']==entry.value).toList()});
    }
    scenes.add({...sourceScenes['home-scene']!,'referenceOnly':true,'hotspots':<Json>[]});
    final manifest=<String,dynamic>{
      'schemaVersion':1,'status':'approved',
      'rights':[{'rightsId':'synthetic-test-rights','creator':'Synthetic test fixture','sourceUrl':'urn:test:fixture',
        'license':'test only','licenseVersion':'1','attribution':'test only','evidenceRef':'temporary fixture only',
        'commercialUse':true,'redistribution':true,'modificationsAllowed':true,
        'modelRelease':'notApplicable','propertyRelease':'notApplicable','reviewStatus':'approved',
        'reviewerId':'synthetic-test-reviewer','reviewedAt':1}],
      'media':picked,'scenes':scenes,
    };
    final words=<Json>[
      for(final a in picked.where((a)=>a['senseId']!=null))
        {'wordId':a['senseId']=='v3-cup'?'old-cup':'old-apple','senseId':a['senseId'],
         'assetId':a['assetId'],'masterSha256':a['masterSha256'],'imageRevision':a['revision'],
         'reviewStatus':'approved','reviewerId':'synthetic-test-reviewer','reviewedAt':1},
    ];
    final cupBinding=words.firstWhere((w)=>w['wordId']=='old-cup');
    for(final i in [1,2,3]) {
      words.add({...cupBinding,'wordId':'alias-$i'});
    }
    final pages=<Json>[
      for(final p in [
        ('t',0,'kitchen-scene',<String,String>{'old-cup':'v3-cup'}),
        ('t',1,'market-scene',<String,String>{'old-apple':'v3-apple'}),
        ('gallery',0,'home-scene',<String,String>{}),
      ]) {'topicId':p.$1,'page':p.$2,'sceneId':p.$3,'imageRevision':sourceScenes[p.$3]!['imageRevision'],'wordSenses':p.$4,
          'reviewStatus':'approved','reviewerId':'synthetic-test-reviewer','reviewedAt':1},
    ];
    final bindings=<String,dynamic>{'schemaVersion':1,'corpusIdentity':corpusIdentity(repositoryFixture()),'words':words,'pages':pages};
    final manifestFile=File('${temp.path}/manifest.json');
    final bindingsFile=File('${temp.path}/legacy_bindings.json');
    await manifestFile.writeAsString(jsonEncode(manifest));
    await bindingsFile.writeAsString(jsonEncode(bindings));
    final pair=await Ed25519().newKeyPair(),publicKey=await pair.extractPublicKey();
    final keys={'synthetic-test-key':publicKey.bytes};
    final signed=await signFiles(temp,pair,paths);
    Future<Reviewed2DTransition> open(PackManifest m,{Map<String,List<int>>? trust, Repository? repository}) =>
      Reviewed2DTransition.open(repository:repository??repositoryFixture(),directory:temp,signedManifest:m,
        trustedKeys:trust??keys,appVersion:'0.1.0');
    final transition=await open(signed);
    final startupManifest=File('${temp.path}/pack_manifest.json');
    final trust=reviewedBuildTrust('synthetic-test-key',base64Encode(publicKey.bytes));
    expect(()=>reviewedBuildTrust('',base64Encode(publicKey.bytes)),throwsA(isA<DataViolation>()));
    expect(()=>reviewedBuildTrust('synthetic-test-key',base64Encode([1,2,3])),throwsA(isA<DataViolation>()));
    Future<Reviewed2DTransition> startup({Map<String,List<int>>? keyOverride}) =>
      loadReviewed2D(repository:repositoryFixture(),directory:temp,
        trustedKeys:keyOverride??trust,appVersion:'0.1.0');
    await expectLater(startup(),throwsA(isA<DataViolation>()));
    await startupManifest.writeAsString(jsonEncode(signed.toJson()));
    final started=await startup();
    expect(started.sourceIdentity,transition.sourceIdentity);
    expect(started.wordImage('old-cup')?.id,'pilot-cup');
    await expectLater(startup(keyOverride:{}),throwsA(isA<DataViolation>()));
    await startupManifest.writeAsString(jsonEncode({...signed.toJson(),'locale':'es'}));
    await expectLater(startup(),throwsA(isA<DataViolation>()));
    final corrected=repositoryFixture(cupText:'corrected cup');
    expect(corpusIdentity(corrected),isNot(corpusIdentity(repositoryFixture())));
    await expectLater(open(signed,repository:corrected),throwsA(isA<DataViolation>()));
    expect(transition.wordImage('old-cup',gradedCapability:'recognition')?.id,'pilot-cup');
    expect(transition.wordImage('old-cup',gradedCapability:'speech'),isNull);
    expect(transition.wordImage('cup'),isNull);
    expect(transition.pageScene('gallery',0)?.referenceOnly,isTrue);
    expect(transition.pageScene('gallery',0)?.regions,isEmpty);
    final center=transition.pageScene('t',0)!.regions.single.bounds.center;
    expect(transition.sceneEligible('old-cup','t',0),isTrue);
    expect(transition.sceneHit('old-cup','t',0,center),isTrue);
    expect(transition.sceneHit('old-apple','t',0,center),isFalse);
    expect(transition.sceneHit('old-cup','t',0,const Offset(.8,.8)),isFalse);
    expect(transition.sceneHit('old-cup','t',0,const Offset(double.nan,0)),isFalse);
    expect(transition.sceneEligible('old-cup','gallery',0),isFalse);
    SharedPreferences.setMockInitialValues({});
    final repo=repositoryFixture();
    final store=await ProgressStore.load();
    final builder=SessionBuilder(repo,store,reviewed2D:transition);
    final cup=repo.word('old-cup')!;
    expect(builder.visual(cup),isTrue);
    expect(builder.make(QType.sceneHunt,cup),isNotNull);
    expect(builder.sceneHit(cup,center.dx,center.dy),isTrue);
    expect(builder.sceneHit(cup,.8,.8),isFalse);
    expect(builder.make(QType.pictureQuiz,cup),isNull); // Text aliases are the same reviewed sense.
    expect(builder.make(QType.wordToPicture,cup),isNull); // Not enough distinct approved distractors.
    expect(store.progressOf(cup.id),isNull); // Building and inspecting questions never awards progress.
    store.dispose();
    await expectLater(open(signed,trust:{}),throwsA(isA<DataViolation>()));
    await bindingsFile.writeAsString(jsonEncode({...bindings,'words':[words.first]}));
    await expectLater(open(signed),throwsA(isA<DataViolation>()));
    final partial=await signFiles(temp,pair,paths);
    await expectLater(open(partial),throwsA(isA<DataViolation>()));
    await bindingsFile.writeAsString(jsonEncode(bindings));
    final restored=await signFiles(temp,pair,paths);
    final file=File('${temp.path}/${paths.last}');
    final bytes=await file.readAsBytes();
    bytes[bytes.length~/2]^=1;
    await file.writeAsBytes(bytes);
    await expectLater(open(restored),throwsA(isA<DataViolation>()));
  },timeout:const Timeout(Duration(minutes:2)));
}
