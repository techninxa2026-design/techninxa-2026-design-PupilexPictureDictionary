import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../data/packs.dart';
import 'course_engine.dart';
import 'course_scene.dart';
import '../pilot/pilot_catalog.dart';

/// Owner-installed signed catalog, separate from the content packs referenced
/// inside it. No embedded trust root, automatic approval or remote fallback.
const courseCatalogPackId = 'pupilex-course-catalog';

Future<MultilingualEngine> loadMultilingualCatalog({
  required Directory directory,
  required PackInstaller installer,
  PackManifest? manifest,
}) async {
  final checked = await validateMultilingualCatalog(
    directory: directory, installer: installer, suppliedManifest: manifest,
  );
  if (checked.engine.courses.isNotEmpty) {
    await installer.database.importCatalog(checked.catalog);
  }
  return checked.engine;
}

/// Read and validate exact signed catalog bytes without mutating local state.
Future<({Catalog catalog, MultilingualEngine engine})> validateMultilingualCatalog({
  required Directory directory,
  required PackInstaller installer,
  PackManifest? suppliedManifest,
}) async {
  requireData(installer.trustedKeys.isNotEmpty, 'No trusted course signing key');
  requireData(await FileSystemEntity.type(directory.path,followLinks:false)
      == FileSystemEntityType.directory,'Course catalog directory unavailable');
  Future<List<int>> read(String name,int max) async {
    final file=File('${directory.path}${Platform.pathSeparator}$name');
    requireData(await FileSystemEntity.type(file.path,followLinks:false)==FileSystemEntityType.file,'Missing course file');
    final size=await file.length();
    requireData(size>0&&size<=max,'Course file size out of bounds');
    final bytes=await file.readAsBytes();
    requireData(bytes.length==size,'Course file changed while reading');
    return bytes;
  }
  final manifest=suppliedManifest ?? PackManifest.parse(jsonMap(jsonDecode(utf8.decode(await read('pack_manifest.json',8*1024*1024)))));
  await manifest.verify(installer.trustedKeys,installer.appVersion);
  requireData(manifest.files.length==1&&manifest.files.single.path=='catalog.json','Unexpected catalog manifest layout');
  final spec=manifest.files.single;
  final raw=await read('catalog.json',16*1024*1024);
  requireData(raw.length==spec.bytes&&sha256.convert(raw).toString()==spec.sha256,'Catalog hash mismatch');
  final catalog=Catalog.parse(jsonMap(jsonDecode(utf8.decode(raw))));
  final declared={for(final row in records(catalog.source,'packs')) '${row['packId']}@${row['version']}':row};
  final active=<String>{};
  final manifests=<String,PackManifest>{};
  for(final dep in manifest.dependencies.entries) {
    final actual=await installer.verifyActive(dep.key,dep.value);
    final key='${actual.id}@${actual.version}';
    final expected=declared[key];
    requireData(expected!=null&&canonicalJson(expected)==canonicalJson(actual.toJson()),'Catalog and installed pack differ');
    active.add(key);
    manifests[key]=actual;
  }
  // Media must come from an exact, verified dependency of this course.
  // Never fall back to the bundled debug generation or an unsigned path.
  final pictures=<String,Map<String,CoursePicture>>{};
  final scenes=<String,List<CourseSceneAsset>>{};
  final studyScenes=<String,List<CourseSceneAsset>>{};
  final approvedRights={for(final r in records(catalog.source,'rights'))
    if(r['reviewStatus']=='approved')r['rightsId']};
  final mediaById={for(final row in records(catalog.source,'media')) row['assetId']:row};
  for(final course in catalog.courses.values) {
    final available=<String,CoursePicture>{};
    final ambiguous=<String>{};
    for(final media in records(catalog.source,'media')) {
      if(!{'photo','illustration','sequence'}.contains(media['type']) ||
          media['gradedReview']!='approved' ||
          !stringList(media['gradedCapabilities'],'media capabilities').contains('recognition')) {
        continue;
      }
      final sense=media['senseId'] as String;
      final variants=records(media,'variants').where((v)=>
        (v['path'] as String).endsWith('.webp') && (v['width'] as int)<=1024 &&
        (v['height'] as int)<=1024).toList()
        ..sort((a,b)=>((b['width'] as int)*(b['height'] as int)).compareTo(
          (a['width'] as int)*(a['height'] as int)));
      for(final variant in variants) {
        final matches=<String>[];
        for(final ref in course.packVersions) {
          final key="${ref['packId']}@${ref['version']}";
          final signed=manifests[key];
          if(signed==null || !signed.rightsIds.contains(media['rightsId'])) continue;
          if(signed.files.any((f)=>f.path==variant['path'] &&
            f.sha256==variant['sha256'] && f.bytes==variant['bytes'])) {
            matches.add(key);
          }
        }
        if(matches.length!=1) continue;
        final path='${installer.root.path}${Platform.pathSeparator}${matches.single}${Platform.pathSeparator}${variant['path']}';
        if(available.containsKey(sense)) ambiguous.add(sense);
        available[sense]=CoursePicture(path,variant['sha256'] as String,variant['bytes'] as int);
        break;
      }
    }
    for(final sense in ambiguous) {available.remove(sense);}
    pictures[course.id]=available;
    final sceneAssets=<CourseSceneAsset>[],studyAssets=<CourseSceneAsset>[];
    for(final row in records(catalog.source,'scenes')) {
      final media=mediaById[row['assetId']];
      if(media==null||media['type']!='scene'||media['visualReview']!='approved'||
          media['rightsReview']!='approved'||media['acquired']!=true||media['mapped']!=true||
          !approvedRights.contains(media['rightsId'])||row['imageRevision']!=media['revision']||
          (media['locale']!=null&&media['locale']!=course.targetLocale)) { continue; }
      final graded=media['gradedReview']=='approved'&&
          stringList(media['gradedCapabilities'],'media capabilities').contains('scene')&&
          row['referenceOnly']!=true;
      // Validate stricter geometry, including duplicates, intersecting edges
      // and overlaps. The signed catalog remains usable for text study if a
      // scene cannot meet the graded interaction rules.
      final PilotScene scene;
      try {
        scene=PilotScene.fromJson({...row,'hotspots':[
          for(final hotspot in records(row,'hotspots'))
            {...hotspot,'label':hotspot['senseId']}
        ]});
      } on DataViolation {
        continue;
      }
      final variants=records(media,'variants').where((v)=>
        (v['path'] as String).endsWith('.webp')&&(v['width'] as int)<=1600&&
        (v['height'] as int)<=1600&&(v['bytes'] as int)<=4*1024*1024).toList()
        ..sort((a,b)=>((b['width'] as int)*(b['height'] as int)).compareTo(
          (a['width'] as int)*(a['height'] as int)));
      for(final variant in variants) {
        final matches=<String>[];
        for(final ref in course.packVersions) {
          final key="${ref['packId']}@${ref['version']}";
          final signed=manifests[key];
          if(signed==null||!signed.rightsIds.contains(media['rightsId'])) continue;
          if(signed.files.any((f)=>f.path==variant['path']&&
              f.sha256==variant['sha256']&&f.bytes==variant['bytes'])) { matches.add(key); }
        }
        if(matches.length!=1) continue;
        final path='${installer.root.path}${Platform.pathSeparator}${matches.single}${Platform.pathSeparator}${variant['path']}';
        final asset=CourseSceneAsset(scene,path,variant['sha256'] as String,
          variant['bytes'] as int,variant['width'] as int,variant['height'] as int);
        studyAssets.add(asset);
        if(graded) sceneAssets.add(asset);
        break;
      }
    }
    scenes[course.id]=sceneAssets;
    studyScenes[course.id]=studyAssets;
  }
  final engine=MultilingualEngine.fromCatalog(catalog,verifiedActivePacks:active,verifiedPictures:pictures,verifiedScenes:scenes,verifiedStudyScenes:studyScenes);
  return (catalog: catalog, engine: engine);
}

