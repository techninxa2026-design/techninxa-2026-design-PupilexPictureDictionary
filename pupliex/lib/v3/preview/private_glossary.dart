import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/models.dart';
import '../../core/repository.dart';
import '../data/models.dart';
import '../multilingual/language_rules.dart';
import 'private_scenes.dart';
import 'edition.dart';

/// A private discovery aid. Deliberately has no grading or course interface.
typedef DraftMeaning = ({String bn, String es});
typedef _Indexed = ({String en, String bn, String es});

final class PrivateGlossary {
  static const path = 'assets/generated_words/private-glosses.json';
  final Map<String, DraftMeaning> _words;
  final Map<String, _Indexed> _index;
  final Set<String> _unclear;

  PrivateGlossary._(this._words, this._index, this._unclear);
  int get count => _words.length;
  int get unclearCount => _unclear.length;
  DraftMeaning? meaning(String id) => _words[id];
  bool unresolved(String id) => _unclear.contains(id);

  static Future<PrivateGlossary> open(
    Repository repo,
    AssetBundle bundle,
  ) async {
    requireData(studyPreviewAllowed, 'Private study only');
    Future<Uint8List> bytes(String key, int limit) async {
      final data = await bundle.load(key);
      requireData(data.lengthInBytes <= limit, 'Oversized preview input');
      return Uint8List.sublistView(data);
    }

    final catalog = jsonMap(
      jsonDecode(utf8.decode(await bytes(PrivateScenes.index, 4194304))),
    );
    final raw = await bytes(path, 2097152);
    final source = await bytes('assets/data/pupilex.json', 8388608);
    final sourceHash = sha256.convert(source).toString();
    requireData(
      catalog['mode'] == 'development-preview' &&
          catalog['gradedEligibility'] == false &&
          catalog['sourceSha256'] == sourceHash &&
          catalog['glossarySha256'] == sha256.convert(raw).toString(),
      'Glossary revision mismatch',
    );
    return compute(_decode, (repo.allWords, raw, sourceHash));
  }

  static PrivateGlossary _decode((List<Word>, Uint8List, String) args) {
    final (words, raw, sourceHash) = args;
    final data = jsonMap(jsonDecode(utf8.decode(raw)));
    requireData(
      studyPreviewAllowed &&
          data['schemaVersion'] == 1 &&
          data['sourceSha256'] == sourceHash &&
          data['status'] == 'pending-language-and-rights-review' &&
          data['gradedEligibility'] == false &&
          data['releaseEligible'] == false,
      'Unexpected glossary origin',
    );
    final meanings = <String, DraftMeaning>{};
    final unclear = <String>{};
    final index = <String, _Indexed>{};
    final remaining = {for (final w in words) w.id: w};
    final bengali = RegExp(r'[\u0980-\u09ff]');
    final spanish = RegExp('[a-záéíóúüñ]', caseSensitive: false);
    final controls = RegExp(r'[\x00-\x1f\x7f\u202a-\u202e\u2066-\u2069]');
    for (final row in records(data, 'entries')) {
      final id = stableId(row['id']);
      final w = remaining.remove(id);
      requireData(w != null, 'Unknown or repeated word');
      final fingerprint = sha256
          .convert(
            utf8.encode(
              jsonEncode([id, w!.sourceText, w.kind, w.topicId, w.page]),
            ),
          )
          .toString();
      requireData(row['identity'] == fingerprint, 'Stale word identity');
      final en = normalizedText(w.text);
      if (row['status'] == 'source-unclear') {
        requireData(row.length == 3, 'Unresolved meanings must be withheld');
        unclear.add(id);
        index[id] = (en: en, bn: '', es: '');
        continue;
      }
      final bn = requiredText(row['bn'], 'bn'),
          es = requiredText(row['es'], 'es');
      requireData(
        row['status'] == 'pending' &&
            row.length == 5 &&
            bn.length <= 256 &&
            es.length <= 256 &&
            bengali.hasMatch(bn) &&
            spanish.hasMatch(es) &&
            !bengali.hasMatch(es) &&
            !controls.hasMatch(bn + es),
        'Invalid translation draft',
      );
      meanings[id] = (bn: bn, es: es);
      index[id] = (en: en, bn: searchKey(bn, 'bn'), es: searchKey(es, 'es'));
    }
    requireData(
      remaining.isEmpty && index.length == words.length,
      'Incomplete draft vocabulary',
    );
    return PrivateGlossary._(meanings, index, unclear);
  }

  /// Fold each query just once. Preserve the source order within each group.
  List<Word> search(Iterable<Word> pool, String query) {
    final en = normalizedText(query);
    if (en.isEmpty) return pool.toList();
    final bn = searchKey(query, 'bn'), es = searchKey(query, 'es');
    final exact = <Word>[], prefix = <Word>[], other = <Word>[];
    int rank(String value, String q) {
      if (q.isEmpty) return 3;
      if (value == q) return 0;
      if (value.startsWith(q)) return 1;
      return value.contains(q) ? 2 : 3;
    }

    for (final w in pool) {
      final r = _index[w.id];
      if (r == null) continue;
      var best = rank(r.en, en);
      if (best > 0) {
        final b = rank(r.bn, bn), s = rank(r.es, es);
        if (b < best) best = b;
        if (s < best) best = s;
      }
      if (best == 0) {
        exact.add(w);
      } else if (best == 1) {
        prefix.add(w);
      } else if (best == 2) {
        other.add(w);
      }
    }
    return exact
      ..addAll(prefix)
      ..addAll(other);
  }
}
