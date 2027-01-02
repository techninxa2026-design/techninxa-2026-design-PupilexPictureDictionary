import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../data/pack_transport.dart';
import '../data/packs.dart';
import 'course_import.dart';
import 'course_startup.dart';

const bundledCourseIndexAsset = 'assets/reviewed_courses/index.json';
const _maximumIndex = 64 * 1024;
const _maximumPack = 32 * 1024 * 1024;
const _maximumBundle = 256 * 1024 * 1024;
final _hex = RegExp(r'^[0-9a-f]{64}$');
final _packId = RegExp(r'^[a-z0-9][a-z0-9._-]{0,79}$');

String _digest(List<int> bytes) => sha256.convert(bytes).toString();
String _manifestDigest(PackManifest manifest) =>
    _digest(utf8.encode(canonicalJson(manifest.toJson())));

final class _BundledPack {
  final String id, version, asset, sha, manifestSha;
  final int bytes;
  _BundledPack(Json row)
    : id = requiredText(row['packId'], 'pack ID'),
      version = requiredText(row['version'], 'pack version'),
      asset = requiredText(row['asset'], 'pack asset'),
      bytes = nonnegative(row['bytes'], 'pack byte count'),
      sha = requiredText(row['sha256'], 'pack SHA-256'),
      manifestSha = requiredText(row['manifestSha256'], 'manifest SHA-256') {
    requireData(row.length == 6, 'Unexpected bundled pack descriptor fields');
    requireData(_packId.hasMatch(id) && !id.endsWith('.'), 'Invalid pack ID');
    // Parse exact semantic version before using it in an asset path.
    versionAtLeast(version, version);
    requireData(
      asset == 'assets/reviewed_courses/$id.$version.pxpack' &&
          safePackPath(asset) == asset,
      'Invalid bundled pack asset path',
    );
    requireData(
      bytes > 12 && bytes <= _maximumPack,
      'Bundled pack size out of bounds',
    );
    requireData(
      _hex.hasMatch(sha) && _hex.hasMatch(manifestSha),
      'Invalid bundled pack hash',
    );
  }
}

Future<Uint8List> _readAsset(AssetBundle bundle, String path, int limit) async {
  final ByteData data;
  try {
    data = await bundle.load(path);
  } catch (_) {
    throw const DataViolation('Missing bundled course asset');
  }
  requireData(
    data.lengthInBytes > 0 && data.lengthInBytes <= limit,
    'Bundled asset size out of bounds',
  );
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

Future<List<_BundledPack>> _index(AssetBundle bundle, String pin) async {
  requireData(_hex.hasMatch(pin), 'Missing or invalid pinned bundled index');
  final bytes = await _readAsset(
    bundle,
    bundledCourseIndexAsset,
    _maximumIndex,
  );
  requireData(_digest(bytes) == pin, 'Bundled course index hash mismatch');
  final Json root;
  try {
    root = jsonMap(jsonDecode(utf8.decode(bytes)));
  } catch (_) {
    throw const DataViolation('Invalid bundled course index');
  }
  requireData(
    root.length == 2 && root['format'] == 'pupilex-bundled-courses-v1',
    'Unknown bundled course index',
  );
  final packs = records(root, 'packs').map(_BundledPack.new).toList();
  requireData(
    packs.isNotEmpty && packs.length <= 32,
    'Invalid bundled pack count',
  );
  requireData(
    packs.last.id == courseCatalogPackId,
    'Bundled catalog must be last',
  );
  requireData(
    packs.map((p) => p.id).toSet().length == packs.length,
    'Duplicate bundled pack ID',
  );
  requireData(
    packs.fold<int>(0, (sum, p) => sum + p.bytes) <= _maximumBundle,
    'Bundled course payload too large',
  );
  return packs;
}

Future<Uint8List> _packBytes(AssetBundle bundle, _BundledPack spec) async {
  final bytes = await _readAsset(bundle, spec.asset, spec.bytes);
  requireData(
    bytes.length == spec.bytes && _digest(bytes) == spec.sha,
    'Bundled pack hash mismatch',
  );
  return bytes;
}

void _checkManifest(_BundledPack spec, PackManifest manifest) {
  requireData(
    manifest.id == spec.id &&
        manifest.version == spec.version &&
        _manifestDigest(manifest) == spec.manifestSha,
    'Bundled manifest identity mismatch',
  );
  requireData(
    (manifest.id == courseCatalogPackId) ==
        manifest.files.any((f) => f.path == 'catalog.json'),
    'Invalid bundled catalog identity',
  );
}

Future<PackManifest> _verifyTransport(
  _BundledPack spec,
  Uint8List bytes,
  PackInstaller installer,
) async {
  final transport = await PackTransport.open(Stream.value(bytes));
  try {
    final manifest = transport.manifest;
    _checkManifest(spec, manifest);
    await manifest.verify(installer.trustedKeys, installer.appVersion);
    var index = 0;
    await for (final entry in transport.entries()) {
      final spec = manifest.files[index++];
      requireData(
        entry.path == spec.path &&
            (await sha256.bind(entry.bytes).first).toString() == spec.sha256,
        'Bundled signed payload mismatch',
      );
    }
    requireData(index == manifest.files.length, 'Incomplete bundled payload');
    return manifest;
  } finally {
    await transport.close();
  }
}

/// Install only the complete, explicitly pinned package shipped inside this
/// build. Verify every descriptor, signature and dependency order before
/// activation. Existing exact active packages are verified and reused on
/// restart, so users never need to import files or redownload the vocabulary.
/// This cannot create approval, introduce a trust key, or bypass signed
/// catalog activation. A failed new catalog leaves an old active one intact.
Future<PackManifest> installBundledCoursePacks({
  required PackInstaller installer,
  required AssetBundle bundle,
  required String expectedIndexSha256,
  void Function(int, int)? onProgress,
}) async {
  requireData(
    installer.trustedKeys.isNotEmpty,
    'No trusted bundled course signing key',
  );
  final specs = await _index(bundle, expectedIndexSha256);
  final planned = <String, String>{};
  final reused = <String, PackManifest>{};

  // Preflight every package. Do not start installing if a later descriptor,
  // transport digest, signature, identity or dependency is wrong.
  for (final spec in specs) {
    final activeVersion = await installer.activeVersion(spec.id);
    final PackManifest manifest;
    if (activeVersion == spec.version) {
      manifest = await installer.verifyActive(spec.id, spec.version);
      _checkManifest(spec, manifest);
      reused[spec.id] = manifest;
    } else {
      if (activeVersion != null) {
        requireData(
          spec.id == courseCatalogPackId &&
              versionAtLeast(spec.version, activeVersion),
          'Bundled package would replace active media or downgrade catalog',
        );
      }
      manifest = await _verifyTransport(
        spec,
        await _packBytes(bundle, spec),
        installer,
      );
    }
    requireData(
      manifest.dependencies.entries.every(
        (dep) => planned[dep.key] == dep.value,
      ),
      'Bundled course dependency missing or out of order',
    );
    planned[spec.id] = spec.version;
  }

  final total = specs.fold<int>(0, (sum, spec) => sum + spec.bytes);
  var done = 0;
  PackManifest? catalog;
  for (final spec in specs) {
    final PackManifest manifest;
    if (reused.containsKey(spec.id)) {
      // The verified active package cannot silently change between preflight
      // and activation if another installation races this setup.
      manifest = await installer.verifyActive(spec.id, spec.version);
      _checkManifest(spec, manifest);
    } else {
      final bytes = await _packBytes(bundle, spec);
      await _verifyTransport(spec, bytes, installer);
      manifest = await importCoursePack(installer, Stream.value(bytes));
      _checkManifest(spec, manifest);
    }
    if (manifest.id == courseCatalogPackId) catalog = manifest;
    done += spec.bytes;
    onProgress?.call(done, total);
  }
  requireData(catalog != null, 'Bundled course catalog unavailable');
  return catalog!;
}
