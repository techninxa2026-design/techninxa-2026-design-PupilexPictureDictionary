import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/data/pack_manifest.dart';

void main() {
  test('owner CLI synthetic detached manifest verifies in Dart', () async {
    final raw = jsonMap(jsonDecode(r'''{"packId":"synthetic","version":"1.0.0","locale":"en","minimumAppVersion":"0.1.0","licenseRightsIds":["synthetic-only"],"dependencies":[],"compatibility":"v3-exchange-1","files":[{"path":"catalog.json","bytes":13,"sha256":"46c0f23bb3f2166baac9dccc76fcbc67b3cbad901db0e9ca01992fbd742d2425"}],"bytes":13,"signature":{"algorithm":"Ed25519","keyId":"synthetic-ci-only","value":"PueKkLTm+Sl8qRE2lAY5a3DKl39JQcOgaHeKGD0y7B/GdCamO3rvW5Y8UHmzBz9HphL+azpzQHg5RIF90+ETBQ=="}}'''));
    final trusted = {'synthetic-ci-only': base64Decode('+SZ92jH2/tpw88ykMqpFlmKWAC5Bts96zsLKCFRrilU=')};
    final pack = PackManifest.parse(raw);
    await pack.verify(trusted, '0.1.0');
    expect(pack.files.single.path, 'catalog.json');
    expect(pack.rightsIds, ['synthetic-only']);
    raw['locale'] = 'es';
    await expectLater(PackManifest.parse(raw).verify(trusted, '0.1.0'), throwsA(isA<DataViolation>()));
  });
}
