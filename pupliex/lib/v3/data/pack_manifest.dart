import 'dart:convert';

import 'package:cryptography/cryptography.dart';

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

