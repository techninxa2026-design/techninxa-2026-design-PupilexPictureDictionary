import 'models.dart';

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
      final id = stableId(p['packId']),
          version = requiredText(p['version'], 'version');
      requireData(!packs.containsKey('$id@$version'), 'Duplicate pack version');
      packs['$id@$version'] = p;
      localeTag(p['locale']);
      for (final id in stringList(p['licenseRightsIds'], 'licenseRightsIds')) {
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
      categories,
      (j) => j['parentId'] == null ? [] : [stableId(j['parentId'])],
    );
    for (final c in categories.values) {
      right(c['rightsId']);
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
    for (final l in lexemes.values) {
      requireData(senses.containsKey(l.senseId), 'Unknown lexeme sense');
      right(l.rightsId);
    }
    for (final m in media.values) {
      right(m['rightsId']);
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
        nonnegative(v['bytes'], 'bytes');
        requiredText(v['path'], 'path');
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
      final ids = stringList(l['orderedSenseIds'], 'orderedSenseIds');
      requireData(ids.isNotEmpty, 'Empty lesson');
      for (final id in ids) {
        requireData(senses.containsKey(id), 'Unknown lesson sense');
        for (final locale in [c!.sourceLocale, c.targetLocale]) {
          requireData(
            lexemes.values.any((x) => x.senseId == id && x.locale == locale),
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
