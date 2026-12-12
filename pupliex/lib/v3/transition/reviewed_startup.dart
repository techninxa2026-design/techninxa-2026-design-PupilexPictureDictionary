import 'dart:convert';
import 'dart:io';

import '../../core/repository.dart';
import '../data/models.dart';
import '../data/pack_manifest.dart';
import 'reviewed_bindings.dart';

/// Load the owner-installed, independently signed 2D pack. Trust is provided
/// by the application build, never by files supplied alongside the pack.
/// No candidate media, network fallback, or synthetic approval is accepted.
Future<Reviewed2DTransition> loadReviewed2D({
  required Repository repository,
  required Directory directory,
  required Map<String, List<int>> trustedKeys,
  required String appVersion,
}) async {
  requireData(trustedKeys.isNotEmpty, 'No trusted content signing key');
  requireData(
    await FileSystemEntity.type(directory.path, followLinks: false) ==
        FileSystemEntityType.directory,
    'Reviewed 2D pack directory unavailable',
  );
  final file = File(
    '${directory.path}${Platform.pathSeparator}pack_manifest.json',
  );
  requireData(
    await FileSystemEntity.type(file.path, followLinks: false) ==
        FileSystemEntityType.file,
    'Signed 2D pack manifest unavailable',
  );
  final size = await file.length();
  requireData(size > 0 && size <= 8 * 1024 * 1024, 'Invalid manifest size');
  final raw = await file.readAsBytes();
  requireData(raw.length == size, 'Manifest changed while reading');
  final manifest = PackManifest.parse(jsonMap(jsonDecode(utf8.decode(raw))));
  // The transition catalog is self-contained. Do not activate packs with
  // dependencies that this startup path has not independently resolved.
  requireData(manifest.dependencies.isEmpty, 'Unresolved 2D pack dependencies');
  return Reviewed2DTransition.open(
    repository: repository,
    directory: directory,
    signedManifest: manifest,
    trustedKeys: trustedKeys,
    appVersion: appVersion,
  );
}

/// Parse a build-pinned public key. A half-configured build fails closed.
Map<String, List<int>> reviewedBuildTrust(String keyId, String encodedKey) {
  requireData(keyId.isNotEmpty && encodedKey.isNotEmpty,
      'Incomplete trusted content key configuration');
  final id = stableId(keyId);
  final key = base64Decode(encodedKey);
  requireData(key.length == 32, 'Invalid trusted Ed25519 public key');
  return Map.unmodifiable({id: List<int>.unmodifiable(key)});
}
