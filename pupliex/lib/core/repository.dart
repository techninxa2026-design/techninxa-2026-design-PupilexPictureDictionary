import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import 'models.dart';

String normalizedText(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll('’', "'")
    .replaceAll(RegExp(r'\s+'), ' ');

class Repository {
  final List<Unit> units;
  final List<Topic> topics;
  final List<Word> allWords;
  final Map<String, Topic> _topicById;
  final Map<String, Word> _wordById;
  final Map<String, Unit> _unitById;
  final Set<String> imageAssets;
  Repository._(
    this.units,
    this.topics,
    this.allWords,
    this._topicById,
    this._wordById,
    this._unitById,
    this.imageAssets,
  );

  static Future<Repository> load({AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    final raw = await assets.loadString('assets/data/pupilex.json');
    return Repository.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  factory Repository.fromJson(Map<String, dynamic> j) {
    final units = List<Unit>.unmodifiable(
      (j['units'] as List).map((e) => Unit.fromJson(e as Map<String, dynamic>)),
    );
    final topics = List<Topic>.unmodifiable(
      (j['topics'] as List).map(
        (e) => Topic.fromJson(e as Map<String, dynamic>),
      ),
    );
    final us = <String, Unit>{}, ts = <String, Topic>{}, ws = <String, Word>{};
    final assets = <String>{}, membership = <String>{};
    if (units.isEmpty || topics.isEmpty) {
      throw const FormatException('Dictionary is empty');
    }
    for (final u in units) {
      if (us.containsKey(u.id)) {
        throw FormatException('Duplicate unit: ${u.id}');
      }
      us[u.id] = u;
    }
    for (final t in topics) {
      if (ts.containsKey(t.id) || !us.containsKey(t.unitId)) {
        throw FormatException('Invalid topic relation: ${t.id}');
      }
      ts[t.id] = t;
      for (final p in t.pages) {
        assets.add(p.asset);
      }
      for (final w in t.words) {
        if (ws.containsKey(w.id)) {
          throw FormatException('Duplicate word: ${w.id}');
        }
        ws[w.id] = w;
      }
    }
    for (final u in units) {
      for (final id in u.topicIds) {
        if (ts[id]?.unitId != u.id || !membership.add(id)) {
          throw FormatException('Invalid unit membership: $id');
        }
      }
    }
    if (membership.length != topics.length || ws.isEmpty) {
      throw const FormatException('Unlinked topic or missing vocabulary');
    }
    return Repository._(
      units,
      topics,
      List.unmodifiable(ws.values),
      Map.unmodifiable(ts),
      Map.unmodifiable(ws),
      Map.unmodifiable(us),
      Set.unmodifiable(assets),
    );
  }
  int get wordCount => allWords.length;
  Topic topic(String id) =>
      _topicById[id] ?? (throw ArgumentError.value(id, 'topicId'));
  Topic? topicOrNull(String? id) => _topicById[id];
  Word? word(String id) => _wordById[id];
  Unit unit(String id) =>
      _unitById[id] ?? (throw ArgumentError.value(id, 'unitId'));
  Topic topicOfWord(Word w) => topic(w.topicId);
  Unit unitOfTopic(Topic t) => unit(t.unitId);
  List<Topic> topicsOf(Unit u) => u.topicIds.map(topic).toList();
  List<Topic> get learnableTopics =>
      topics.where((t) => t.words.isNotEmpty).toList();
  List<Word> search(String query, {int limit = 100}) {
    final q = normalizedText(query);
    if (q.isEmpty || limit <= 0) return [];
    return allWords
        .where((w) => normalizedText(w.text).contains(q))
        .take(limit)
        .toList();
  }

  List<Word> distractors(
    Word w,
    int n,
    Random rnd, {
    bool needPic = false,
    bool spellOnly = false,
  }) {
    if (n <= 0) return [];
    final t = topicOfWord(w),
        seen = <String>{normalizedText(w.text)},
        pool = <Word>[];
    void addFrom(Iterable<Word> src) {
      final candidates =
          src
              .where(
                (c) =>
                    c.id != w.id &&
                    !c.isPhrase &&
                    c.isAction == w.isAction &&
                    (!needPic || c.hasPic) &&
                    (!spellOnly || c.spellable),
              )
              .toList()
            ..shuffle(rnd);
      for (final c in candidates) {
        if (seen.add(normalizedText(c.text))) pool.add(c);
        if (pool.length >= n) return;
      }
    }

    addFrom(t.words);
    if (pool.length < n) {
      addFrom(topicsOf(unitOfTopic(t)).expand((x) => x.words));
    }
    if (pool.length < n) addFrom(allWords);
    return pool.take(n).toList();
  }
}
