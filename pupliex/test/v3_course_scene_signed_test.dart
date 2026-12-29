import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/data/packs.dart';
import 'package:pupliex/v3/multilingual/course_startup.dart';
import 'package:pupliex/v3/multilingual/course_progress.dart';

import 'v3_phase_d_test.dart' show approvedFixture;

void main() {
  test('Signed scene requires exact media and an unambiguous approved target language', () async {
    sqfliteFfiInit();
    final dir = await Directory.systemTemp.createTemp('course-scene-fixture-');
    final db = await V3Database.open(
      databaseFactoryFfi,
      '${dir.path}/test.sqlite',
    );
    try {
      final signer = Ed25519(), pair = await signer.newKeyPair();
      final pub = await pair.extractPublicKey();
      final installer = PackInstaller(
        database: db,
        root: Directory('${dir.path}/packs'),
        trustedKeys: {'fixture-key': pub.bytes},
        appVersion: '0.1.0',
      );
      String sha(List<int> bytes) => crypto.sha256.convert(bytes).toString();
      Future<PackManifest> signed(
        String id,
        String name,
        List<int> bytes, {
        List<Json> deps = const [],
      }) async {
        final raw = <String, dynamic>{
          'packId': id,
          'version': '1.0.0',
          'locale': 'en',
          'compatibility': 'v3-exchange-1',
          'bytes': bytes.length,
          'files': [
            {'path': name, 'bytes': bytes.length, 'sha256': sha(bytes)},
          ],
          'licenseRightsIds': ['fixture-rights'],
          'minimumAppVersion': '0.1.0',
          'dependencies': deps,
        };
        final sig = await signer.sign(
          utf8.encode(canonicalJson(raw)),
          keyPair: pair,
        );
        return PackManifest.parse({
          ...raw,
          'signature': {
            'algorithm': 'Ed25519',
            'keyId': 'fixture-key',
            'value': base64Encode(sig.bytes),
          },
        });
      }

      final picture = base64Decode(
        'UklGRhwAAABXRUJQVlA4TA8AAAAvC8ABAAcQ0f/+ByKi/wEA',
      );
      final pack = await signed('fixture-pack', 'scene.webp', picture);
      await installer.install(
        pack,
        Stream.value(PackEntry('scene.webp', Stream.value(picture))),
      );
      final raw = approvedFixture();
      raw['packs'] = [pack.toJson()];
      for (final group in ['courses', 'lessons']) {
        for (final row in records(raw, group)) {
          row['capabilities'] = ['scene'];
        }
      }
      raw['media'] = [
        {
          'assetId': 'fixture-scene',
          'type': 'scene',
          'altTextKey': 'fixture-scene-desc',
          'rightsId': 'fixture-rights',
          'acquired': true,
          'mapped': true,
          'visualReview': 'approved',
          'rightsReview': 'approved',
          'gradedReview': 'approved',
          'gradedCapabilities': ['scene'],
          'reviewerId': 'synthetic-test-only',
          'reviewedAt': 1,
          'revision': 1,
          'variants': [
            {
              'path': 'scene.webp',
              'width': 12,
              'height': 8,
              'sha256': sha(picture),
              'bytes': picture.length,
            },
          ],
        },
      ];
      raw['scenes'] = [
        {
          'sceneId': 'fixture-page',
          'assetId': 'fixture-scene',
          'imageRevision': 1,
          'pageIndex': 1,
          'hotspots': [
            for (final (id, i, x) in [
              ('bank-finance', 0, .1),
              ('bank-river', 1, .5),
            ])
              {
                'senseId': id,
                'order': i,
                'overlapRule': 'reject',
                'accessibleLabelKey': 'fixture-$id',
                'polygon': [
                  [x, .2],
                  [x + .2, .2],
                  [x + .2, .4],
                  [x, .4],
                ],
              },
          ],
        },
      ];
      final location = Directory('${dir.path}/catalog');
      await location.create();
      Future<void> stage(Json data) async {
        final bytes = utf8.encode(jsonEncode(data));
        final manifest = await signed(
          'catalog',
          'catalog.json',
          bytes,
          deps: [
            {'packId': 'fixture-pack', 'version': '1.0.0'},
          ],
        );
        await File('${location.path}/catalog.json').writeAsBytes(bytes);
        await File('${location.path}/pack_manifest.json')
            .writeAsString(jsonEncode(manifest.toJson()));
      }

      await stage(raw);
      final engine = await loadMultilingualCatalog(
        directory: location,
        installer: installer,
      );
      expect(engine.sceneFor('en-bn', 'bank-finance'), isNotNull);
      expect(engine.sceneFor('en-es', 'bank-river'), isNotNull);
      expect(
        engine.sceneFor('bn-en', 'bank-finance'),
        isNull,
        reason: 'English bank homographs share this scene',
      );
      expect(
        engine.sceneFor('en-bn', 'bank-finance')!.asset.path,
        endsWith('fixture-pack@1.0.0/scene.webp'),
      );
      await db.createProfile('fixture-profile');
      expect(
        await engine.recordScene(
          db,
          profileId: 'fixture-profile',
          courseId: 'en-bn',
          senseId: 'bank-finance',
          eventId: 'fixture-attempt',
          sessionId: 'fixture-session',
          point: const Offset(.2, .3),
          timestamp: 1000,
        ),
        isTrue,
      );
      expect(
        (await db.progress(
          'fixture-profile',
          'en-bn',
          'bank-finance',
          Skill.scene,
        ))!['correct'],
        1,
      );
      expect(
        await db.progress(
          'fixture-profile',
          'en-es',
          'bank-finance',
          Skill.scene,
        ),
        isNull,
      );
      expect(
        await db.progress(
          'fixture-profile',
          'bn-en',
          'bank-finance',
          Skill.scene,
        ),
        isNull,
      );
      final summary = CourseProgressSummary.calculate(
        engine,
        'en-bn',
        progress: await db.courseProgress('fixture-profile', 'en-bn'),
        exposures: const {},
        saved: const {},
        now: 1001,
      );
      expect(
        summary.skills.singleWhere((s) => s.skill == Skill.scene).eligible,
        2,
      );
      expect(
        summary.statusFor('bank-finance')[Skill.scene],
        ReviewedSkillStatus.learned,
      );
      final reverse = CourseProgressSummary.calculate(
        engine,
        'bn-en',
        progress: const [],
        exposures: const {},
        saved: const {},
        now: 1001,
      );
      expect(
        reverse.skills.singleWhere((s) => s.skill == Skill.scene).eligible,
        0,
      );
      expect(
        await engine.recordScene(
          db,
          profileId: 'fixture-profile',
          courseId: 'en-bn',
          senseId: 'bank-finance',
          eventId: 'not-yet-due',
          sessionId: 'new-session',
          point: const Offset(.2, .3),
          timestamp: 1001,
        ),
        isFalse,
      );
      final history = await db.courseProgress('fixture-profile', 'en-bn');
      final first = engine.sceneReviewWords(
        'en-bn',
        progress: history,
        now: 1001,
      );
      expect(first.map((w) => w.senseId), ['bank-river', 'bank-finance']);
      expect(
        engine.sceneReviewWords(
          'en-bn',
          progress: history,
          now: 1001,
          dueOnly: true,
        ),
        isEmpty,
      );
      expect(
        engine
            .sceneReviewWords(
              'en-bn',
              progress: history,
              now: 1001 + 86400000,
              dueOnly: true,
            )
            .map((w) => w.senseId),
        ['bank-finance'],
      );
      expect(
        engine
            .sceneReviewWords(
              'en-bn',
              progress: history,
              now: 1001,
              saved: {'bank-finance'},
            )
            .map((w) => w.senseId),
        ['bank-finance'],
      );
      expect(
        engine.sceneReviewWords('bn-en', progress: const [], now: 1001),
        isEmpty,
      );
      expect(
        engine.sceneReviewWords(
          'en-bn',
          progress: history,
          now: 1001,
          lessonId: 'en-bn-lesson',
        ),
        hasLength(2),
      );
      expect(
        () => engine.sceneReviewWords(
          'en-bn',
          progress: history,
          now: 1001,
          lessonId: 'en-es-lesson',
        ),
        throwsA(isA<DataViolation>()),
      );
      final media = records(raw, 'media').single;
      media['gradedReview'] = 'pending';
      media['gradedCapabilities'] = <String>[];
      await stage(raw);
      final pending = await validateMultilingualCatalog(
        directory: location,
        installer: installer,
      );
      expect(pending.engine.sceneFor('en-bn', 'bank-finance'), isNull);
      // Study access needs actual visual and rights approval, not grading
      // approval. Reference-only scenes are discoverable without creating a
      // question or progress.
      expect(pending.engine.studyScenes('en-bn'), hasLength(1));
      final sceneRow = records(raw, 'scenes').single;
      raw['scenes'] = <Json>[
        sceneRow,
        {
          ...sceneRow,
          'sceneId': 'fixture-reference',
          'pageIndex': 0,
          'referenceOnly': true,
          'hotspots': <Json>[],
        },
      ];
      await stage(raw);
      final gallery = await validateMultilingualCatalog(
        directory: location,
        installer: installer,
      );
      expect(
        gallery.engine.studyScenes('en-bn').map((s) => s.scene.pageIndex),
        [1, 0],
      );
      expect(
        gallery.engine.studyScenes('en-bn').last.scene.referenceOnly,
        isTrue,
      );
      expect(gallery.engine.sceneFor('en-bn', 'bank-finance'), isNull);
      media['visualReview'] = 'pending';
      await stage(raw);
      final notReviewed = await validateMultilingualCatalog(
        directory: location,
        installer: installer,
      );
      expect(notReviewed.engine.studyScenes('en-bn'), isEmpty);
      media['visualReview'] = 'approved';
      (raw['scenes'] as List).removeLast();

      media['gradedReview'] = 'approved';
      media['gradedCapabilities'] = ['scene'];
      final variant = records(media, 'variants').single;
      variant['sha256'] = '0' * 64;
      await stage(raw);
      final wrongDigest = await validateMultilingualCatalog(
        directory: location,
        installer: installer,
      );
      expect(wrongDigest.engine.sceneFor('en-bn', 'bank-finance'), isNull);
      variant['sha256'] = sha(picture);
      await stage(raw);
      await File('${installer.root.path}/fixture-pack@1.0.0/scene.webp')
          .writeAsBytes([0]);
      await expectLater(
        loadMultilingualCatalog(directory: location, installer: installer),
        throwsA(isA<DataViolation>()),
      );
    } finally {
      await db.close();
      await dir.delete(recursive: true);
    }
  });
}
