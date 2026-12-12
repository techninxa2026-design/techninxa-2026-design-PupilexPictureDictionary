import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:sqflite/sqflite.dart';

import 'database.dart';
import 'models.dart';

String _segment(Object? raw) {
  final s = requiredText(raw, 'pack identifier');
  requireData(
    RegExp(r'^[a-z0-9][a-z0-9._-]{0,79}$').hasMatch(s) && !s.endsWith('.'),
    'Unsafe pack identifier',
  );
  return s;
}

String safePackPath(Object? raw) {
  final path = requiredText(raw, 'path');
  requireData(
    path.length <= 240 &&
        path
            .split('/')
            .every(
              (s) =>
                  RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,79}$').hasMatch(s) &&
                  !s.endsWith('.') &&
                  !RegExp(
                    r'^(con|prn|aux|nul|com[1-9]|lpt[1-9])(?:\.|$)',
                    caseSensitive: false,
                  ).hasMatch(s),
            ),
    'Unsafe pack path',
  );
  return path;
}

String _sha(Object? raw) {
  final s = requiredText(raw, 'SHA-256');
  requireData(RegExp(r'^[0-9a-f]{64}$').hasMatch(s), 'Invalid SHA-256');
  return s;
}

List<int> _version(Object? raw) {
  final s = requiredText(raw, 'version');
  requireData(
    RegExp(r'^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$').hasMatch(s),
    'Invalid semantic version',
  );
  final parts = s.split('.').map(int.parse).toList();
  requireData(parts.every((n) => n <= 1000000), 'Version out of range');
  return parts;
}

bool versionAtLeast(String actual, String minimum) {
  final a = _version(actual), b = _version(minimum);
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) {
      return a[i] > b[i];
    }
  }
  return true;
}

final class PackFileSpec {
  final String path, sha256;
  final int bytes;
  PackFileSpec.fromJson(Json j)
    : path = safePackPath(j['path']),
      sha256 = _sha(j['sha256']),
      bytes = nonnegative(j['bytes'], 'bytes');
}

final class PackManifest {
  static const maxBytes = 512 * 1024 * 1024;
  final Json signedJson;
  final String id, version, locale, compatibility, minimumAppVersion, keyId;
  final int bytes;
  final List<PackFileSpec> files;
  final List<String> rightsIds;
  final Map<String, String> dependencies;
  final List<int> signature;
  PackManifest._(
    this.signedJson,
    this.id,
    this.version,
    this.locale,
    this.compatibility,
    this.minimumAppVersion,
    this.keyId,
    this.bytes,
    this.files,
    this.rightsIds,
    this.dependencies,
    this.signature,
  );
  factory PackManifest.parse(Json raw) {
    final j = jsonMap(jsonDecode(jsonEncode(raw)));
    final id = _segment(j['packId']),
        version = requiredText(j['version'], 'version'),
        locale = localeTag(j['locale']);
    _version(version);
    final minimum = requiredText(j['minimumAppVersion'], 'minimumAppVersion');
    _version(minimum);
    final compatibility = requiredText(j['compatibility'], 'compatibility');
    requireData(compatibility == 'v3-exchange-1', 'Unsupported compatibility');
    final bytes = nonnegative(j['bytes'], 'bytes');
    requireData(bytes > 0 && bytes <= maxBytes, 'Pack size out of bounds');
    final files = records(j, 'files').map(PackFileSpec.fromJson).toList();
    requireData(
      files.isNotEmpty && files.length <= 20000,
      'Invalid file count',
    );
    final paths = <String>{};
    for (final f in files) {
      requireData(
        paths.add(f.path.toLowerCase()),
        'Duplicate/case-conflicting path',
      );
    }
    for (final p in paths) {
      final chunks = p.split('/');
      for (var i = 1; i < chunks.length; i++) {
        requireData(
          !paths.contains(chunks.take(i).join('/')),
          'File/directory path conflict',
        );
      }
    }
    requireData(
      files.fold<int>(0, (sum, f) => sum + f.bytes) == bytes,
      'Manifest byte count mismatch',
    );
    final rights = stringList(j['licenseRightsIds'], 'licenseRightsIds');
    requireData(rights.isNotEmpty, 'Missing pack license references');
    final deps = <String, String>{};
    for (final dep in records(j, 'dependencies')) {
      final key = _segment(dep['packId']),
          v = requiredText(dep['version'], 'dependency version');
      _version(v);
      requireData(key != id && !deps.containsKey(key), 'Invalid dependency');
      deps[key] = v;
    }
    final sig = jsonMap(j['signature']);
    requireData(sig['algorithm'] == 'Ed25519', 'Unsupported signature');
    final keyId = stableId(sig['keyId']);
    final signature = base64Decode(requiredText(sig['value'], 'signature'));
    requireData(signature.length == 64, 'Invalid signature length');
    j.remove('signature');
    canonicalJson(j);
    return PackManifest._(
      j,
      id,
      version,
      locale,
      compatibility,
      minimum,
      keyId,
      bytes,
      List.unmodifiable(files),
      rights,
      Map.unmodifiable(deps),
      List.unmodifiable(signature),
    );
  }
  Json toJson() => {
    ...signedJson,
    'signature': {
      'algorithm': 'Ed25519',
      'keyId': keyId,
      'value': base64Encode(signature),
    },
  };
  Future<void> verify(
    Map<String, List<int>> trustedKeys,
    String appVersion,
  ) async {
    requireData(
      versionAtLeast(appVersion, minimumAppVersion),
      'App update required',
    );
    final key = trustedKeys[keyId];
    requireData(key != null && key.length == 32, 'Unknown signing key');
    final valid = await Ed25519().verify(
      utf8.encode(canonicalJson(signedJson)),
      signature: Signature(
        signature,
        publicKey: SimplePublicKey(key!, type: KeyPairType.ed25519),
      ),
    );
    requireData(valid, 'Invalid pack signature');
  }
}

/// Transport supplies bounded file streams, never arbitrary filesystem paths.
/// A ZIP adapter must reject links and duplicate entries before emitting these.
final class PackEntry {
  final String path;
  final Stream<List<int>> bytes;
  final bool isRegularFile;
  const PackEntry(this.path, this.bytes, {this.isRegularFile = true});
}

final class PackInstaller {
  final V3Database database;
  final Directory root;
  final Map<String, List<int>> trustedKeys;
  final String appVersion;
  PackInstaller({
    required this.database,
    required this.root,
    required this.trustedKeys,
    required this.appVersion,
  });

  String _join(String a, String b) => '$a${Platform.pathSeparator}$b';
  Future<void> _verifyFiles(Directory dir, PackManifest m) async {
    requireData(
      await FileSystemEntity.type(dir.path, followLinks: false) ==
          FileSystemEntityType.directory,
      'Missing pack directory',
    );
    final expected = {for (final f in m.files) f.path: f};
    final seen = <String>{};
    await for (final entity in dir.list(recursive: true, followLinks: false)) {
      requireData(entity is! Link, 'Pack contains link');
      if (entity is File) {
        final path = entity.path
            .substring(dir.path.length + 1)
            .replaceAll(Platform.pathSeparator, '/');
        final f = expected[path];
        requireData(f != null && seen.add(path), 'Unexpected installed file');
        requireData(
          await entity.length() == f!.bytes,
          'Installed file size mismatch',
        );
        requireData(
          (await crypto.sha256.bind(entity.openRead()).first).toString() ==
              f.sha256,
          'Installed file hash mismatch',
        );
      }
    }
    requireData(seen.length == expected.length, 'Missing installed file');
  }

  Future<void> _dependencies(DatabaseExecutor tx, PackManifest m) async {
    for (final dep in m.dependencies.entries) {
      final active = await tx.query(
        'active_packs',
        where: 'id=? AND version=?',
        whereArgs: [dep.key, dep.value],
      );
      requireData(active.isNotEmpty, 'Missing active dependency ${dep.key}');
    }
    // Reject activating a version which would break any other active pack.
    final rows = await tx.rawQuery(
      'SELECT p.manifest FROM installed_packs p JOIN active_packs a ON p.id=a.id AND p.version=a.version WHERE p.id<>?',
      [m.id],
    );
    for (final row in rows) {
      final other = PackManifest.parse(
        jsonMap(jsonDecode(row['manifest'] as String)),
      );
      final expected = other.dependencies[m.id];
      requireData(
        expected == null || expected == m.version,
        'Activation breaks a dependent pack',
      );
    }
  }

  Future<void> install(
    PackManifest manifest,
    Stream<PackEntry> entries, {
    bool Function()? cancelled,
    void Function(int, int)? onProgress,
    TransactionHook? beforeActivate,
  }) async {
    // Verify detached manifest against trust root before allocating storage.
    final m = PackManifest.parse(manifest.toJson());
    await m.verify(trustedKeys, appVersion);
    void checkCancel() {
      requireData(!(cancelled?.call() ?? false), 'Installation cancelled');
    }

    checkCancel();
    await root.create(recursive: true);
    requireData(
      await FileSystemEntity.type(root.path, followLinks: false) ==
          FileSystemEntityType.directory,
      'Unsafe pack root',
    );
    final staging = await root.createTemp('.stage-');
    final finalDir = Directory(_join(root.path, '${m.id}@${m.version}'));
    final expected = {for (final f in m.files) f.path: f};
    final seen = <String>{};
    var written = 0;
    try {
      await for (final entry in entries) {
        checkCancel();
        requireData(entry.isRegularFile, 'Non-regular pack entry');
        final path = safePackPath(entry.path), spec = expected[path];
        requireData(
          spec != null && seen.add(path),
          'Unexpected or duplicate pack entry',
        );
        final file = File(
          _join(staging.path, path.replaceAll('/', Platform.pathSeparator)),
        );
        await file.parent.create(recursive: true);
        final sink = file.openWrite();
        var count = 0;
        try {
          await for (final chunk in entry.bytes) {
            checkCancel();
            count += chunk.length;
            requireData(count <= spec!.bytes, 'File exceeds signed size');
            sink.add(chunk);
            written += chunk.length;
            onProgress?.call(written, m.bytes);
          }
          await sink.flush();
        } finally {
          await sink.close();
        }
        requireData(count == spec!.bytes, 'File size mismatch');
        requireData(
          (await crypto.sha256.bind(file.openRead()).first).toString() ==
              spec.sha256,
          'File hash mismatch',
        );
      }
      requireData(
        seen.length == expected.length && written == m.bytes,
        'Incomplete pack',
      );
      checkCancel();
      // Atomic directory publication on same filesystem; an interrupted publish
      // can leave an inert verified directory but never change active pointer.
      await database.db.transaction((tx) async {
        await _dependencies(tx, m);
        final old = await tx.query(
          'installed_packs',
          where: 'id=? AND version=?',
          whereArgs: [m.id, m.version],
        );
        final type = await FileSystemEntity.type(
          finalDir.path,
          followLinks: false,
        );
        if (type == FileSystemEntityType.notFound) {
          await staging.rename(finalDir.path);
        } else {
          requireData(
            type == FileSystemEntityType.directory,
            'Conflicting pack path',
          );
          await _verifyFiles(finalDir, m);
        }
        final raw = canonicalJson(m.toJson());
        if (old.isEmpty) {
          await tx.insert('installed_packs', {
            'id': m.id,
            'version': m.version,
            'path': finalDir.path,
            'manifest': raw,
          });
        } else {
          requireData(
            old.single['manifest'] == raw &&
                old.single['path'] == finalDir.path,
            'Pack version is immutable',
          );
        }
        if (beforeActivate != null) {
          await beforeActivate();
        }
        checkCancel();
        await tx.insert('active_packs', {
          'id': m.id,
          'version': m.version,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
    } finally {
      if (await staging.exists()) {
        await staging.delete(recursive: true);
      }
    }
  }

  Future<String?> activeVersion(String id) async {
    final rows = await database.db.query(
      'active_packs',
      where: 'id=?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : rows.single['version'] as String;
  }

  Future<void> activateInstalled(String id, String version) async {
    await database.db.transaction((tx) async {
      final rows = await tx.query(
        'installed_packs',
        where: 'id=? AND version=?',
        whereArgs: [id, version],
      );
      requireData(rows.isNotEmpty, 'Pack version is not installed');
      final row = rows.single,
          m = PackManifest.parse(
            jsonMap(jsonDecode(row['manifest'] as String)),
          );
      await m.verify(trustedKeys, appVersion);
      await _dependencies(tx, m);
      await _verifyFiles(Directory(row['path'] as String), m);
      await tx.insert('active_packs', {
        'id': id,
        'version': version,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
