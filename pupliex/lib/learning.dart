import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog.dart';

String normalize(String s) =>
    s.toLowerCase().trim().replaceAll('’', "'").replaceAll(RegExp(r'\s+'), ' ');
DateTime nextReview(DateTime now, int level, bool correct) => now.add(
  correct
      ? Duration(days: [1, 3, 7, 14, 30][level.clamp(0, 4).toInt()])
      : const Duration(minutes: 10),
);

class Learning extends ChangeNotifier {
  final SharedPreferences prefs;
  Learning(this.prefs);
  Map<String, dynamic> records = {};
  Set<String> saved = {};
  Map<String, List<String>> additions = {};
  Map<String, List<double>> pictureRects = {};
  String? pdfPath;
  int xp = 0;
  int _todayXp = 0, _streak = 0;
  String? _lastDay;
  String day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  int get todayXp => _lastDay == day(DateTime.now()) ? _todayXp : 0;
  int get streak {
    final n = DateTime.now();
    final yesterday = DateTime(n.year, n.month, n.day - 1);
    return _lastDay == day(n) || _lastDay == day(yesterday) ? _streak : 0;
  }

  List<Word> get categoryWords {
    final groups = <String, Set<String>>{};
    final words = all;
    for (final w in words) {
      (groups[normalize(w.text)] ??= {}).add(unitFor(w));
    }
    return words.where((w) => groups[normalize(w.text)]!.length == 1).toList();
  }

  bool dark = false;
  void load() {
    try {
      records = Map<String, dynamic>.from(
        jsonDecode(prefs.getString('records') ?? '{}') as Map,
      );
      saved = (prefs.getStringList('saved') ?? []).toSet();
      final raw = jsonDecode(prefs.getString('additions') ?? '{}') as Map;
      additions = raw.map(
        (k, v) => MapEntry(k.toString(), List<String>.from(v as List)),
      );
    } catch (_) {
      records = {};
      additions = {};
      saved = {};
    }
    try {
      final raw = jsonDecode(prefs.getString('pictureRects') ?? '{}') as Map;
      pictureRects = raw.map(
        (k, v) => MapEntry(
          k.toString(),
          (v as List).map((n) => (n as num).toDouble()).toList(),
        ),
      );
    } catch (_) {
      pictureRects = {};
    }
    xp = prefs.getInt('xp') ?? 0;
    _todayXp = prefs.getInt('todayXp') ?? 0;
    _streak = prefs.getInt('streak') ?? 0;
    _lastDay = prefs.getString('lastDay');
    dark = prefs.getBool('dark') ?? false;
    pdfPath = prefs.getString('pdf');
  }

  List<Word> words(Lesson l) => [
    ...l.words,
    ...?additions[l.page.toString()],
  ].map((w) => Word(l.page, w)).toList();
  List<Word> get all => [for (final l in lessons) ...words(l)];
  int level(Word w) => (records[w.id]?['level'] as int?) ?? 0;
  bool due(Word w) =>
      records.containsKey(w.id) &&
      !(DateTime.tryParse(records[w.id]['due'] as String? ?? '') ??
              DateTime(2000))
          .isAfter(DateTime.now());
  List<Word> get review => all.where(due).toList();
  int get mastered => all.where((w) => level(w) >= 4).length;
  int get studied => all.where((w) => records.containsKey(w.id)).length;
  Future<void> answer(Word w, bool correct) async {
    final old = level(w);
    final n = correct ? min(5, old + 1) : max(0, old - 1);
    records[w.id] = {
      'level': n,
      'due': nextReview(
        DateTime.now(),
        correct ? max(0, n - 1) : 0,
        correct,
      ).toIso8601String(),
    };
    final now = DateTime.now(), today = day(DateTime.now());
    if (_lastDay != today) {
      final yesterday = day(DateTime(now.year, now.month, now.day - 1));
      _streak = _lastDay == yesterday ? _streak + 1 : 1;
      _todayXp = 0;
      _lastDay = today;
    }
    if (correct) {
      xp += 10;
      _todayXp += 10;
    }
    notifyListeners();
    await prefs.setString('records', jsonEncode(records));
    await prefs.setInt('xp', xp);
    await prefs.setInt('todayXp', _todayXp);
    await prefs.setInt('streak', _streak);
    await prefs.setString('lastDay', today);
  }

  Future<void> toggle(Word w) async {
    if (!saved.add(w.id)) saved.remove(w.id);
    notifyListeners();
    await prefs.setStringList('saved', saved.toList());
  }

  Future<void> add(Lesson l, String value) async {
    final s = value.trim();
    if (s.isEmpty || words(l).any((w) => normalize(w.text) == normalize(s))) {
      return;
    }
    (additions[l.page.toString()] ??= []).add(s);
    notifyListeners();
    await prefs.setString('additions', jsonEncode(additions));
  }

  Future<void> linkPicture(Word w, List<double> bounds) async {
    if (bounds.length != 4 ||
        bounds.any((v) => !v.isFinite || v < 0 || v > 1) ||
        bounds[2] - bounds[0] < .01 ||
        bounds[3] - bounds[1] < .01) {
      return;
    }
    pictureRects[w.id] = List.of(bounds);
    notifyListeners();
    await prefs.setString('pictureRects', jsonEncode(pictureRects));
  }

  Future<void> source(String path) async {
    pdfPath = path;
    notifyListeners();
    await prefs.setString('pdf', path);
  }

  Future<void> theme(bool value) async {
    dark = value;
    notifyListeners();
    await prefs.setBool('dark', value);
  }
}

List<Word> sessionWords(List<Word> input, {int limit = 10, Random? random}) =>
    (input.toList()..shuffle(random)).take(limit).toList();
List<String> options(Word target, List<Word> pool, {Random? random}) {
  final r = random ?? Random();
  final seen = {normalize(target.text)};
  final others =
      pool.map((w) => w.text).where((s) => seen.add(normalize(s))).toList()
        ..shuffle(r);
  return ([target.text, ...others.take(3)]..shuffle(r));
}

final _unitByPage = {for (final lesson in lessons) lesson.page: lesson.unit};
String unitFor(Word w) => _unitByPage[w.page]!;
List<String> categoryOptions(Word w, {Random? random}) {
  final r = random ?? Random(), unit = unitFor(w);
  final other = units.where((u) => u != unit).toList()..shuffle(r);
  return [unit, ...other.take(3)]..shuffle(r);
}
