import 'dart:convert';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/repository.dart';
import '../data/models.dart';
import '../pilot/pilot_catalog.dart';
import 'edition.dart';

/// Map groups must partition the numbered regions in display order.
final class PreviewGroup {
  final String label;
  final List<String> wordIds;
  PreviewGroup._(this.label, this.wordIds);

  static List<PreviewGroup> parse(Json row, PilotScene scene) {
    if (row['kind'] != 'topic-map') {
      requireData(!row.containsKey('groups'), 'Unexpected map groups');
      return const [];
    }
    final groups = records(row, 'groups');
    requireData(
      groups.length >= 2 && groups.length <= 8,
      'Invalid group count',
    );
    final names = <String>{};
    final result = <PreviewGroup>[];
    for (final group in groups) {
      final name = requiredText(group['label'], 'group label');
      final ids = stringList(group['wordIds'], 'map words');
      requireData(
        group.length == 2 &&
            ids.isNotEmpty &&
            name == name.trim() &&
            name.runes.length <= 100 &&
            !RegExp(r'[\x00-\x1f\x7f\u202a-\u202e\u2066-\u2069]')
                .hasMatch(name) &&
            names.add(name.toLowerCase()),
        'Invalid map group',
      );
      result.add(PreviewGroup._(name, ids));
    }
    requireData(
      listEquals(
        result.expand((g) => g.wordIds).toList(),
        scene.regions.map((r) => r.senseId).toList(),
      ),
      'Map groups do not match picture numbers',
    );
    return List.unmodifiable(result);
  }
}

/// Debug-only artwork. These IDs are dictionary words, never course senses.
/// No conversion to Reviewed2DTransition or exercise capabilities exists.
final class PreviewPage {
  final PilotScene geometry;
  final List<PreviewGroup> groups;
  final String kind, alt, hash, format;
  final int width, height, byteCount;
  final AssetBundle _bundle;

  PreviewPage._(
    this._bundle,
    this.geometry,
    this.groups,
    this.kind,
    this.alt,
    this.hash,
    this.format,
    this.width,
    this.height,
    this.byteCount,
  );

  String get path => '${PrivateScenes.directory}private-$hash.$format';

  Future<Uint8List> read() async {
    requireData(studyPreviewAllowed, 'Development preview only');
    final data = await _bundle.load(path);
    final bytes = Uint8List.sublistView(data);
    requireData(
      bytes.length == byteCount && sha256.convert(bytes).toString() == hash,
      'Scene revision changed',
    );
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      try {
        requireData(
          descriptor.width == width && descriptor.height == height,
          'Wrong scene dimensions',
        );
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
    return bytes;
  }
}

final class PrivateScenes {
  static const directory = 'assets/generated_words/';
  static const index = '${directory}private-scenes.json';
  final Map<String, PreviewPage> pages;
  PrivateScenes._(Map<String, PreviewPage> pages)
    : pages = Map.unmodifiable(pages);
  PreviewPage? page(String topic, int number) => pages['$topic:$number'];

  static Future<PrivateScenes> open(
    Repository repo,
    AssetBundle bundle,
    Set<String> assets,
  ) async {
    requireData(studyPreviewAllowed, 'Development preview only');
    final bytes = await bundle.load(index);
    requireData(bytes.lengthInBytes <= 4 * 1024 * 1024, 'Index too large');
    final raw = Uint8List.sublistView(bytes);
    if (bundledStudy) {
      requireData(
        sha256.convert(raw).toString() == offlineIndexHash,
        'The bundled dictionary index changed',
      );
    }
    final root = jsonMap(jsonDecode(utf8.decode(raw)));
    requireData(
      root['version'] == 1 &&
          root['mode'] == 'development-preview' &&
          root['gradedEligibility'] == false,
      'Invalid scene index',
    );
    for (final input in const {
      'sourceSha256': 'assets/data/pupilex.json',
      'wordManifestSha256': '${directory}bundled/manifest.json',
    }.entries) {
      final value = await bundle.load(input.value);
      requireData(
        sha256.convert(Uint8List.sublistView(value)).toString() ==
            root[input.key],
        'Scene source has changed',
      );
    }
    final remaining = {
      for (final topic in repo.topics)
        for (var i = 0; i < topic.pages.length; i++)
          '${topic.id}:$i': topic.wordsOnPage(i).map((word) => word.id).toSet(),
    };
    final pages = <String, PreviewPage>{};
    final hashes = <String>{};
    for (final row in records(root, 'pages')) {
      final number = nonnegative(row['page'], 'page');
      final key = '${stableId(row['topic'])}:$number';
      final expected = remaining.remove(key);
      final kind = row['kind'];
      requireData(
        expected != null &&
            (expected.isEmpty
                ? kind == 'reference-gallery'
                : kind == 'study-board' ||
                      kind == 'topic-map' ||
                      kind == 'context-scene'),
        'Wrong page kind or duplicate',
      );
      final hash = row['sha256'] as String;
      final width = row['width'] as int, height = row['height'] as int;
      final length = row['bytes'] as int;
      requireData(
        RegExp(r'^[a-f0-9]{64}$').hasMatch(hash) &&
            hashes.add(hash) &&
            {'webp', 'png'}.contains(row['format']) &&
            width > 0 &&
            height > 0 &&
            width * height <= 30000000 &&
            length > 0 &&
            length <= 32 * 1024 * 1024,
        'Invalid preview image',
      );
      final hotspots = <Json>[];
      for (final region in records(row, 'regions')) {
        final id = stableId(region['wordId']);
        requireData(
          expected!.remove(id) && (region['polygon'] as List).length <= 40,
          'Unknown or repeated page word',
        );
        hotspots.add({
          'senseId': id,
          'order': hotspots.length,
          'label': region['accessibleLabel'] == repo.word(id)!.sourceText
              ? repo.word(id)!.text
              : region['accessibleLabel'],
          'accessibleLabelKey': id,
          'overlapRule': 'reject',
          'polygon': region['polygon'],
        });
      }
      requireData(expected!.isEmpty, 'Missing page words');
      final scene = PilotScene.fromJson({
        'sceneId': key,
        'assetId': hash,
        'imageRevision': 1,
        'pageIndex': number,
        'referenceOnly': kind == 'reference-gallery',
        'hotspots': hotspots,
      });
      final page = PreviewPage._(
        bundle,
        scene,
        PreviewGroup.parse(row, scene),
        kind as String,
        requiredText(row['alt'], 'description'),
        hash,
        row['format'] as String,
        width,
        height,
        length,
      );
      requireData(assets.contains(page.path), 'Missing page image');
      pages[key] = page;
    }
    requireData(remaining.isEmpty, 'Incomplete preview');
    return PrivateScenes._(pages);
  }
}
