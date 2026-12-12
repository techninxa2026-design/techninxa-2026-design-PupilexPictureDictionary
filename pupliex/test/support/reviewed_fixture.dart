import 'dart:convert';
import 'dart:io';
import 'package:cryptography/cryptography.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/transition/reviewed_bindings.dart';
import '../v3_phase_c_signed_cutover_test.dart' show signFiles;

/// Test-only reviewed fixture using six actual, distinct pilot raster images.
/// Ephemeral signing keys and synthetic approval metadata never enter the app.
class ReviewedFixture {
  final Repository repository;
  final Reviewed2DTransition transition;
  final Directory directory;
  const ReviewedFixture(this.repository, this.transition, this.directory);
  Future<void> dispose() async { await directory.delete(recursive: true); }
}
Future<ReviewedFixture> makeReviewedFixture() async {
  final source = Directory('content/v3_pilot/compiled');
  final raw = jsonMap(jsonDecode(await File('${source.path}/manifest.json').readAsString()));
  final dir = await Directory.systemTemp.createTemp('pupilex-reviewed-fixture-');
  try {
    const names = ['apple','banana','orange','pear','cup','bowl'];
    final repo = Repository.fromJson({
      'units': [{'id':'u','title':'Fixture','emoji':'x','color':'087C9D','topics':['t']}],
      'topics': [{'id':'t','unit':'u','title':'Fixture 2D','emoji':'x',
        'pages': [
          {'image':'p001.webp','w':100,'h':100,'book':1},
          {'image':'p002.webp','w':100,'h':100,'book':2},
        ],
        'words': [
          for(var i=0;i<names.length;i++)
            {'id':'w$i','label':'${i+1}','text':names[i],'kind':'word','page':i<4?0:1},
        ],
      }],
    });
    final assets = {for(final a in records(raw,'media')) a['assetId']:a};
    final scenes = {for(final s in records(raw,'scenes')) s['sceneId']:s};
    final paths = <String>['manifest.json','legacy_bindings.json'];
    final media = <Json>[];
    const rightsId = 'synthetic-test-rights';
    for(final id in [...names.map((n)=>'pilot-$n'),'pilot-market-scene','pilot-kitchen-scene']) {
      final a = jsonMap(jsonDecode(jsonEncode(assets[id])));
      final variants = records(a,'variants');
      for(final v in variants) {
        final path=v['path'] as String;
        final file=File('${dir.path}/$path');
        await file.parent.create(recursive:true);
        await File('${source.path}/$path').copy(file.path);
        paths.add(path);
      }
      media.add({...a,'rightsId':rightsId,'visualReview':'approved','rightsReview':'approved',
        'gradedReview':'approved','gradedCapabilities':[a['type']=='scene'?'scene':'recognition'],
        'reviewerId':'test-only-reviewer','reviewedAt':1,'reviewedMasterSha256':a['masterSha256'],
        'reviewedVariantHashes':variants.map((v)=>v['sha256']).toList()});
    }
    final words = <Json>[];
    for(var i=0;i<names.length;i++) {
      final a=assets['pilot-${names[i]}']!;
      words.add({'wordId':'w$i','senseId':a['senseId'],'assetId':a['assetId'],
        'imageRevision':a['revision'],'masterSha256':a['masterSha256'],'reviewStatus':'approved',
        'reviewerId':'test-only-reviewer','reviewedAt':1});
    }
    final reviewedScenes=<Json>[], pageBindings=<Json>[];
    for(var page=0;page<2;page++) {
      final sceneId=page==0?'market-scene':'kitchen-scene';
      final s=scenes[sceneId]!;
      final bindings=<String,String>{
        for(var i=page==0?0:4;i<(page==0?4:6);i++)
          'w$i':assets['pilot-${names[i]}']!['senseId'] as String,
      };
      reviewedScenes.add({...s,'hotspots':records(s,'hotspots').where((r)=>bindings.values.contains(r['senseId'])).toList()});
      pageBindings.add({'topicId':'t','page':page,'sceneId':sceneId,'imageRevision':s['imageRevision'],
        'wordSenses':bindings,'reviewStatus':'approved','reviewerId':'test-only-reviewer','reviewedAt':1});
    }
    await File('${dir.path}/manifest.json').writeAsString(jsonEncode({
      'schemaVersion':1,'status':'approved',
      'rights':[{'rightsId':rightsId,'creator':'Synthetic test only','sourceUrl':'urn:test:fixture',
        'license':'test only','licenseVersion':'1','attribution':'test only','evidenceRef':'temporary fixture',
        'commercialUse':true,'redistribution':true,'modificationsAllowed':true,
        'modelRelease':'notApplicable','propertyRelease':'notApplicable','reviewStatus':'approved',
        'reviewerId':'test-only-reviewer','reviewedAt':1}],
      'media':media,'scenes':reviewedScenes,
    }));
    await File('${dir.path}/legacy_bindings.json').writeAsString(jsonEncode({
      'schemaVersion':1,'corpusIdentity':corpusIdentity(repo),'words':words,'pages':pageBindings,
    }));
    final key=await Ed25519().newKeyPair();
    final signed=await signFiles(dir,key,paths);
    final public=await key.extractPublicKey();
    final transition=await Reviewed2DTransition.open(repository:repo,directory:dir,signedManifest:signed,
      trustedKeys:{'synthetic-test-key':public.bytes},appVersion:'0.1.0');
    return ReviewedFixture(repo,transition,dir);
  } catch (_) {
    await dir.delete(recursive:true);
    rethrow;
  }
}
