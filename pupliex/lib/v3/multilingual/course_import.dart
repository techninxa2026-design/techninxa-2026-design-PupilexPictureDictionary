import '../data/catalog.dart';
import '../data/models.dart';
import '../data/pack_transport.dart';
import '../data/packs.dart';
import 'course_startup.dart';

/// Only the owner-pinned key and previously approved signed payloads are
/// accepted. The transport cannot introduce its own trust root.
Future<PackManifest> importCoursePack(
  PackInstaller installer,
  Stream<List<int>> bytes, {
  bool Function()? cancelled,
  void Function(int, int)? onProgress,
}) async {
  final transport = await PackTransport.open(bytes, cancelled: cancelled);
  try {
    final manifest = transport.manifest;
    await manifest.verify(installer.trustedKeys, installer.appVersion);
    final isCatalog = manifest.id == courseCatalogPackId;
    final containsCatalog = manifest.files.any((f) => f.path == 'catalog.json');
    requireData(isCatalog == containsCatalog,
        'Catalog must use the reserved course catalog pack ID');
    Catalog? reviewedCatalog;
    await installer.install(
      manifest,
      transport.entries(),
      cancelled: cancelled,
      onProgress: onProgress,
      preventReplacingActive: !isCatalog,
      validateStaging: isCatalog ? (directory) async {
        final validated = await validateMultilingualCatalog(
          directory: directory,
          installer: installer,
          suppliedManifest: manifest,
        );
        final rights = {for (final r in records(validated.catalog.source, 'rights'))
          r['rightsId']: r['reviewStatus']};
        requireData(manifest.rightsIds.every((id) => rights[id] == 'approved'),
            'Catalog signing rights are not approved');
        requireData(validated.engine.courses.isNotEmpty,
            'No reviewed course can be activated');
        requireData(validated.engine.courses.length == validated.catalog.courses.length,
            'Catalog contains ineligible course declarations');
        reviewedCatalog = validated.catalog;
      } : null,
      // The imported catalog records and the new active pointer commit together.
      onActivate: isCatalog ? (tx) async {
        requireData(reviewedCatalog != null, 'Unvalidated catalog');
        await installer.database.importCatalogInto(tx, reviewedCatalog!);
      } : null,
    );
    return manifest;
  } finally {
    await transport.close();
  }
}
