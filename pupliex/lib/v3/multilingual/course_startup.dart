import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../data/packs.dart';
import 'course_engine.dart';

/// Owner-installed signed catalog, separate from the content packs referenced
/// inside it. No embedded trust root, automatic approval or remote fallback.
Future<MultilingualEngine> loadMultilingualCatalog({
  required Directory directory,
  required PackInstaller installer,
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
  final manifest=PackManifest.parse(jsonMap(jsonDecode(utf8.decode(await read('pack_manifest.json',8*1024*1024)))));
  await manifest.verify(installer.trustedKeys,installer.appVersion);
  requireData(manifest.files.length==1&&manifest.files.single.path=='catalog.json','Unexpected catalog manifest layout');
  final spec=manifest.files.single;
  final raw=await read('catalog.json',16*1024*1024);
  requireData(raw.length==spec.bytes&&sha256.convert(raw).toString()==spec.sha256,'Catalog hash mismatch');
  final catalog=Catalog.parse(jsonMap(jsonDecode(utf8.decode(raw))));
  final declared={for(final row in records(catalog.source,'packs')) '${row['packId']}@${row['version']}':row};
  final active=<String>{};
  for(final dep in manifest.dependencies.entries) {
    final actual=await installer.verifyActive(dep.key,dep.value);
    final key='${actual.id}@${actual.version}';
    final expected=declared[key];
    requireData(expected!=null&&canonicalJson(expected)==canonicalJson(actual.toJson()),'Catalog and installed pack differ');
    active.add(key);
  }
  final engine=MultilingualEngine.fromCatalog(catalog,verifiedActivePacks:active);
  // No profile or progress mutation until the signed and reviewed content is valid.
  if(engine.courses.isNotEmpty) await installer.database.importCatalog(catalog);
  return engine;
}
