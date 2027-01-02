import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/data/pack_transport.dart';
import 'package:pupliex/v3/data/packs.dart';
import 'package:pupliex/v3/multilingual/course_startup.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/bundled_course_bootstrap.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;

/// Synthetic signed payloads only. No private dictionary or release key.
class _Assets extends CachingAssetBundle {
  final Map<String, Uint8List> bytes;
  final List<String> reads = [];
  _Assets(this.bytes);
  @override
  Future<ByteData> load(String key) async {
    reads.add(key);
    final data = bytes[key];
    if (data == null) throw StateError('No fixture asset: $key');
    return ByteData.sublistView(data);
  }
}

String _sha(List<int> bytes) => crypto.sha256.convert(bytes).toString();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late Directory dir;
  late V3Database db;
  late PackInstaller installer;
  late _Assets assets;
  late List<Json> descriptors;
  late String pin;

  void setIndex(List<Json> packs) {
    final raw = Uint8List.fromList(
      utf8.encode(
        canonicalJson({'format': 'pupilex-bundled-courses-v1', 'packs': packs}),
      ),
    );
    assets.bytes[bundledCourseIndexAsset] = raw;
    pin = _sha(raw);
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('bundled-course-test-');
    db = await V3Database.open(databaseFactoryFfi, '${dir.path}/test.sqlite');
    final signer = Ed25519(), keypair = await signer.newKeyPair();
    final public = await keypair.extractPublicKey();
    installer = PackInstaller(
      database: db,
      root: Directory('${dir.path}/packs'),
      trustedKeys: {'fixture-key': public.bytes},
      appVersion: '0.1.0',
    );
    Future<PackManifest> sign(
      String id,
      String name,
      List<int> payload, {
      List<Json> deps = const [],
    }) async {
      final raw = <String, dynamic>{
        'packId': id,
        'version': '1.0.0',
        'locale': 'en',
        'compatibility': 'v3-exchange-1',
        'minimumAppVersion': '0.1.0',
        'bytes': payload.length,
        'files': [
          {'path': name, 'bytes': payload.length, 'sha256': _sha(payload)},
        ],
        'licenseRightsIds': ['fixture-rights'],
        'dependencies': deps,
      };
      final signature = await signer.sign(
        utf8.encode(canonicalJson(raw)),
        keyPair: keypair,
      );
      return PackManifest.parse({
        ...raw,
        'signature': {
          'algorithm': 'Ed25519',
          'keyId': 'fixture-key',
          'value': base64Encode(signature.bytes),
        },
      });
    }

    Uint8List transport(PackManifest m, List<int> payload) {
      final json = utf8.encode(canonicalJson(m.toJson()));
      final length = ByteData(4)..setUint32(0, json.length);
      return Uint8List.fromList([
        ...packMagic,
        ...length.buffer.asUint8List(),
        ...json,
        ...payload,
      ]);
    }

    final mediaBytes = utf8.encode('synthetic approved fixture');
    final media = await sign('fixture-pack', 'content.json', mediaBytes);
    final raw = approvedDirectFixture()..['packs'] = [media.toJson()];
    final catalogBytes = utf8.encode(jsonEncode(raw));
    final cat = await sign(
      courseCatalogPackId,
      'catalog.json',
      catalogBytes,
      deps: [
        {'packId': 'fixture-pack', 'version': '1.0.0'},
      ],
    );
    assets = _Assets({});
    descriptors = [];
    for (final (manifest, payload) in [
      (media, mediaBytes),
      (cat, catalogBytes),
    ]) {
      final bytes = transport(manifest, payload);
      final asset =
          'assets/reviewed_courses/${manifest.id}.${manifest.version}.pxpack';
      assets.bytes[asset] = bytes;
      descriptors.add({
        'packId': manifest.id,
        'version': manifest.version,
        'asset': asset,
        'bytes': bytes.length,
        'sha256': _sha(bytes),
        'manifestSha256': _sha(utf8.encode(canonicalJson(manifest.toJson()))),
      });
    }
    setIndex(descriptors);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<PackManifest> install({String? expectedPin, PackInstaller? target}) =>
      installBundledCoursePacks(
        installer: target ?? installer,
        bundle: assets,
        expectedIndexSha256: expectedPin ?? pin,
      );

  Future<MultilingualEngine> engine() async {
    final active = await installer.verifyActive(courseCatalogPackId, '1.0.0');
    return loadMultilingualCatalog(
      directory: Directory(
        '${installer.root.path}/${active.id}@${active.version}',
      ),
      installer: installer,
      manifest: active,
    );
  }

  test('First launch installs synthetic reviewed media and catalog automatically; restart preserves learning', () async {
    final active = await install();
    expect(active.id, courseCatalogPackId);
    expect(await installer.activeVersion('fixture-pack'), '1.0.0');
    expect(await installer.activeVersion(courseCatalogPackId), '1.0.0');
    final e = await engine();
    expect(e.courses, hasLength(3));
    await db.createProfile('test-local');
    expect(
      await e.recordProduction(
        db,
        profileId: 'test-local',
        courseId: 'en-bn',
        senseId: 'bank-finance',
        eventId: 'first',
        sessionId: 'session',
        answer: 'ব্যাংক',
        timestamp: 1000,
        firstAttempt: true,
      ),
      isTrue,
    );
    assets.reads.clear();
    await install();
    expect(
      (await db.progress(
        'test-local',
        'en-bn',
        'bank-finance',
        Skill.production,
      ))!['correct'],
      1,
    );
    expect(
      assets.reads.where((p) => p.endsWith('.pxpack')),
      isEmpty,
      reason: 'already verified exact active packages need not be read from APK again',
    );
  });
  test(
    'Wrong pin and changed bundled transport cannot activate a course',
    () async {
      await expectLater(
        install(expectedPin: '0' * 64),
        throwsA(isA<DataViolation>()),
      );
      expect(await installer.activeVersion('fixture-pack'), isNull);
      final media = descriptors.first['asset'] as String;
      final original = Uint8List.fromList(assets.bytes[media]!);
      assets.bytes[media]![original.length - 1] ^= 1;
      await expectLater(install(), throwsA(isA<DataViolation>()));
      expect(await installer.activeVersion(courseCatalogPackId), isNull);
      assets.bytes[media] = original;
      await install();
      expect(await installer.activeVersion(courseCatalogPackId), '1.0.0');
    },
  );
  test('Untrusted signatures, unsafe asset names and catalog-first order fail closed', () async {
    final noTrust = PackInstaller(
      database: db,
      root: installer.root,
      trustedKeys: const {},
      appVersion: '0.1.0',
    );
    await expectLater(install(target: noTrust), throwsA(isA<DataViolation>()));
    expect(await installer.activeVersion(courseCatalogPackId), isNull);
    setIndex([descriptors.last, descriptors.first]);
    await expectLater(install(), throwsA(isA<DataViolation>()));
    expect(await installer.activeVersion('fixture-pack'), isNull);
    setIndex([
      {
        ...descriptors.first,
        'asset': 'assets/reviewed_courses/../fixture-pack.pxpack',
      },
      descriptors.last,
    ]);
    await expectLater(install(), throwsA(isA<DataViolation>()));
    expect(await installer.activeVersion(courseCatalogPackId), isNull);
  });

  test('Late damaged catalog payload blocks activation even if transport and index hashes match', () async {
    final path = descriptors.last['asset'] as String;
    final original = Uint8List.fromList(assets.bytes[path]!);
    assets.bytes[path]![original.length - 1] ^= 1;
    setIndex([
      descriptors.first,
      {...descriptors.last, 'sha256': _sha(assets.bytes[path]!)},
    ]);
    await expectLater(install(), throwsA(isA<DataViolation>()));
    expect(await installer.activeVersion('fixture-pack'), isNull);
    expect(await installer.activeVersion(courseCatalogPackId), isNull);
    assets.bytes[path] = original;
    setIndex(descriptors);
    await install();
    expect(await installer.activeVersion(courseCatalogPackId), '1.0.0');
  });
  test('Existing media cannot satisfy a missing bundled dependency or wrong manifest hash', () async {
    await install();
    setIndex([descriptors.last]);
    await expectLater(install(), throwsA(isA<DataViolation>()));
    setIndex([
      {...descriptors.first, 'manifestSha256': '0' * 64},
      descriptors.last,
    ]);
    await expectLater(install(), throwsA(isA<DataViolation>()));
    expect(await installer.activeVersion(courseCatalogPackId), '1.0.0');
    expect((await engine()).courses, hasLength(3));
  });
}
