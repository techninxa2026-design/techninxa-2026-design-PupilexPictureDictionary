import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/data/packs.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Json fixtureCatalog() {
  Json concept(String id, List<String> legacy) => {
    'conceptId': id,
    'categoryId': 'test',
    'semanticType': 'noun',
    'difficulty': 1,
    'rightsId': 'fixture-rights',
    'legacyWordIds': legacy,
  };
  Json sense(String id, String concept, List<String> legacy) => {
    'senseId': id,
    'conceptId': concept,
    'meaning': 'Synthetic fixture $id',
    'rightsId': 'fixture-rights',
    'reviewStatus': 'pending',
    'legacyWordIds': legacy,
  };
  Json lexeme(String sense, String locale, String word) => {
    'lexemeId': '$sense-$locale',
    'senseId': sense,
    'locale': locale,
    'headword': word,
    'acceptedVariants': <String>[],
    'examples': <String>[],
    'partOfSpeech': 'noun',
    'rightsId': 'fixture-rights',
    'reviewStatus': 'pending',
  };
  Json course(String id, String source, String target) => {
    'courseId': id,
    'sourceLocale': source,
    'targetLocale': target,
    'reviewStatus': 'pending',
    'lessonIds': ['$id-lesson'],
    'capabilities': ['recognition'],
    'packVersions': [
      {'packId': 'fixture-pack', 'version': '1.0.0'},
    ],
  };
  return {
    'schemaVersion': 1,
    'rights': [
      {
        'rightsId': 'fixture-rights',
        'creator': 'Synthetic test author',
        'sourceUrl': 'urn:test:fixture',
        'license': 'test only',
        'licenseVersion': '1',
        'attribution': 'fixture only',
        'modificationsAllowed': false,
        'commercialUse': false,
        'redistribution': false,
        'modelRelease': 'notApplicable',
        'propertyRelease': 'notApplicable',
        'evidenceRef': 'test fixture only',
        'reviewStatus': 'pending',
        'reviewerId': null,
        'reviewedAt': null,
      },
    ],
    'categories': [
      {
        'categoryId': 'test',
        'parentId': null,
        'rightsId': 'fixture-rights',
        'titleKey': 'fixture',
        'order': 0,
      },
    ],
    'concepts': [
      concept('finance', ['fixture-known']),
      concept('river', []),
    ],
    'senses': [
      sense('bank-finance', 'finance', ['fixture-known']),
      sense('bank-river', 'river', []),
    ],
    'lexemes': [
      for (final s in ['bank-finance', 'bank-river']) ...[
        lexeme(s, 'en', 'bank'),
        lexeme(s, 'bn', 'fixture-$s-bn'),
        lexeme(s, 'es', 'fixture-$s-es'),
      ],
    ],
    'courses': [
      course('en-bn', 'en', 'bn'),
      course('en-es', 'en', 'es'),
      course('bn-en', 'bn', 'en'),
    ],
    'lessons': [
      for (final id in ['en-bn', 'en-es', 'bn-en'])
        {
          'lessonId': '$id-lesson',
          'courseId': id,
          'orderedSenseIds': ['bank-finance', 'bank-river'],
          'objectives': ['fixture only'],
          'prerequisites': <String>[],
          'capabilities': ['recognition'],
        },
    ],
    'packs': [
      {
        'packId': 'fixture-pack',
        'version': '1.0.0',
        'locale': 'en',
        'compatibility': 'v3-exchange-1',
        'bytes': 1,
        'files': [
          {
            'path': 'content.json',
            'bytes': 1,
            'sha256': crypto.sha256.convert([0]).toString(),
          },
        ],
        'licenseRightsIds': ['fixture-rights'],
        'minimumAppVersion': '0.1.0',
        'dependencies': <Json>[],
        'signature': {
          'algorithm': 'Ed25519',
          'keyId': 'fixture-not-trusted',
          'value': base64Encode(List.filled(64, 0)),
        },
      },
    ],
    'media': <Json>[],
    'scenes': <Json>[],
  };
}

void main() {
  sqfliteFfiInit();
  late Directory tmp;
  late V3Database data;
  Future<V3Database> reopen() =>
      V3Database.open(databaseFactoryFfi, '${tmp.path}/learning.sqlite');
  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('pupilex-v3-test-');
    data = await reopen();
  });
  tearDown(() async {
    await data.close();
    await tmp.delete(recursive: true);
  });

  test(
    'same headword represents two senses; locale and course query indexed',
    () async {
      final c = Catalog.parse(fixtureCatalog());
      expect(c.senses.keys, containsAll(['bank-finance', 'bank-river']));
      await data.importCatalog(c);
      await data.importCatalog(c);
      final page = await data.lexemesFor('en-bn', 'en', limit: 1);
      final next = await data.lexemesFor('en-bn', 'en', limit: 1, offset: 1);
      expect(page.single['headword'], 'bank');
      expect(next.single['headword'], 'bank');
      expect(page.single['senseId'], isNot(next.single['senseId']));
      expect(await data.lexemesFor('en-bn', 'bn'), hasLength(2));
      await expectLater(
        data.lexemesFor('en-bn', 'es'),
        throwsA(isA<DataViolation>()),
      );
      await expectLater(
        data.lexemesFor('en-bn', 'en', limit: 201),
        throwsA(isA<DataViolation>()),
      );
    },
  );

  test('duplicate IDs, dangling relations, conflicting legacy mappings and cycles rejected', () {
    Json root = fixtureCatalog();
    (root['lexemes'] as List).add((root['lexemes'] as List).first);
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
    root = fixtureCatalog();
    (root['senses'] as List).first['conceptId'] = 'missing';
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
    root = fixtureCatalog();
    (root['concepts'] as List).last['legacyWordIds'] = ['fixture-known'];
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
    root = fixtureCatalog();
    (root['categories'] as List).first['parentId'] = 'test';
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
    root = fixtureCatalog();
    (root['lessons'] as List).first['prerequisites'] = ['en-bn-lesson'];
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
    root = fixtureCatalog();
    (root['lexemes'] as List).removeWhere((x) => x['locale'] == 'bn');
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
  });

  test('catalog rejects missing rights, unsafe paths, missing dependencies and private data', () {
    Json root = fixtureCatalog();
    (root['rights'] as List).first['reviewStatus'] = 'approved';
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
    root = fixtureCatalog();
    (root['packs'] as List).first['files'][0]['path'] = '../bad';
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
    root = fixtureCatalog();
    (root['packs'] as List).first['dependencies'] = [
      {'packId': 'missing', 'version': '1.0.0'},
    ];
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
    root = fixtureCatalog();
    root['profiles'] = [
      {'profileId': 'private'},
    ];
    expect(() => Catalog.parse(root), throwsA(isA<DataViolation>()));
  });

  test(
    'database rejects a changed stable identity and rolls back partial catalog',
    () async {
      await data.importCatalog(Catalog.parse(fixtureCatalog()));
      final root = fixtureCatalog();
      (root['senses'] as List).first['meaning'] = 'changed';
      await expectLater(
        data.importCatalog(Catalog.parse(root)),
        throwsA(isA<DataViolation>()),
      );
      expect((await data.db.query('senses')).length, 2);
      await expectLater(
        data.db.insert('lexemes', {
          'id': 'bad',
          'sense_id': 'missing',
          'locale': 'en',
          'headword': 'x',
          'rights_id': 'fixture-rights',
          'payload': '{}',
        }),
        throwsA(isA<DatabaseException>()),
      );
    },
  );

  test('legacy migration rolls back before commit, preserves exact bytes and unmapped progress on retry/reopen', () async {
    await data.importCatalog(Catalog.parse(fixtureCatalog()));
    final raw = File('test/fixtures/v3/legacy_progress_v1.json')
        .readAsStringSync();
    final source = jsonMap(jsonDecode(raw));
    final recovery = '{"untouched":"old recovery"}';
    await expectLater(
      data.migrateLegacy(
        profileId: 'p',
        raw: raw,
        recovery: recovery,
        importedAt: 1,
        beforeCommit: () async {
          throw StateError('simulated interruption');
        },
      ),
      throwsStateError,
    );
    expect(await data.legacyBackup('p'), isNull);
    expect(await data.db.query('profiles'), isEmpty);
    expect(await data.db.query('legacy_words'), isEmpty);
    await data.close();
    data = await reopen();
    expect(
      await data.migrateLegacy(
        profileId: 'p',
        raw: raw,
        recovery: recovery,
        importedAt: 2,
      ),
      isTrue,
    );
    expect(
      await data.migrateLegacy(
        profileId: 'p',
        raw: raw,
        recovery: recovery,
        importedAt: 3,
      ),
      isFalse,
    );
    final backup = (await data.legacyBackup('p'))!;
    expect(backup['raw'], raw);
    expect(backup['recovery'], recovery);
    expect(
      backup['sha256'],
      crypto.sha256.convert(utf8.encode(raw)).toString(),
    );
    final profile = (await data.db.query('profiles')).single;
    expect(jsonDecode(profile['settings'] as String), source['profile']);
    expect(jsonDecode(profile['legacy_rewards'] as String), source['stats']);
    final p = (await data.progress(
      'p',
      'legacy-en',
      'bank-finance',
      Skill.legacyComposite,
    ))!;
    expect(p['box'], 4);
    expect(p['seen'], 8);
    expect(p['correct'], 6);
    expect(p['wrong'], 1);
    expect(p['due_at'], source['words']['fixture-known']['d']);
    expect(await data.savedSenses('p', 'legacy-en'), ['bank-finance']);
    expect(
      (await data.unmappedLegacy('p')).map((r) => r['word_id']),
      containsAll(['fixture-unmapped', 'fixture-weak']),
    );
    expect(
      jsonDecode(
        (await data.unmappedLegacy(
              'p',
            )).firstWhere((r) => r['word_id'] == 'fixture-unmapped')['payload']
            as String,
      ),
      source['words']['fixture-unmapped'],
    );
    for (final course in ['en-bn', 'en-es', 'bn-en']) {
      expect(
        await data.progress('p', course, 'bank-finance', Skill.recognition),
        isNull,
      );
      expect(await data.savedSenses('p', course), isEmpty);
    }
    await expectLater(
      data.migrateLegacy(profileId: 'p', raw: '$raw ', importedAt: 4),
      throwsA(isA<DataViolation>()),
    );
    await data.close();
    data = await reopen();
    expect((await data.legacyBackup('p'))!['raw'], raw);
    expect(
      await data.db.query('activity'),
      isEmpty,
    ); // no invented historical activity
  });

  test('invalid legacy schema and ambiguous many-to-one mapping never erase legacy words', () async {
    final root = fixtureCatalog();
    (root['concepts'] as List).first['legacyWordIds'] = [
      'fixture-known',
      'fixture-weak',
    ];
    (root['senses'] as List).first['legacyWordIds'] = [
      'fixture-known',
      'fixture-weak',
    ];
    await data.importCatalog(Catalog.parse(root));
    await expectLater(
      data.migrateLegacy(
        profileId: 'p',
        raw: '{"schemaVersion":999}',
        importedAt: 1,
      ),
      throwsA(isA<DataViolation>()),
    );
    expect(await data.db.query('profiles'), isEmpty);
    final raw = File('test/fixtures/v3/legacy_progress_v1.json')
        .readAsStringSync();
    await data.migrateLegacy(profileId: 'p', raw: raw, importedAt: 2);
    expect(await data.unmappedLegacy('p'), hasLength(3));
    expect(
      await data.progress(
        'p',
        'legacy-en',
        'bank-finance',
        Skill.legacyComposite,
      ),
      isNull,
    );
    expect((await data.legacyBackup('p'))!['raw'], raw);
  });

  test('Pending courses cannot record new mastered or rewarded events', () async {
    await data.importCatalog(Catalog.parse(fixtureCatalog()));
    await data.createProfile('p');
    final event=LearningEvent(id:'unapproved',profileId:'p',courseId:'en-bn',
      senseId:'bank-finance',sessionId:'s',skill:Skill.recognition,
      outcome:Outcome.correct,firstAttempt:true,timestamp:1000,earnedXp:10);
    await expectLater(data.recordEvent(event),throwsA(isA<DataViolation>()));
    expect(await data.db.query('events'),isEmpty);
    expect(await data.db.query('progress'),isEmpty);
    expect(await data.db.query('activity'),isEmpty);
  });

  test('events deduplicate and isolate course, profile and skill; retry cannot raise mastery or XP', () async {
    final fixture = fixtureCatalog();
    for (final group in ['rights','senses','lexemes','courses']) {
      for (final row in records(fixture,group)) {
        row['reviewStatus']='approved';
        if (group=='rights') {
          row['reviewerId']='synthetic-qa';
          row['reviewedAt']=1;
          row['commercialUse']=true;
          row['redistribution']=true;
        }
      }
    }
    for (final group in ['courses','lessons']) {
      for (final row in records(fixture,group)) {
        row['capabilities']=['recognition','listening'];
      }
    }
    await data.importCatalog(Catalog.parse(fixture));
    await data.createProfile('p', uiLocale: 'en');
    await data.createProfile('q', uiLocale: 'bn');
    LearningEvent e(
      String id, {
      String course = 'en-bn',
      String profile = 'p',
      Skill skill = Skill.recognition,
      String session = 's',
      bool first = true,
      Outcome outcome = Outcome.correct,
      int xp = 10,
      int time = 1000,
    }) => LearningEvent(
      id: id,
      profileId: profile,
      courseId: course,
      senseId: 'bank-finance',
      sessionId: session,
      skill: skill,
      outcome: outcome,
      firstAttempt: first,
      timestamp: time,
      earnedXp: xp,
    );
    await expectLater(data.recordEvent(e('unsupported',skill:Skill.production)),
      throwsA(isA<DataViolation>()));
    expect(await data.progress('p','en-bn','bank-finance',Skill.production),isNull);
    expect(await data.recordEvent(e('one')), isTrue);
    expect(await data.recordEvent(e('one')), isFalse);
    await expectLater(
      data.recordEvent(e('one', xp: 20)),
      throwsA(isA<DataViolation>()),
    );
    await expectLater(
      data.recordEvent(e('another-first')),
      throwsA(isA<DataViolation>()),
    );
    expect(
      await data.recordEvent(e('retry', first: false, xp: 0, time: 2000)),
      isTrue,
    );
    final p = (await data.progress(
      'p',
      'en-bn',
      'bank-finance',
      Skill.recognition,
    ))!;
    expect(p['correct'], 1);
    expect(p['box'], 1);
    expect(p['due_at'], 86401000);
    expect(
      await data.progress('p', 'en-es', 'bank-finance', Skill.recognition),
      isNull,
    );
    expect(
      await data.progress('p', 'en-bn', 'bank-finance', Skill.listening),
      isNull,
    );
    expect(
      await data.progress('q', 'en-bn', 'bank-finance', Skill.recognition),
      isNull,
    );
    expect(
      await data.recordEvent(
        e('listen', skill: Skill.listening, outcome: Outcome.ungraded, xp: 0),
      ),
      isTrue,
    );
    expect(
      (await data.progress(
        'p',
        'en-bn',
        'bank-finance',
        Skill.listening,
      ))!['box'],
      0,
    );
    expect(
      await data.recordEvent(
        e('spanish', course: 'en-es', outcome: Outcome.incorrect, xp: 0),
      ),
      isTrue,
    );
    expect(
      (await data.progress(
        'p',
        'en-es',
        'bank-finance',
        Skill.recognition,
      ))!['due_at'],
      601000,
    );
    await data.saveSense('p', 'en-bn', 'bank-finance', true, timestamp: 1);
    expect(await data.savedSenses('p', 'en-es'), isEmpty);
    await data.close();
    data = await reopen();
    expect(await data.recordEvent(e('one')), isFalse);
    expect(await data.savedSenses('p', 'en-bn'), ['bank-finance']);
    expect(
      (await data.db.rawQuery('SELECT SUM(earned_xp) AS xp FROM events'))
          .single['xp'],
      10,
    );
    expect(await data.db.query('activity'), hasLength(1));
  });

  test('signed pack verifies exact bytes, rejects unsafe entries and preserves active version on interruption', () async {
    final signer = Ed25519(), pair = await signer.newKeyPair();
    final key = await pair.extractPublicKey();
    final payload = utf8.encode('synthetic fixture bytes');
    Future<PackManifest> signed(
      String version, {
      String path = 'content/data.json',
      Map<String, dynamic>? changes,
    }) async {
      final raw = <String, dynamic>{
        'packId': 'fixture-pack',
        'version': version,
        'compatibility': 'v3-exchange-1',
        'locale': 'en',
        'bytes': payload.length,
        'files': [
          {
            'path': path,
            'bytes': payload.length,
            'sha256': crypto.sha256.convert(payload).toString(),
          },
        ],
        'licenseRightsIds': ['fixture-only'],
        'minimumAppVersion': '0.1.0',
        'dependencies': <Json>[],
        ...?changes,
      };
      final signature = await signer.sign(
        utf8.encode(canonicalJson(raw)),
        keyPair: pair,
      );
      return PackManifest.parse({
        ...raw,
        'signature': {
          'algorithm': 'Ed25519',
          'keyId': 'test-key',
          'value': base64Encode(signature.bytes),
        },
      });
    }

    final installer = PackInstaller(
      database: data,
      root: Directory('${tmp.path}/packs'),
      trustedKeys: {'test-key': key.bytes},
      appVersion: '0.1.0',
    );
    Stream<PackEntry> entries({
      List<int>? bytes,
      String path = 'content/data.json',
      bool regular = true,
    }) => Stream.value(
      PackEntry(path, Stream.value(bytes ?? payload), isRegularFile: regular),
    );
    final v1 = await signed('1.0.0');
    await installer.install(v1, entries());
    expect(await installer.activeVersion('fixture-pack'), '1.0.0');
    final v2 = await signed('2.0.0');
    await expectLater(
      installer.install(v2, entries(bytes: List.filled(payload.length, 0))),
      throwsA(isA<DataViolation>()),
    );
    await expectLater(
      installer.install(v2, entries(regular: false)),
      throwsA(isA<DataViolation>()),
    );
    await expectLater(
      installer.install(v2, entries(path: '../escape')),
      throwsA(isA<DataViolation>()),
    );
    await expectLater(
      installer.install(v2, entries(), cancelled: () => true),
      throwsA(isA<DataViolation>()),
    );
    await expectLater(
      installer.install(
        v2,
        entries(),
        beforeActivate: () async {
          throw StateError('power failure');
        },
      ),
      throwsStateError,
    );
    expect(await installer.activeVersion('fixture-pack'), '1.0.0');
    await installer.install(v2, entries());
    expect(await installer.activeVersion('fixture-pack'), '2.0.0');
    await installer.activateInstalled('fixture-pack', '1.0.0');
    expect(await installer.activeVersion('fixture-pack'), '1.0.0');
    final altered = v1.toJson();
    altered['locale'] = 'es';
    await expectLater(
      PackManifest.parse(altered).verify({'test-key': key.bytes}, '0.1.0'),
      throwsA(isA<DataViolation>()),
    );
    await expectLater(v1.verify({}, '0.1.0'), throwsA(isA<DataViolation>()));
    await expectLater(
      v1.verify({'test-key': key.bytes}, '0.0.1'),
      throwsA(isA<DataViolation>()),
    );
    for (final path in [
      '../bad',
      '/absolute',
      'a/../../bad',
      'a\\bad',
      'C:/bad',
      'con.txt',
      'a//b',
    ]) {
      expect(() => safePackPath(path), throwsA(isA<DataViolation>()));
    }
  });
}

