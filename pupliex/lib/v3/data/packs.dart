import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:sqflite/sqflite.dart';

import 'database.dart';
import 'models.dart';
import 'pack_manifest.dart';
export 'pack_manifest.dart';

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
    Future<void> Function(Directory)? validateStaging,
    Future<void> Function(Transaction)? onActivate,
    bool preventReplacingActive = false,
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
      if (validateStaging != null) await validateStaging(staging);
      checkCancel();
      // Atomic directory publication on same filesystem; an interrupted publish
      // can leave an inert verified directory but never change active pointer.
      await database.db.transaction((tx) async {
        await _dependencies(tx, m);
        if (preventReplacingActive) {
          final active = await tx.query('active_packs',
            where: 'id=?', whereArgs: [m.id]);
          requireData(active.isEmpty || active.single['version'] == m.version,
            'Use a new media pack ID; replacing the active pack would break an existing catalog');
        }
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
        if (onActivate != null) await onActivate(tx);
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

  /// Verify an active pack and its full dependency chain without changing any
  /// active pointer. The caller compares the returned signed manifest to the
  /// exact catalog declaration.
  Future<PackManifest> verifyActive(String id, String version) async {
    final visited = <String, PackManifest>{};
    final visiting = <String>{};
    Future<PackManifest> visit(String id, String version) async {
      final key = '$id@$version';
      if (visited.containsKey(key)) return visited[key]!;
      requireData(visiting.add(key), 'Active pack dependency cycle');
      final rows = await database.db.rawQuery(
        'SELECT p.path,p.manifest FROM installed_packs p JOIN active_packs a ON p.id=a.id AND p.version=a.version WHERE p.id=? AND p.version=?',
        [id,version],
      );
      requireData(rows.length == 1, 'Required pack is not active');
      final row = rows.single;
      final m = PackManifest.parse(jsonMap(jsonDecode(row['manifest'] as String)));
      requireData(m.id == id && m.version == version, 'Installed pack identity mismatch');
      await m.verify(trustedKeys, appVersion);
      final expected = _join(root.path, key);
      requireData(row['path'] == expected, 'Installed pack path mismatch');
      await _verifyFiles(Directory(expected), m);
      for (final dep in m.dependencies.entries) {
        await visit(dep.key, dep.value);
      }
      visiting.remove(key);
      return visited[key] = m;
    }
    return visit(id,version);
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

