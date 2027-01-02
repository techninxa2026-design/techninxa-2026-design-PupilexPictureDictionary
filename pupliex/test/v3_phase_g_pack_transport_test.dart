import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/data/pack_transport.dart';
import 'package:pupliex/v3/data/packs.dart';
import 'package:pupliex/v3/multilingual/course_import.dart';
import 'package:pupliex/v3/multilingual/course_startup.dart';
import 'v3_phase_d_test.dart' show approvedDirectFixture;

void main() {
  test('chunked signed transport, exact catalog activation and rollback', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('pxpack-test-');
    final db = await V3Database.open(databaseFactoryFfi, '${dir.path}/test.sqlite');
    try {
      final signer = Ed25519();
      final keypair = await signer.newKeyPair();
      final public = await keypair.extractPublicKey();
      final installer = PackInstaller(database: db,
        root: Directory('${dir.path}/packs'),
        trustedKeys: {'test-key': public.bytes}, appVersion: '0.1.0');

      Future<PackManifest> signed(String id, String name, List<int> payload,
          {String version = '1.0.0', List<Json> deps = const []}) async {
        final raw = <String,dynamic>{
          'packId': id, 'version':version, 'locale':'en',
          'compatibility':'v3-exchange-1', 'minimumAppVersion':'0.1.0',
          'bytes':payload.length, 'files':[{'path':name,'bytes':payload.length,
            'sha256':crypto.sha256.convert(payload).toString()}],
          'licenseRightsIds':['fixture-rights'], 'dependencies':deps,
        };
        final sig = await signer.sign(utf8.encode(canonicalJson(raw)),keyPair:keypair);
        return PackManifest.parse({...raw,'signature':{
          'algorithm':'Ed25519','keyId':'test-key','value':base64Encode(sig.bytes)}});
      }
      List<int> bundle(PackManifest m, List<int> bytes) {
        final json = utf8.encode(canonicalJson(m.toJson()));
        final n = ByteData(4)..setUint32(0,json.length);
        return [...packMagic,...n.buffer.asUint8List(),...json,...bytes];
      }
      Stream<List<int>> chunks(List<int> input) async* {
        for (var i=0;i<input.length;i+=17) {
          yield input.sublist(i,(i+17).clamp(0,input.length).toInt());
        }
      }
      final mediaBytes=utf8.encode('synthetic reviewed test-only media');
      final media=await signed('fixture-pack','content.json',mediaBytes);
      final valid=bundle(media,mediaBytes);
      // Refuse corrupt, truncated, trailing and cancelled before activation.
      for (final broken in [
        [...valid,0],
        valid.sublist(0,valid.length-1),
        [...valid.take(valid.length-1),valid.last^1],
        [0,...valid.skip(1)],
      ]) {
        await expectLater(importCoursePack(installer,chunks(broken)),throwsA(isA<DataViolation>()));
        expect(await installer.activeVersion('fixture-pack'),isNull);
      }
      await expectLater(importCoursePack(installer,chunks(valid),cancelled:()=>true),
          throwsA(isA<DataViolation>()));
      expect(await installer.activeVersion('fixture-pack'),isNull);

      final raw=approvedDirectFixture()..['packs']=[media.toJson()];
      final catalogBytes=utf8.encode(jsonEncode(raw));
      final deps=<Json>[{'packId':'fixture-pack','version':'1.0.0'}];
      final cat=await signed(courseCatalogPackId,'catalog.json',catalogBytes,deps:deps);
      // Exact signed catalog cannot activate before its media.
      await expectLater(importCoursePack(installer,chunks(bundle(cat,catalogBytes))),
          throwsA(isA<DataViolation>()));
      expect(await installer.activeVersion(courseCatalogPackId),isNull);
      expect((await db.db.query('courses')).map((r) => r['id']), [V3Database.legacyCourse]);

      await importCoursePack(installer,chunks(valid));
      await importCoursePack(installer,chunks(bundle(cat,catalogBytes)));
      expect(await installer.activeVersion(courseCatalogPackId),'1.0.0');
      final active=await installer.verifyActive(courseCatalogPackId,'1.0.0');
      final engine=await loadMultilingualCatalog(
        directory:Directory('${installer.root.path}/${active.id}@${active.version}'),
        manifest:active,installer:installer);
      expect(engine.courses,hasLength(3));
      await db.createProfile('test-local');
      expect(await engine.recordProduction(db,profileId:'test-local',
        courseId:'en-bn',senseId:'bank-finance',eventId:'one',
        sessionId:'session',answer:'ব্যাংক',timestamp:1000,firstAttempt:true),isTrue);

      // A changed stable lexeme ID must not alter an existing catalog or progress.
      final changed=approvedDirectFixture()..['packs']=[media.toJson()];
      records(changed,'lexemes').first['headword']='changed';
      final otherBytes=utf8.encode(jsonEncode(changed));
      final newCatalog=await signed(courseCatalogPackId,'catalog.json',otherBytes,
        version:'2.0.0',deps:deps);
      await expectLater(importCoursePack(installer,chunks(bundle(newCatalog,otherBytes))),
          throwsA(isA<DataViolation>()));
      expect(await installer.activeVersion(courseCatalogPackId),'1.0.0');
      expect((await db.progress('test-local','en-bn','bank-finance',Skill.production))!['correct'],1);

      final changedMedia=await signed('fixture-pack','content.json',mediaBytes,version:'2.0.0');
      await expectLater(importCoursePack(installer,chunks(bundle(changedMedia,mediaBytes))),
          throwsA(isA<DataViolation>()));
      expect(await installer.activeVersion('fixture-pack'),'1.0.0');

      // Reject an honest signature by a key that is not pinned in this build.
      final noTrust = PackInstaller(database:db,root:installer.root,
        trustedKeys:const {},appVersion:'0.1.0');
      await expectLater(importCoursePack(noTrust,chunks(valid)),throwsA(isA<DataViolation>()));
    } finally {
      await db.close();
      await dir.delete(recursive:true);
    }
  });

  test('header bounds reject before reading payload', () async {
    final oversized=ByteData(4)..setUint32(0,maxPackManifestBytes+1);
    await expectLater(PackTransport.open(Stream.value([
      ...packMagic,...oversized.buffer.asUint8List(),
    ])),throwsA(isA<DataViolation>()));
  });
}

