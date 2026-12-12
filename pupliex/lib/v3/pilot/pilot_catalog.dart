import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:crypto/crypto.dart';

import '../data/models.dart';
import '../data/pack_manifest.dart';

enum ImageRole { thumb, low, normal }

final class PilotVariant {
  final ImageRole role;
  final String path, hash;
  final int width, height, byteCount;
  PilotVariant.fromJson(Json j)
    : role = ImageRole.values.byName(requiredText(j['role'], 'role')),
      path = safePackPath(j['path']),
      hash = requiredText(j['sha256'], 'hash'),
      width = nonnegative(j['width'], 'width'),
      height = nonnegative(j['height'], 'height'),
      byteCount = nonnegative(j['bytes'], 'bytes') {
    requireData(
      RegExp(r'^[0-9a-f]{64}$').hasMatch(hash) &&
          width > 0 &&
          height > 0 &&
          width <= 2048 &&
          height <= 2048 &&
          byteCount > 0 &&
          byteCount <= 4 * 1024 * 1024,
      'Invalid image variant',
    );
    requireData(path.endsWith('.webp'), 'Only compiled WebP is accepted');
  }
}

final class PilotAsset {
  final String id, label, description, type, rightsId, masterHash;
  final String? senseId;
  final int revision;
  final Map<ImageRole, PilotVariant> variants;
  final bool acquired, mapped, visualApproved, rightsApproved, gradedApproved;
  final List<String> capabilities;
  PilotAsset.fromJson(Json j)
    : id = stableId(j['assetId']),
      label = requiredText(j['label'], 'label'),
      description = requiredText(j['description'], 'description'),
      type = requiredText(j['type'], 'type'),
      rightsId = stableId(j['rightsId']),
      masterHash = requiredText(j['masterSha256'], 'master hash'),
      senseId = j['senseId'] as String?,
      revision = nonnegative(j['revision'], 'revision'),
      acquired = j['acquired'] == true,
      mapped = j['mapped'] == true,
      visualApproved = j['visualReview'] == 'approved',
      rightsApproved = j['rightsReview'] == 'approved',
      gradedApproved = j['gradedReview'] == 'approved',
      capabilities = stringList(j['gradedCapabilities'], 'capabilities'),
      variants = Map.unmodifiable({
        for (final row in records(j, 'variants'))
          ImageRole.values.byName(row['role'] as String): PilotVariant.fromJson(
            row,
          ),
      }) {
    requireData(
      revision > 0 && RegExp(r'^[a-f0-9]{64}$').hasMatch(masterHash),
      'Invalid asset revision',
    );
    requireData(
      {'illustration', 'sequence', 'scene', 'photo'}.contains(type),
      'Unsupported asset type',
    );
    requireData(
      (type == 'scene') == (senseId == null),
      'Invalid scene/sense association',
    );
    requireData(
      variants.length == records(j, 'variants').length &&
          variants.containsKey(ImageRole.normal) &&
          variants.containsKey(ImageRole.low) &&
          (type == 'scene' || variants.containsKey(ImageRole.thumb)),
      'Missing or duplicate image role',
    );
    for (final v in variants.values) {
      final edge = type == 'scene'
          ? v.width
          : (v.width > v.height ? v.width : v.height);
      final target = type == 'scene'
          ? (v.role == ImageRole.normal ? 2048 : 1280)
          : switch (v.role) {
              ImageRole.thumb => 192,
              ImageRole.low => 512,
              ImageRole.normal => 1024,
            };
      requireData(edge == target, 'Wrong variant dimensions');
      final normal = variants[ImageRole.normal]!;
      requireData(
        (v.width * normal.height - v.height * normal.width).abs() <=
            normal.width,
        'Variant aspect ratio changed',
      );
    }
    if (visualApproved || rightsApproved || gradedApproved) {
      requireData(
        j['reviewedMasterSha256'] == masterHash &&
            requiredText(j['reviewerId'], 'reviewer').isNotEmpty &&
            nonnegative(j['reviewedAt'], 'reviewedAt') >= 0,
        'Review not bound to source revision',
      );
      final hashes = stringList(j['reviewedVariantHashes'], 'reviewed hashes');
      requireData(
        hashes.length == variants.length &&
            variants.values.every((v) => hashes.contains(v.hash)),
        'Review not bound to image bytes',
      );
    }
    requireData(
      gradedApproved
          ? (visualApproved &&
                rightsApproved &&
                acquired &&
                mapped &&
                capabilities.isNotEmpty)
          : capabilities.isEmpty,
      'Invalid graded eligibility',
    );
  }
  bool eligible(String capability) =>
      acquired &&
      mapped &&
      visualApproved &&
      rightsApproved &&
      gradedApproved &&
      capabilities.contains(capability);
}

final class SceneRegion {
  final String senseId, label, accessibleLabelKey;
  final int order;
  final List<Offset> polygon;
  final Rect bounds;
  SceneRegion._(
    this.senseId,
    this.label,
    this.accessibleLabelKey,
    this.order,
    this.polygon,
    this.bounds,
  );
  factory SceneRegion.fromJson(Json j) {
    final points = j['polygon'];
    requireData(points is List && points.length >= 3, 'Invalid polygon');
    final vertices = <Offset>[];
    for (final v in points as List) {
      requireData(
        v is List &&
            v.length == 2 &&
            v.every((p) => p is num && p.isFinite && p >= 0 && p <= 1),
        'Invalid normalized point',
      );
      final pair = v as List;
      vertices.add(
        Offset((pair[0] as num).toDouble(), (pair[1] as num).toDouble()),
      );
    }
    requireData(vertices.toSet().length == vertices.length, 'Duplicate vertex');
    final xs = vertices.map((v) => v.dx), ys = vertices.map((v) => v.dy);
    final bounds = Rect.fromLTRB(
      xs.reduce((a, b) => a < b ? a : b),
      ys.reduce((a, b) => a < b ? a : b),
      xs.reduce((a, b) => a > b ? a : b),
      ys.reduce((a, b) => a > b ? a : b),
    );
    double area = 0;
    for (var i = 0; i < vertices.length; i++) {
      final a = vertices[i], b = vertices[(i + 1) % vertices.length];
      area += a.dx * b.dy - b.dx * a.dy;
      for (var k = i + 2; k < vertices.length; k++) {
        if (i == 0 && k == vertices.length - 1) {
          continue;
        }
        requireData(
          !_intersects(a, b, vertices[k], vertices[(k + 1) % vertices.length]),
          'Self-intersecting hotspot',
        );
      }
    }
    requireData(
      area.abs() > 1e-6 && j['overlapRule'] == 'reject',
      'Invalid area or overlap rule',
    );
    return SceneRegion._(
      stableId(j['senseId']),
      requiredText(j['label'], 'label'),
      stableId(j['accessibleLabelKey']),
      nonnegative(j['order'], 'order'),
      List.unmodifiable(vertices),
      bounds,
    );
  }
  static double _cross(Offset a, Offset b, Offset p) =>
      (b.dx - a.dx) * (p.dy - a.dy) - (b.dy - a.dy) * (p.dx - a.dx);
  static bool _on(Offset a, Offset b, Offset p) =>
      _cross(a, b, p).abs() < 1e-10 &&
      p.dx >= ((a.dx < b.dx ? a.dx : b.dx) - 1e-10) &&
      p.dx <= ((a.dx > b.dx ? a.dx : b.dx) + 1e-10) &&
      p.dy >= ((a.dy < b.dy ? a.dy : b.dy) - 1e-10) &&
      p.dy <= ((a.dy > b.dy ? a.dy : b.dy) + 1e-10);
  static bool _intersects(Offset a, Offset b, Offset c, Offset d) {
    if (_on(a, b, c) || _on(a, b, d) || _on(c, d, a) || _on(c, d, b)) {
      return true;
    }
    return (_cross(a, b, c) > 0) != (_cross(a, b, d) > 0) &&
        (_cross(c, d, a) > 0) != (_cross(c, d, b) > 0);
  }

  bool contains(Offset point) {
    var inside = false;
    for (var i = 0; i < polygon.length; i++) {
      final a = polygon[i], b = polygon[(i + 1) % polygon.length];
      if (_on(a, b, point)) {
        return true;
      }
      if ((a.dy > point.dy) != (b.dy > point.dy) &&
          point.dx < (b.dx - a.dx) * (point.dy - a.dy) / (b.dy - a.dy) + a.dx) {
        inside = !inside;
      }
    }
    return inside;
  }
}

final class PilotScene {
  final String id, assetId;
  final int revision, pageIndex;
  final bool referenceOnly;
  final List<SceneRegion> regions;
  PilotScene.fromJson(Json j)
    : id = stableId(j['sceneId']),
      assetId = stableId(j['assetId']),
      revision = nonnegative(j['imageRevision'], 'image revision'),
      pageIndex = nonnegative(j['pageIndex'], 'page index'),
      referenceOnly = j['referenceOnly'] == true,
      regions = List.unmodifiable(
        records(j, 'hotspots').map(SceneRegion.fromJson).toList()
          ..sort((a, b) => a.order.compareTo(b.order)),
      ) {
    requireData(
      (referenceOnly ? regions.isEmpty : regions.isNotEmpty) &&
          regions.map((r) => r.order).toSet().length == regions.length &&
          regions.map((r) => r.senseId).toSet().length == regions.length,
      'Invalid scene region order',
    );
    for (var i = 0; i < regions.length; i++) {
      for (var j = i + 1; j < regions.length; j++) {
        requireData(
          !regions[i].bounds.overlaps(regions[j].bounds),
          'Overlapping hotspot bounds',
        );
      }
    }
  }
  SceneRegion? hit(Offset normalized) {
    if (!normalized.dx.isFinite ||
        !normalized.dy.isFinite ||
        normalized.dx < 0 ||
        normalized.dx > 1 ||
        normalized.dy < 0 ||
        normalized.dy > 1) {
      return null;
    }
    SceneRegion? match;
    for (final r in regions) {
      if (r.contains(normalized)) {
        // Shared polygon boundaries cannot be graded by iteration order.
        if (match != null) return null;
        match = r;
      }
    }
    return match;
  }
}

/// Deliberately local-only reader. All bytes are checked before decoding.
/// Candidate loading is available solely in a debug preview, not graded lessons.
final class PilotCatalog {
  final Directory directory;
  final Map<String, PilotAsset> assets;
  final Map<String, PilotScene> scenes;
  final Map<String, Json> rights;
  final bool reviewOnly;
  PilotCatalog._(
    this.directory,
    this.assets,
    this.scenes,
    this.rights,
    this.reviewOnly,
  );
  static Future<PilotCatalog> open(
    Directory directory, {
    bool allowReviewCandidates = false,
    PackManifest? signedManifest,
    Map<String, List<int>> trustedKeys = const {},
    String appVersion = '0.1.0',
    bool requirePilotScope = true,
  }) async {
    requireData(
      await FileSystemEntity.type(directory.path, followLinks: false) ==
          FileSystemEntityType.directory,
      'Unsafe pack root',
    );
    final path = '${directory.path}${Platform.pathSeparator}manifest.json';
    final file = File(path);
    requireData(
      await FileSystemEntity.type(path, followLinks: false) ==
              FileSystemEntityType.file &&
          await file.length() <= (requirePilotScope ? 4 : 32) * 1024 * 1024,
      'Missing or oversized manifest',
    );
    final raw = await file.readAsBytes();
    final root = jsonMap(jsonDecode(utf8.decode(raw)));
    requireData(root['schemaVersion'] == 1, 'Unknown pilot version');
    final reviewOnly = root['status'] == 'candidate-review-only';
    requireData(
      root['status'] == 'approved' || (reviewOnly && allowReviewCandidates),
      'Candidate pack not eligible for learning',
    );
    if (!reviewOnly) {
      requireData(
        signedManifest != null,
        'Approved catalog requires trusted signed manifest',
      );
      final verified = PackManifest.parse(signedManifest!.toJson());
      await verified.verify(trustedKeys, appVersion);
      final signedFiles = {for (final f in verified.files) f.path: f};
      final entry = signedFiles['manifest.json'];
      requireData(
        entry != null &&
            entry.bytes == raw.length &&
            entry.sha256 == sha256.convert(raw).toString(),
        'Catalog not bound to signature',
      );
      for (final j in records(root, 'media')) {
        for (final v in records(j, 'variants')) {
          final match = signedFiles[v['path']];
          requireData(
            match != null &&
                match.bytes == v['bytes'] &&
                match.sha256 == v['sha256'],
            'Image not bound to signature',
          );
        }
      }
    }
    final rights = <String, Json>{};
    for (final row in records(root, 'rights')) {
      final id = stableId(row['rightsId']);
      requireData(!rights.containsKey(id), 'Duplicate rights');
      for (final field in [
        'creator',
        'sourceUrl',
        'license',
        'licenseVersion',
        'attribution',
        'evidenceRef',
      ]) {
        requiredText(row[field], field);
      }
      rights[id] = row;
    }
    final assets = <String, PilotAsset>{};
    final senseIds = <String>{};
    final masters = <String>{};
    final normalHashes = <String>{};
    for (final j in records(root, 'media')) {
      final a = PilotAsset.fromJson(j);
      requireData(
        !assets.containsKey(a.id) && rights.containsKey(a.rightsId),
        'Duplicate asset or unknown rights',
      );
      requireData(
        masters.add(a.masterHash) &&
            normalHashes.add(a.variants[ImageRole.normal]!.hash),
        'Duplicate visual asset; use one reviewed sense binding instead',
      );
      if (a.senseId != null) {
        requireData(senseIds.add(a.senseId!), 'Duplicate sense image');
      }
      final r = rights[a.rightsId]!;
      final cleared =
          r['reviewStatus'] == 'approved' &&
          r['commercialUse'] == true &&
          r['redistribution'] == true &&
          r['modificationsAllowed'] == true &&
          {'notApplicable', 'verified'}.contains(r['modelRelease']) &&
          {'notApplicable', 'verified'}.contains(r['propertyRelease']) &&
          r['reviewerId'] is String &&
          (r['reviewerId'] as String).trim().isNotEmpty &&
          r['reviewedAt'] is int &&
          (r['reviewedAt'] as int) >= 0;
      requireData(!a.rightsApproved || cleared, 'Invalid asset rights');
      if (!reviewOnly) {
        requireData(
          a.visualApproved && a.rightsApproved && a.acquired && a.mapped,
          'Unapproved content',
        );
      }
      assets[a.id] = a;
    }
    final scenes = <String, PilotScene>{};
    for (final j in records(root, 'scenes')) {
      final scene = PilotScene.fromJson(j);
      final asset = assets[scene.assetId];
      requireData(
        !scenes.containsKey(scene.id) &&
            (!requirePilotScope || !scene.referenceOnly) &&
            asset?.type == 'scene' &&
            asset?.revision == scene.revision &&
            scene.regions.every((r) => senseIds.contains(r.senseId)),
        'Invalid scene relationship',
      );
      scenes[scene.id] = scene;
    }
    if (requirePilotScope) {
      requireData(
        senseIds.length == 100 && scenes.length == 5 && assets.length == 105,
        'Pilot scope mismatch',
      );
    } else {
      requireData(
        !reviewOnly &&
            senseIds.isNotEmpty &&
            scenes.isNotEmpty &&
            assets.length <= 20000,
        'Full catalog requires reviewed signed nonempty content',
      );
    }
    return PilotCatalog._(
      directory,
      Map.unmodifiable(assets),
      Map.unmodifiable(scenes),
      Map.unmodifiable(rights),
      reviewOnly,
    );
  }

  bool eligible(PilotAsset asset, String capability) =>
      !reviewOnly &&
      identical(assets[asset.id], asset) &&
      asset.eligible(capability);
  Future<Uint8List> read(PilotVariant variant) async {
    final segments = safePackPath(variant.path).split('/');
    var path = directory.path;
    for (var i = 0; i < segments.length; i++) {
      path += '${Platform.pathSeparator}${segments[i]}';
      final type = await FileSystemEntity.type(path, followLinks: false);
      requireData(
        type ==
            (i == segments.length - 1
                ? FileSystemEntityType.file
                : FileSystemEntityType.directory),
        'Missing or unsafe local asset',
      );
    }
    final f = File(path);
    requireData(await f.length() == variant.byteCount, 'Image size mismatch');
    final bytes = await f.readAsBytes();
    requireData(
      bytes.length >= 12 &&
          String.fromCharCodes(bytes.take(4)) == 'RIFF' &&
          String.fromCharCodes(bytes.skip(8).take(4)) == 'WEBP',
      'Invalid WebP container',
    );
    requireData(
      sha256.convert(bytes).toString() == variant.hash,
      'Image checksum mismatch',
    );
    final buffer = await ImmutableBuffer.fromUint8List(bytes);
    try {
      final descriptor = await ImageDescriptor.encoded(buffer);
      try {
        requireData(
          descriptor.width == variant.width &&
              descriptor.height == variant.height,
          'Decoded dimensions mismatch',
        );
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
    return bytes;
  }

  Future<void> verifyAll() async {
    for (final a in assets.values) {
      for (final v in a.variants.values) {
        final bytes = await read(v);
        final codec = await instantiateImageCodec(bytes);
        try {
          requireData(codec.frameCount == 1, 'Expected a static 2D image');
          final frame = await codec.getNextFrame();
          try {
            requireData(
              frame.image.width == v.width && frame.image.height == v.height,
              'Frame dimensions mismatch',
            );
          } finally {
            frame.image.dispose();
          }
        } finally {
          codec.dispose();
        }
      }
    }
  }
}
