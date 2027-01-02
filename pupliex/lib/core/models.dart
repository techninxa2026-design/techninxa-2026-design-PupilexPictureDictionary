import 'package:material_ui/material_ui.dart';

import 'vocabulary_editorial.dart';

/// Stable, immutable vocabulary identity from the extracted dataset.
class Word {
  final String id, label, text, kind, topicId;
  /// Identity for the source raster manifest only. UI and grading use [text].
  final String sourceText;
  final int page;
  final double? hx, hy;
  const Word({
    required this.id,
    required this.label,
    required this.text,
    required this.kind,
    required this.page,
    required this.topicId,
    this.hx,
    this.hy,
    String? sourceText,
  }) : sourceText = sourceText ?? text;

  factory Word.fromJson(Map<String, dynamic> j, {required String topicId}) {
    final w = Word(
      id: j['id'] as String,
      label: j['label'].toString(),
      sourceText: j['text'] as String,
      text: correctedSourceText(j['id'] as String, j['text'] as String),
      kind: j['kind'] as String,
      page: j['page'] as int,
      topicId: topicId,
      hx: (j['hx'] as num?)?.toDouble(),
      hy: (j['hy'] as num?)?.toDouble(),
    );
    if (w.id.trim().isEmpty ||
        w.text.trim().isEmpty ||
        !const {'word', 'action', 'phrase'}.contains(w.kind) ||
        w.page < 0 ||
        (w.hx == null) != (w.hy == null) ||
        (w.hx != null &&
            (!w.hx!.isFinite ||
                !w.hy!.isFinite ||
                w.hx! < 0 ||
                w.hx! > 1 ||
                w.hy! < 0 ||
                w.hy! > 1))) {
      throw FormatException('Invalid vocabulary entry: ${w.id}');
    }
    return w;
  }

  /// A located picture is not necessarily an editorially verified crop.
  bool get hasPic => hx != null && hy != null;
  bool get isAction => kind == 'action';
  bool get isPhrase => kind == 'phrase';
  String get letters => text.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
  bool get spellable =>
      kind == 'word' && RegExp(r'^[a-zA-Z]{3,13}$').hasMatch(text.trim());
  String get speech => text.replaceAll('/', ' or ');
  String get display =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

class TopicPage {
  final String image;
  final int w, h, book;
  const TopicPage({
    required this.image,
    required this.w,
    required this.h,
    required this.book,
  });
  String get asset => 'assets/art/$image';
  double get aspect => w / h;
  factory TopicPage.fromJson(Map<String, dynamic> j) {
    final p = TopicPage(
      image: j['image'] as String,
      w: j['w'] as int,
      h: j['h'] as int,
      book: j['book'] as int,
    );
    if (!RegExp(r'^p[0-9]+\.webp$').hasMatch(p.image) ||
        p.w <= 0 ||
        p.h <= 0 ||
        p.book <= 0) {
      throw FormatException('Invalid illustration: ${p.image}');
    }
    return p;
  }
}

class Topic {
  final String id, unitId, title, emoji;
  final List<TopicPage> pages;
  final List<Word> words;
  Topic({
    required this.id,
    required this.unitId,
    required this.title,
    required this.emoji,
    required List<TopicPage> pages,
    required List<Word> words,
  }) : pages = List.unmodifiable(pages),
       words = List.unmodifiable(words);
  factory Topic.fromJson(Map<String, dynamic> j) {
    final id = j['id'] as String;
    final t = Topic(
      id: id,
      unitId: j['unit'] as String,
      title: j['title'] as String,
      emoji: j['emoji'] as String,
      pages: (j['pages'] as List)
          .map((e) => TopicPage.fromJson(e as Map<String, dynamic>))
          .toList(),
      words: (j['words'] as List)
          .map((e) => Word.fromJson(e as Map<String, dynamic>, topicId: id))
          .toList(),
    );
    if (id.isEmpty ||
        t.unitId.isEmpty ||
        t.title.trim().isEmpty ||
        t.pages.isEmpty ||
        t.words.any((w) => w.page >= t.pages.length)) {
      throw FormatException('Invalid topic: $id');
    }
    return t;
  }
  List<Word> get pictured => words.where((w) => w.hasPic).toList();
  List<Word> wordsOnPage(int p) => words.where((w) => w.page == p).toList();
}

class Unit {
  final String id, title, emoji;
  final Color color;
  final List<String> topicIds;
  Unit({
    required this.id,
    required this.title,
    required this.emoji,
    required this.color,
    required List<String> topicIds,
  }) : topicIds = List.unmodifiable(topicIds);
  factory Unit.fromJson(Map<String, dynamic> j) {
    final hex = j['color'] as String;
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) {
      throw FormatException('Invalid unit color: $hex');
    }
    final u = Unit(
      id: j['id'] as String,
      title: j['title'] as String,
      emoji: j['emoji'] as String,
      color: Color(int.parse('FF$hex', radix: 16)),
      topicIds: List<String>.from(j['topics'] as List),
    );
    if (u.id.isEmpty ||
        u.title.trim().isEmpty ||
        u.topicIds.isEmpty ||
        u.topicIds.toSet().length != u.topicIds.length) {
      throw FormatException('Invalid unit: ${u.id}');
    }
    return u;
  }
}
