import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Owner-local, ungraded practice history for a single language direction.
/// Never store text entered by a learner, translations or speech transcripts.
class StudyHistory {
  StudyHistory(this._prefs, String course, this._changed)
    : _key = 'pupilex.v3.draftHistory.$course' {
    _restore();
  }

  final SharedPreferences _prefs;
  final String _key;
  final void Function() _changed;
  final _words = <String, String>{};
  final _rounds = <String, Map<String, dynamic>>{};
  final _days = <String, int>{};
  String? _challengeDay;
  Future<void> _pending = Future.value();

  bool practiced(String id) => _words.containsKey(id);
  int countOn(String day) => _days[day] ?? 0;
  int get count => _words.length;
  bool completedDaily(String day) => _challengeDay == day;
  String? get currentLesson => _rounds.keys
      .where((key) => key.startsWith('lesson.'))
      .lastOrNull
      ?.substring('lesson.'.length);

  Map<String, dynamic>? round(String key) => _rounds[key];

  Map<String, dynamic> snapshot() => {
    'version': 1,
    'words': _words,
    'days': _days,
    'rounds': _rounds,
    'daily': _challengeDay,
  };

  void _restore() {
    _words.clear();
    _rounds.clear();
    _days.clear();
    _challengeDay = null;
    try {
      final raw = _prefs.get(_key);
      if (raw is! String || raw.length > 2000000) return;
      final data = jsonDecode(raw);
      if (data is! Map || data['version'] != 1) return;
      final words = Map<String, String>.from(data['words'] as Map);
      final days = Map<String, int>.from(data['days'] as Map);
      final rounds = Map<String, Map<String, dynamic>>.from(
        data['rounds'] as Map,
      );
      if (words.length > 10000 || rounds.length > 250 || days.length > 50000) {
        return;
      }
      _challengeDay = data['daily'] as String?;
      _words.addAll(words);
      _days.addAll(days);
      _rounds.addAll(rounds);
    } catch (_) {
      // A malformed practice snapshot cannot affect other courses.
    }
  }

  /// Serialize rating, route return and reset. Only publish successful saves.
  Future<bool> _write(void Function() apply) {
    final next = _pending.then((_) async {
      final previous = jsonEncode(snapshot());
      apply();
      try {
        if (!await _prefs.setString(_key, jsonEncode(snapshot()))) {
          throw StateError('Practice save failed');
        }
      } catch (_) {
        try {
          await _prefs.reload();
        } catch (_) {}
        _restoreFromPrevious(previous);
        return false;
      }
      _changed();
      return true;
    });
    _pending = next.then<void>((_) {});
    return next;
  }

  void _restoreFromPrevious(String previous) {
    final data = jsonDecode(previous) as Map;
    _words
      ..clear()
      ..addAll(Map<String, String>.from(data['words'] as Map));
    _days
      ..clear()
      ..addAll(Map<String, int>.from(data['days'] as Map));
    _rounds
      ..clear()
      ..addAll(Map<String, Map<String, dynamic>>.from(data['rounds'] as Map));
    _challengeDay = data['daily'] as String?;
  }

  Future<bool> save({
    String? key,
    Map<String, dynamic>? checkpoint,
    String? completedDaily,
    String? day,
    String? word,
  }) => _write(() {
    if (key != null) {
      _rounds.remove(key);
      if (checkpoint != null) _rounds[key] = checkpoint;
      // Custom saved/weak scopes may change frequently. Retain every
      // dictionary topic while bounding the custom practice cache.
      final custom = _rounds.keys.where((k) => !k.startsWith('lesson.'));
      if (custom.length > 40) _rounds.remove(custom.first);
    }
    if (word != null && day != null && _words[word] != day) {
      _words[word] = day;
      _days[day] = countOn(day) + 1;
    }
    if (completedDaily != null) _challengeDay = completedDaily;
  });

  Future<bool> clear() => _write(() {
    _words.clear();
    _rounds.clear();
    _days.clear();
    _challengeDay = null;
  });
}
