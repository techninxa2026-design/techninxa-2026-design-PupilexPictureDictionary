import 'models.dart';
import 'pack_manifest.dart';

/// Import shape plus cross-record integrity checks. Review status is data, not
/// proof of a license: a signed reviewed pack is required before release.
final class Catalog {
  final Json source;
  final Map<String, Concept> concepts;
  final Map<String, Sense> senses;
  final Map<String, Lexeme> lexemes;
  final Map<String, Course> courses;
  final Map<String, String> legacyMap;
  Catalog._(
    this.source,
    this.concepts,
    this.senses,
    this.lexemes,
    this.courses,
    this.legacyMap,
  );

  factory Catalog.parse(Json root) {
    requireData(root['schemaVersion'] == 1, 'Unknown catalog version');
    Map<String, T> unique<T>(String table, String id, T Function(Json) parse) {
      final out = <String, T>{};
      for (final row in records(root, table)) {
        final key = stableId(row[id]);
        requireData(!out.containsKey(key), 'Duplicate $table ID $key');
        out[key] = parse(row);
      }
      return Map.unmodifiable(out);
    }

    final rights = unique('rights', 'rightsId', (j) => j);
    for (final row in rights.values) {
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
      for (final field in [
        'modificationsAllowed',
        'commercialUse',
        'redistribution',
      ]) {
        requireData(row[field] is bool, 'Missing rights permission $field');
      }
      for (final field in ['modelRelease', 'propertyRelease']) {
        requireData(
          {'notApplicable', 'verified', 'missing'}.contains(row[field]),
          'Invalid release status',
        );
      }
      requireData(
        {'pending', 'approved', 'rejected'}.contains(row['reviewStatus']),
        'Invalid rights review',
      );
      if (row['reviewStatus'] == 'approved') {
        requireData(
          row['commercialUse'] == true &&
              row['redistribution'] == true &&
              row['modelRelease'] != 'missing' &&
              row['propertyRelease'] != 'missing',
          'Contradictory rights approval',
        );
        requiredText(row['reviewerId'], 'rights reviewer');
        nonnegative(row['reviewedAt'], 'reviewedAt');
      }
    }
    // Catalog packs may never import someone else's profile or progress.
    for (final key in [
      'profiles',
      'progress',
      'events',
      'migrations',
      'savedSenses',
    ]) {
      if (root.containsKey(key)) {
        requireData(
          records(root, key).isEmpty,
          'Private data in content catalog',
        );
      }
    }
    final categories = unique('categories', 'categoryId', (j) => j);
    final concepts = unique('concepts', 'conceptId', Concept.fromJson);
    final senses = unique('senses', 'senseId', Sense.fromJson);
    final lexemes = unique('lexemes', 'lexemeId', Lexeme.fromJson);
    final courses = unique('courses', 'courseId', Course.fromJson);
    final lessons = unique('lessons', 'lessonId', (j) => j);
    final media = unique('media', 'assetId', (j) => j);
    final scenes = unique('scenes', 'sceneId', (j) => j);
    final packs = <String, Json>{};
    for (final p in records(root, 'packs')) {
      final manifest = PackManifest.parse(p);
      final key = '${manifest.id}@${manifest.version}';
      requireData(!packs.containsKey(key), 'Duplicate pack version');
      packs[key] = p;
      for (final id in manifest.rightsIds) {
        requireData(rights.containsKey(id), 'Unknown pack rights');
      }
    }
    void right(Object? id) =>
        requireData(rights.containsKey(id), 'Unknown rights record');
    void graph(Map<String, Json> rows, List<String> Function(Json) parents) {
      final visiting = <String>{}, done = <String>{};
      void visit(String id) {
        if (done.contains(id)) {
          return;
        }
        requireData(rows.containsKey(id), 'Unknown relationship $id');
        requireData(visiting.add(id), 'Cycle at $id');
        for (final p in parents(rows[id]!)) {
          visit(p);
        }
        visiting.remove(id);
        done.add(id);
      }

      for (final id in rows.keys) {
        visit(id);
      }
    }

    graph(
      packs,
      (j) =>
          PackManifest.parse(j).dependencies.entries
              .map((e) => '${e.key}@${e.value}')
              .toList(),
    );
    graph(
      categories,
      (j) => j['parentId'] == null ? [] : [stableId(j['parentId'])],
    );
    for (final c in categories.values) {
      right(c['rightsId']);
      requiredText(c['titleKey'], 'category title');
      nonnegative(c['order'], 'category order');
    }
    final legacy = <String, String>{};
    for (final c in concepts.values) {
      requireData(categories.containsKey(c.categoryId), 'Unknown category');
      right(c.rightsId);
    }
    for (final s in senses.values) {
      final c = concepts[s.conceptId];
      requireData(c != null, 'Unknown concept');
      right(s.rightsId);
      for (final id in s.legacyIds) {
        requireData(
          c!.legacyIds.contains(id),
          'Legacy ID absent from parent concept',
        );
        requireData(!legacy.containsKey(id), 'Ambiguous legacy ID $id');
        legacy[id] = s.id;
      }
    }
    final conceptOwners = <String, String>{};
    for (final c in concepts.values) {
      for (final id in c.legacyIds) {
        requireData(
          !conceptOwners.containsKey(id),
          'Ambiguous legacy concept $id',
        );
        conceptOwners[id] = c.id;
      }
    }
    final lexemeLocalesBySense = <String, Set<String>>{};
    for (final l in lexemes.values) {
      requireData(senses.containsKey(l.senseId), 'Unknown lexeme sense');
      right(l.rightsId);
      (lexemeLocalesBySense[l.senseId] ??= <String>{}).add(l.locale);
    }
    for (final m in media.values) {
      right(m['rightsId']);
      requireData(
        {
          'photo',
          'illustration',
          'sequence',
          'scene',
          'audio',
        }.contains(m['type']),
        'Invalid media type',
      );
      requireData(
        m['senseId'] != null || m['type'] == 'scene',
        'Missing media sense',
      );
      requiredText(m['altTextKey'], 'alt text');
      for (final field in ['acquired', 'mapped']) {
        requireData(m[field] is bool, 'Invalid media status');
      }
      for (final field in ['visualReview', 'rightsReview', 'gradedReview']) {
        requireData(
          {'pending', 'approved', 'rejected'}.contains(m[field]),
          'Invalid media review',
        );
      }
      final capabilities = stringList(
        m['gradedCapabilities'],
        'graded capabilities',
      );
      if (m['gradedReview'] == 'approved') {
        requireData(
          m['acquired'] == true &&
              m['mapped'] == true &&
              m['visualReview'] == 'approved' &&
              m['rightsReview'] == 'approved' &&
              rights[m['rightsId']]?['reviewStatus'] == 'approved' &&
              capabilities.isNotEmpty,
          'Ungrounded graded approval',
        );
        requiredText(m['reviewerId'], 'media reviewer');
        nonnegative(m['reviewedAt'], 'reviewedAt');
      } else {
        requireData(
          capabilities.isEmpty,
          'Ungraded asset declares graded capabilities',
        );
      }
      requireData(
        m['senseId'] == null || senses.containsKey(m['senseId']),
        'Unknown media sense',
      );
      requireData(
        nonnegative(m['revision'], 'revision') > 0,
        'Invalid media revision',
      );
      requireData(records(m, 'variants').isNotEmpty, 'Missing media variant');
      if (m['locale'] != null) {
        localeTag(m['locale']);
      }
      for (final v in records(m, 'variants')) {
        requireData(
          nonnegative(v['width'], 'width') > 0 &&
              nonnegative(v['height'], 'height') > 0,
          'Invalid dimensions',
        );
        requireData(
          RegExp(r'^[0-9a-f]{64}$').hasMatch(requiredText(v['sha256'], 'hash')),
          'Invalid asset hash',
        );
        requireData(nonnegative(v['bytes'], 'bytes') > 0, 'Empty media');
        safePackPath(v['path']);
      }
    }
    for (final scene in scenes.values) {
      final asset = media[scene['assetId']];
      requireData(
        asset != null &&
            asset['type'] == 'scene' &&
            asset['revision'] == scene['imageRevision'],
        'Stale or unknown scene image',
      );
      nonnegative(scene['pageIndex'], 'pageIndex');
      final order = <int>{};
      for (final h in records(scene, 'hotspots')) {
        requireData(senses.containsKey(h['senseId']), 'Unknown hotspot sense');
        requireData(
          order.add(nonnegative(h['order'], 'order')),
          'Duplicate hotspot order',
        );
        final p = h['polygon'];
        requireData(p is List && p.length >= 3, 'Invalid polygon');
        for (final xy in p as List) {
          requireData(
            xy is List &&
                xy.length == 2 &&
                xy.every((n) => n is num && n.isFinite && n >= 0 && n <= 1),
            'Invalid polygon coordinates',
          );
        }
        double area = 0;
        for (var i = 0; i < p.length; i++) {
          final a = p[i] as List, b = p[(i + 1) % p.length] as List;
          area += (a[0] as num) * (b[1] as num) - (b[0] as num) * (a[1] as num);
        }
        requireData(area.abs() > 0.0000001, 'Degenerate polygon');
        requireData(
          {'reject', 'explicitPriority'}.contains(h['overlapRule']),
          'Unknown overlap rule',
        );
        requiredText(h['accessibleLabelKey'], 'accessibleLabelKey');
      }
    }
    graph(lessons, (j) => stringList(j['prerequisites'], 'prerequisites'));
    for (final c in courses.values) {
      for (final p in c.packVersions) {
        requireData(
          packs.containsKey("${p['packId']}@${p['version']}"),
          'Unknown course pack',
        );
      }
      for (final id in c.lessonIds) {
        requireData(
          lessons[id]?['courseId'] == c.id,
          'Unknown or cross-course lesson',
        );
      }
    }
    for (final l in lessons.values) {
      final c = courses[l['courseId']];
      requireData(
        c != null && c.lessonIds.contains(l['lessonId']),
        'Orphan lesson',
      );
      requireData(
        stringList(l['objectives'], 'objectives').isNotEmpty,
        'Missing lesson objectives',
      );
      stringList(l['capabilities'], 'capabilities');
      final ids = stringList(l['orderedSenseIds'], 'orderedSenseIds');
      requireData(ids.isNotEmpty, 'Empty lesson');
      for (final id in ids) {
        requireData(senses.containsKey(id), 'Unknown lesson sense');
        for (final locale in [c!.sourceLocale, c.targetLocale]) {
          requireData(
            lexemeLocalesBySense[id]?.contains(locale) ?? false,
            'Missing course lexeme',
          );
        }
      }
      for (final id in stringList(l['prerequisites'], 'prerequisites')) {
        requireData(
          lessons[id]?['courseId'] == c!.id,
          'Cross-course prerequisite',
        );
      }
    }
    return Catalog._(
      root,
      concepts,
      senses,
      lexemes,
      courses,
      Map.unmodifiable(legacy),
    );
  }
}

