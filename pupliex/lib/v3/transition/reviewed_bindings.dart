import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Offset;

import 'package:crypto/crypto.dart';

import '../../core/repository.dart';
import '../data/models.dart';
import '../data/pack_manifest.dart';
import '../pilot/pilot_catalog.dart';

/// Bind reviewed meanings to the *runtime* vocabulary, not just stable IDs.
/// A corrected spelling, label, kind, topic context or page assignment must
/// receive new editorial review. This digest excludes legacy crop coordinates
/// (they are never reused for 2D geometry), but includes their presence.
String corpusIdentity(Repository repo) {
  final units = [...repo.units]..sort((a,b)=>a.id.compareTo(b.id));
  final topics = [...repo.topics]..sort((a,b)=>a.id.compareTo(b.id));
  return sha256.convert(utf8.encode(canonicalJson({
    'units': [for (final u in units) {'id':u.id,'title':u.title,'topics':u.topicIds}],
    'topics': [for (final t in topics) {
      'id':t.id,'unit':t.unitId,'title':t.title,
      'pages':[for(final p in t.pages) {'image':p.image,'book':p.book,'w':p.w,'h':p.h}],
      'words':[for(final w in ([...t.words]..sort((a,b)=>a.id.compareTo(b.id))))
        {'id':w.id,'label':w.label,'text':w.text,'kind':w.kind,'page':w.page,'located':w.hasPic}],
    }],
  }))).toString();
}

/// Explicit reviewer-authored identities, never inferred from matching words,
/// page coordinates, or the appearance of an old 3D model.
final class ReviewedWordBinding {
  final String wordId, senseId, assetId, masterHash, reviewerId;
  final int imageRevision;
  ReviewedWordBinding.fromJson(Json j)
    : wordId = stableId(j['wordId']),
      senseId = stableId(j['senseId']),
      assetId = stableId(j['assetId']),
      masterHash = requiredText(j['masterSha256'], 'master hash'),
      reviewerId = stableId(j['reviewerId']),
      imageRevision = nonnegative(j['imageRevision'], 'image revision') {
    requireData(j['reviewStatus'] == 'approved', 'Unreviewed legacy binding');
    requireData(RegExp(r'^[0-9a-f]{64}$').hasMatch(masterHash) && imageRevision > 0, 'Invalid revision binding');
    nonnegative(j['reviewedAt'], 'review date');
  }
}

final class ReviewedPageBinding {
  final String topicId, sceneId, reviewerId;
  final int page, imageRevision;
  final Map<String, String> wordSenses;
  ReviewedPageBinding.fromJson(Json j)
    : topicId = stableId(j['topicId']),
      sceneId = stableId(j['sceneId']),
      reviewerId = stableId(j['reviewerId']),
      page = nonnegative(j['page'], 'page'),
      imageRevision = nonnegative(j['imageRevision'], 'image revision'),
      wordSenses = Map.unmodifiable({
        for (final e in jsonMap(j['wordSenses']).entries)
          stableId(e.key): stableId(e.value),
      }) {
    requireData(j['reviewStatus'] == 'approved' && imageRevision > 0, 'Unreviewed page binding');
    nonnegative(j['reviewedAt'], 'review date');
  }
  String get key => '$topicId:$page';
}

final class TransitionBindings {
  final Map<String, ReviewedWordBinding> words;
  final Map<String, ReviewedPageBinding> pages;
  TransitionBindings._(this.words, this.pages);
  factory TransitionBindings.parse(Json j) {
    requireData(j['schemaVersion'] == 1, 'Unsupported legacy binding version');
    final words = <String, ReviewedWordBinding>{};
    final pages = <String, ReviewedPageBinding>{};
    for (final raw in records(j, 'words')) {
      final row = ReviewedWordBinding.fromJson(raw);
      requireData(!words.containsKey(row.wordId), 'Duplicate legacy word mapping');
      words[row.wordId] = row;
    }
    for (final raw in records(j, 'pages')) {
      final row = ReviewedPageBinding.fromJson(raw);
      requireData(!pages.containsKey(row.key), 'Duplicate legacy page mapping');
      pages[row.key] = row;
    }
    return TransitionBindings._(Map.unmodifiable(words), Map.unmodifiable(pages));
  }

  /// Exact repository IDs and pages, not labels or historical target counts.
  /// A missing mapping is surfaced; it cannot be replaced with a generic icon.
  List<String> missingCoverage(Repository repo) {
    final missing = <String>[];
    for (final w in repo.allWords) {
      if (!words.containsKey(w.id)) {
        missing.add('word:${w.id}');
      }
    }
    for (final t in repo.topics) {
      for (var p = 0; p < t.pages.length; p++) {
        if (!pages.containsKey('${t.id}:$p')) {
          missing.add('page:${t.id}:$p');
        }
      }
    }
    return List.unmodifiable(missing);
  }
}

/// Prepared cutover boundary. It is deliberately not installed in the current
/// legacy Provider tree: all routes must migrate together after parity.
final class Reviewed2DTransition {
  final PilotCatalog catalog;
  final TransitionBindings bindings;
  final String sourceIdentity;
  Reviewed2DTransition._(this.catalog, this.bindings, this.sourceIdentity);

  static Future<Reviewed2DTransition> open({
    required Repository repository,
    required Directory directory,
    required PackManifest signedManifest,
    required Map<String, List<int>> trustedKeys,
    required String appVersion,
  }) async {
    final verified = PackManifest.parse(signedManifest.toJson());
    await verified.verify(trustedKeys, appVersion);
    final catalog = await PilotCatalog.open(directory, signedManifest: verified,
      trustedKeys: trustedKeys, appVersion: appVersion, requirePilotScope: false);
    requireData(!catalog.reviewOnly, 'Review-only pilot cannot replace learning');
    final signedFile = verified.files.where((f) => f.path == 'legacy_bindings.json').toList();
    requireData(signedFile.length == 1 && signedFile.single.bytes <= 4 * 1024 * 1024, 'Missing signed legacy mappings');
    final file = File('${directory.path}${Platform.pathSeparator}legacy_bindings.json');
    requireData(await FileSystemEntity.type(file.path, followLinks: false) == FileSystemEntityType.file && await file.length() == signedFile.single.bytes, 'Missing or unsafe legacy mapping file');
    final bytes = await file.readAsBytes();
    requireData(sha256.convert(bytes).toString() == signedFile.single.sha256, 'Legacy binding checksum mismatch');
    final rawBindings = jsonMap(jsonDecode(utf8.decode(bytes)));
    requireData(rawBindings['corpusIdentity'] == corpusIdentity(repository), 'Stale reviewed vocabulary revision; re-review changed meanings and coverage');
    final mappings = TransitionBindings.parse(rawBindings);
    requireData(mappings.missingCoverage(repository).isEmpty, 'Incomplete legacy replacement coverage');
    for (final row in mappings.words.values) {
      final word = repository.word(row.wordId);
      final asset = catalog.assets[row.assetId];
      requireData(word != null && asset != null && asset.senseId == row.senseId && asset.revision == row.imageRevision && asset.masterHash == row.masterHash && asset.visualApproved && asset.rightsApproved && asset.acquired && asset.mapped, 'Unknown or stale word binding ${row.wordId}');
    }
    for (final page in mappings.pages.values) {
      final topic = repository.topicOrNull(page.topicId);
      final scene = catalog.scenes[page.sceneId];
      requireData(topic != null && page.page < topic.pages.length && scene != null && scene.revision == page.imageRevision, 'Unknown or stale page binding ${page.key}');
      final boundTopic = topic!;
      final boundScene = scene!;
      final target = catalog.assets[boundScene.assetId]!;
      requireData(target.visualApproved && target.rightsApproved && target.mapped && target.acquired, 'Unapproved scene');
      requireData(!boundScene.referenceOnly || (boundTopic.words.isEmpty && page.wordSenses.isEmpty), 'Reference-only scene cannot replace vocabulary');
      for (final word in boundTopic.wordsOnPage(page.page)) {
        final sense = mappings.words[word.id]!.senseId;
        // Source page locations do not become approved scene geometry.
        if (word.hasPic) {
          requireData(page.wordSenses[word.id] == sense && boundScene.regions.any((r) => r.senseId == sense), 'Missing registered scene hotspot');
        }
      }
      for (final entry in page.wordSenses.entries) {
        final word = repository.word(entry.key);
        requireData(word != null && word.topicId == page.topicId && word.page == page.page && mappings.words[entry.key]?.senseId == entry.value && boundScene.regions.any((r) => r.senseId == entry.value), 'Invalid scene word mapping');
      }
      requireData(page.wordSenses.values.toSet().length == page.wordSenses.length, 'Ambiguous hotspot identities');
    }
    await catalog.verifyAll();
    return Reviewed2DTransition._(catalog, mappings, corpusIdentity(repository));
  }

  PilotAsset? wordImage(String wordId, {String? gradedCapability}) {
    final row = bindings.words[wordId];
    if (row == null) {
      return null;
    }
    final asset = catalog.assets[row.assetId]!;
    if (gradedCapability != null && !catalog.eligible(asset, gradedCapability)) {
      return null;
    }
    return asset;
  }

  /// The scene grade requires a separately approved scene asset, a reviewed
  /// word-to-sense binding and a registered polygon. No old page coordinates.
  bool sceneEligible(String wordId, String topicId, int page) {
    final word = bindings.words[wordId];
    final binding = bindings.pages['$topicId:$page'];
    final scene = pageScene(topicId, page);
    if (word == null || binding == null || scene == null ||
        scene.referenceOnly || binding.wordSenses[wordId] != word.senseId) {
      return false;
    }
    return catalog.eligible(catalog.assets[scene.assetId]!, 'scene') &&
        scene.regions.any((r) => r.senseId == word.senseId);
  }

  bool sceneHit(String wordId, String topicId, int page, Offset normalized) {
    if (!normalized.dx.isFinite || !normalized.dy.isFinite ||
        normalized.dx < 0 || normalized.dx > 1 || normalized.dy < 0 ||
        normalized.dy > 1 || !sceneEligible(wordId, topicId, page)) {
      return false;
    }
    return pageScene(topicId, page)!.hit(normalized)?.senseId ==
        bindings.words[wordId]!.senseId;
  }

  PilotScene? pageScene(String topicId, int page) {
    final row = bindings.pages['$topicId:$page'];
    return row == null ? null : catalog.scenes[row.sceneId];
  }
}
