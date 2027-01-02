import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'study_history.dart';
import 'repository.dart';

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class WordProgress {
  int box, correct, wrong, seen, dueAt, lastAt;
  bool starred;
  WordProgress({
    this.box = 0,
    this.correct = 0,
    this.wrong = 0,
    this.seen = 0,
    this.dueAt = 0,
    this.lastAt = 0,
    this.starred = false,
  });
  bool get mastered => box >= 4;
  bool get isNew => seen == 0;
  Map<String, dynamic> toJson() => {
    'b': box,
    'c': correct,
    'w': wrong,
    's': seen,
    'd': dueAt,
    'l': lastAt,
    'st': starred ? 1 : 0,
  };
  factory WordProgress.fromJson(Map<String, dynamic> j) => WordProgress(
    box: ((j['b'] ?? 0) as int).clamp(0, 5).toInt(),
    correct: (j['c'] ?? 0) as int,
    wrong: (j['w'] ?? 0) as int,
    seen: (j['s'] ?? 0) as int,
    dueAt: (j['d'] ?? 0) as int,
    lastAt: (j['l'] ?? 0) as int,
    starred: j['st'] == 1,
  );
}

class BadgeDef {
  final String id, emoji, title, desc;
  const BadgeDef(this.id, this.emoji, this.title, this.desc);
}

const badgeDefs = [
  BadgeDef('first_steps', '🌱', 'First Steps', 'Finish your first session'),
  BadgeDef('bookworm', '📚', 'Bookworm', 'Practice 50 distinct words'),
  BadgeDef('explorer', '🧭', 'Explorer', 'Practice words in 10 topics'),
  BadgeDef('eagle_eye', '👁️', 'Eagle Eye', 'Answer 50 picture questions'),
  BadgeDef(
    'good_listener',
    '🎧',
    'Good Listener',
    'Answer 50 listening questions',
  ),
  BadgeDef(
    'spelling_bee',
    '✍️',
    'Spelling Bee',
    'Answer 50 spelling questions',
  ),
  BadgeDef(
    'confident_voice',
    '🗣️',
    'Confident Voice',
    'Pass 25 spoken-word checks',
  ),
  BadgeDef('memory_master', '🧠', 'Memory Master', 'Win 10 matching games'),
  BadgeDef(
    'lightning_fast',
    '⚡',
    'Lightning Fast',
    'Complete a perfect timed challenge',
  ),
  BadgeDef('on_fire', '🔥', 'On Fire', 'Reach a 7-day goal streak'),
  BadgeDef('unstoppable', '💎', 'Unstoppable', 'Reach a 30-day goal streak'),
  BadgeDef(
    'perfectionist',
    '🎯',
    'Perfectionist',
    'Complete 10 perfect sessions',
  ),
  BadgeDef(
    'vocabulary_legend',
    '👑',
    'Vocabulary Legend',
    'Master 1,000 entries',
  ),
];

/// A discovery bookmark is a stable ordered deck, plus the displayed word.
/// It is not a score, a lesson completion, or a reviewed-course checkpoint.
typedef GuidedDiscovery = ({List<String> wordIds, int index});

GuidedDiscovery? _decodeDiscovery(Object? raw) {
  if (raw is! Map) return null;
  final ids = raw['wordIds'];
  final index = raw['index'];
  if (ids is! List ||
      ids.isEmpty ||
      ids.length > 10 ||
      ids.any((id) => id is! String || id.isEmpty) ||
      ids.toSet().length != ids.length ||
      index is! int ||
      index < 0 ||
      index >= ids.length) {
    return null;
  }
  return (wordIds: List<String>.unmodifiable(ids), index: index);
}

/// Local learning state, scheduling and rewards. SessionRun owns first-attempt deduplication.
class ProgressStore extends ChangeNotifier {
  static const _key = 'pupilex.v1.state';
  static const _intervalsMin = [10, 1440, 4320, 10080, 20160, 43200];
  final DateTime Function() _clock;
  final Set<String> goalDays = {};
  final Set<String> activityDays = {};
  final Map<String, int> modeCorrect = {};
  int memoryWins = 0, lightningWins = 0;
  final SharedPreferences _prefs;
  final Map<String, WordProgress> _wp = {};
  final Map<String, GuidedDiscovery> _discoveries = {};
  Future<void> _pending = Future.value();
  bool onboarded = false, haptics = true, autoSpeak = true, soundEffects = true;
  String name = '', avatar = '🦊';
  int dailyGoal = 50;
  static const defaultSpeechRate = .30;
  static const maxSpeechRate = .50;
  double ttsRate = defaultSpeechRate, ttsPitch = 1;
  ThemeMode themeMode = ThemeMode.system;
  int xp = 0, bestStreak = 0, sessions = 0, perfectSessions = 0, speakPass = 0;
  String? lastActive, lastTopicId;
  final Map<String, int> xpByDay = {};
  final Set<String> badges = {}, topicsOpened = {};
  Object? saveError;
  ProgressStore._(this._prefs, this._clock);

  static Future<ProgressStore> load({DateTime Function()? clock}) async {
    final prefs = await SharedPreferences.getInstance();
    final s = ProgressStore._(prefs, clock ?? DateTime.now),
        raw = prefs.getString(_key);
    if (raw != null) {
      try {
        s._restore(jsonDecode(raw) as Map<String, dynamic>);
      } catch (e) {
        final fresh = ProgressStore._(prefs, clock ?? DateTime.now);
        fresh.saveError = e;
        await prefs.setString('$_key.recovery', raw);
        return fresh;
      }
    }
    s._refreshStreak();
    return s;
  }

  void _restore(Map<String, dynamic> j) {
    if (j['schemaVersion'] != null && j['schemaVersion'] != 1) {
      throw const FormatException('Unsupported progress schema');
    }
    final p = (j['profile'] ?? <String, dynamic>{}) as Map<String, dynamic>,
        s = (j['stats'] ?? <String, dynamic>{}) as Map<String, dynamic>;
    onboarded = (p['onboarded'] ?? false) as bool;
    name = (p['name'] ?? '') as String;
    avatar = (p['avatar'] ?? '🦊') as String;
    dailyGoal = ((p['goal'] ?? 50) as int).clamp(1, 1000).toInt();
    final savedRate = ((p['rate'] ?? defaultSpeechRate) as num).toDouble();
    // Migrate the old fast default once, while retaining custom slower rates.
    ttsRate =
        (p['speechRateVersion'] != 2 && savedRate == .45
                ? defaultSpeechRate
                : savedRate)
            .clamp(.1, maxSpeechRate)
            .toDouble();
    ttsPitch = ((p['pitch'] ?? 1.0) as num)
        .toDouble()
        .clamp(.5, 2.0)
        .toDouble();
    themeMode =
        ThemeMode.values[((p['theme'] ?? 0) as int).clamp(0, 2).toInt()];
    haptics = (p['haptics'] ?? true) as bool;
    autoSpeak = (p['auto'] ?? true) as bool;
    soundEffects = (p['sounds'] ?? true) as bool;
    xp = max(0, (s['xp'] ?? 0) as int);
    bestStreak = (s['best'] ?? 0) as int;
    lastActive = s['last'] as String?;
    sessions = (s['sessions'] ?? 0) as int;
    perfectSessions = (s['perfect'] ?? 0) as int;
    speakPass = (s['speak'] ?? 0) as int;
    lastTopicId = s['lastTopic'] as String?;
    // An invalid optional bookmark must not discard the learner's history.
    final discoveries = s['guidedDiscovery'];
    if (discoveries is Map) {
      for (final entry in discoveries.entries) {
        final topic = entry.key;
        final value = _decodeDiscovery(entry.value);
        if (topic is String && topic.isNotEmpty && value != null) {
          _discoveries[topic] = value;
        }
      }
    }
    xpByDay.addAll(Map<String, int>.from((s['byDay'] ?? {}) as Map));
    badges.addAll(List<String>.from((s['badges'] ?? []) as List));
    goalDays.addAll(List<String>.from((s['goalDays'] ?? []) as List));
    activityDays.addAll(List<String>.from((s['activityDays'] ?? []) as List));
    modeCorrect.addAll(Map<String, int>.from((s['modeCorrect'] ?? {}) as Map));
    memoryWins = (s['memoryWins'] ?? 0) as int;
    lightningWins = (s['lightningWins'] ?? 0) as int;
    if (!s.containsKey('goalDays')) {
      goalDays.addAll(
        xpByDay.entries.where((e) => e.value >= dailyGoal).map((e) => e.key),
      );
    }
    topicsOpened.addAll(List<String>.from((s['opened'] ?? []) as List));
    ((j['words'] ?? <String, dynamic>{}) as Map<String, dynamic>).forEach(
      (k, v) => _wp[k] = WordProgress.fromJson(v as Map<String, dynamic>),
    );
    // Preserve known historical activity without inventing missed dates.
    activityDays.addAll(goalDays);
    activityDays.addAll(xpByDay.entries.where((e)=>e.value>0).map((e)=>e.key));
    if(!s.containsKey('activityDays')) {
      for(final word in _wp.values) {
        if (word.seen > 0 && word.lastAt > 0 && word.lastAt <= 8640000000000000) {
          activityDays.add(dayKey(DateTime.fromMillisecondsSinceEpoch(word.lastAt)));
        }
      }
    }
  }

  Map<String, dynamic> _toJson() => {
    'schemaVersion': 1,
    'profile': {
      'onboarded': onboarded,
      'name': name,
      'avatar': avatar,
      'goal': dailyGoal,
      'rate': ttsRate,
      'speechRateVersion': 2,
      'pitch': ttsPitch,
      'theme': themeMode.index,
      'haptics': haptics,
      'auto': autoSpeak,
      'sounds': soundEffects,
    },
    'stats': {
      'xp': xp,
      'streak': streak,
      'best': bestStreak,
      'last': lastActive,
      'sessions': sessions,
      'perfect': perfectSessions,
      'speak': speakPass,
      'goalDays': goalDays.toList(),
      'activityDays': activityDays.toList(),
      'modeCorrect': modeCorrect,
      'memoryWins': memoryWins,
      'lightningWins': lightningWins,
      'lastTopic': lastTopicId,
      if (_discoveries.isNotEmpty)
        'guidedDiscovery': _discoveries.map(
          (topic, bookmark) => MapEntry(topic, {
            'wordIds': bookmark.wordIds,
            'index': bookmark.index,
          }),
        ),
      'byDay': xpByDay,
      'badges': badges.toList(),
      'opened': topicsOpened.toList(),
    },
    'words': _wp.map((k, v) => MapEntry(k, v.toJson())),
  };
  /// A detached local snapshot of English dictionary data, including settings.
  /// Exporting never changes learning progress. No cloud transfer or import.
  String exportLocalData() => const JsonEncoder.withIndent('  ').convert({
    'format': 'pupilex-english-local-data',
    'exportedAt': _clock().toUtc().toIso8601String(),
    'data': _toJson(),
  });

  void _changed() {
    final snapshot = jsonEncode(_toJson());
    _pending = _pending.then((_) async {
      try {
        if (!await _prefs.setString(_key, snapshot)) {
          throw StateError('Preference write failed');
        }
        saveError = null;
      } catch (e) {
        saveError = e;
      }
    });
    notifyListeners();
  }

  Future<void> flush() => _pending;
  void completeOnboarding({
    required String name,
    required String avatar,
    required int goal,
  }) {
    this.name = name.trim();
    this.avatar = avatar;
    dailyGoal = goal.clamp(1, 1000).toInt();
    onboarded = true;
    _changed();
  }

  void updateSettings({
    String? name,
    String? avatar,
    int? goal,
    double? rate,
    double? pitch,
    ThemeMode? theme,
    bool? haptics,
    bool? autoSpeak,
    bool? soundEffects,
  }) {
    if (name != null) this.name = name.trim();
    if (avatar != null) this.avatar = avatar;
    if (goal != null) {
      dailyGoal = goal.clamp(1, 1000).toInt();
      if (todayXp >= dailyGoal) {
        final today = dayKey(_clock());
        goalDays.add(today);
        lastActive = today;
      }
      _refreshStreak();
    }
    if (rate != null) ttsRate = rate.clamp(.1, maxSpeechRate).toDouble();
    if (pitch != null) ttsPitch = pitch.clamp(.5, 2.0).toDouble();
    if (theme != null) themeMode = theme;
    if (haptics != null) this.haptics = haptics;
    if (autoSpeak != null) this.autoSpeak = autoSpeak;
    if (soundEffects != null) this.soundEffects = soundEffects;
    _changed();
  }

  GuidedDiscovery? guidedDiscovery(String topic) => _discoveries[topic];

  void saveGuidedDiscovery(String topic, List<String> wordIds, int index) {
    final bookmark = _decodeDiscovery({'wordIds': wordIds, 'index': index});
    if (topic.isEmpty || bookmark == null) {
      throw ArgumentError('Invalid guided discovery bookmark');
    }
    final previous = _discoveries[topic];
    if (previous != null &&
        previous.index == index &&
        previous.wordIds.length == wordIds.length &&
        previous.wordIds.asMap().entries.every((e) => e.value == wordIds[e.key])) {
      return;
    }
    _discoveries[topic] = bookmark;
    _changed();
  }

  void finishGuidedDiscovery(String topic) {
    if (_discoveries.remove(topic) != null) _changed();
  }

  // Preview reading positions never enter the learner's scored history.
  static const _readingKey = 'pupilex.study.v1.resume.';
  static const _lastReadingDirectionKey = '${_readingKey}lastDirection';

  // A reading bookmark may also be picture-only. Keep the learner's
  // language pair independent of that bookmark and of the interface locale.
  static const _courseKey = 'pupilex.study.course';
  static const _courseNames = {'englishBengali', 'bengaliEnglish', 'englishSpanish'};

  final _histories = <String, StudyHistory>{};
  bool _disposed = false;

  StudyHistory studyHistory([String? name]) {
    final direction = name ?? studyCourse;
    if (!_courseNames.contains(direction)) throw ArgumentError.value(direction);
    return _histories.putIfAbsent(direction, () => StudyHistory(_prefs, direction, () {
      if (!_disposed) notifyListeners();
    }));
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  int get studyWordGoal => (dailyGoal / 10).ceil().clamp(1, 100);
  String get studyCourse {
    final saved = _prefs.get(_courseKey);
    if (saved is String && _courseNames.contains(saved)) return saved;
    final legacy = readingDirection;
    return legacy != null && _courseNames.contains(legacy)
        ? legacy : 'englishBengali';
  }

  Future<bool> selectStudyCourse(String name) async {
    if (!_courseNames.contains(name)) return false;
    if (_prefs.get(_courseKey) == name) return true;
    try {
      if (await _prefs.setString(_courseKey, name)) {
        if (!_disposed) notifyListeners();
        return true;
      }
    } catch (_) {
      // Restore the platform copy if the preference cache was optimistic.
    }
    try { await _prefs.reload(); } catch (_) {}
    return false;
  }

  String? get readingDirection {
    final value = _prefs.get(_lastReadingDirectionKey);
    return value is String ? value : null;
  }

  String? readingPosition(String direction) {
    final value = _prefs.get('$_readingKey$direction');
    return value is String ? value : null;
  }

  Future<bool> bookmarkReading(String direction, String? nextWord) async {
    final key = '$_readingKey$direction';
    try {
      if (nextWord == null) return await _prefs.remove(key);
      if (!await _prefs.setString(key, nextWord)) return false;
      if (readingDirection == direction) return true;
      return await _prefs.setString(_lastReadingDirectionKey, direction);
    } catch (_) {
      return false;
    }
  }

  Future<void> resetAll() async {
    _wp.clear();
    _discoveries.clear();
    xp = 0;
    bestStreak = 0;
    lastActive = null;
    xpByDay.clear();
    badges.clear();
    topicsOpened.clear();
    goalDays.clear();
    activityDays.clear();
    modeCorrect.clear();
    memoryWins = 0;
    lightningWins = 0;
    sessions = 0;
    perfectSessions = 0;
    speakPass = 0;
    lastTopicId = null;
    _changed();
    await flush();
    for (final key in _prefs.getKeys().where((k) => k.startsWith(_readingKey)).toList()) {
      if (!await _prefs.remove(key)) {
        throw StateError('Unable to remove reading bookmark');
      }
    }
  }

  WordProgress? progressOf(String wordId) => _wp[wordId];
  int boxOf(String wordId) => _wp[wordId]?.box ?? 0;
  bool isStarred(String wordId) => _wp[wordId]?.starred ?? false;
  void toggleStar(Word w) {
    final p = _wp.putIfAbsent(w.id, WordProgress.new);
    p.starred = !p.starred;
    _changed();
  }

  bool isActivityDay(String key) => activityDays.contains(key) ||
      goalDays.contains(key) || (xpByDay[key] ?? 0)>0;

  void markSeen(Word w) {
    final now=_clock();
    final newDay=activityDays.add(dayKey(now));
    final p = _wp.putIfAbsent(w.id, WordProgress.new);
    if (p.seen == 0) {
      p.seen = 1;
      p.lastAt = now.millisecondsSinceEpoch;
      p.dueAt = p.lastAt + _intervalsMin[0] * 60000;
      _changed();
    } else if(newDay) {
      // Revisiting a known word is activity, not another SRS success.
      _changed();
    }
  }

  void recordAnswer(Word w, bool correct, {String? mode, int earnedXp = 0}) {
    final p = _wp.putIfAbsent(w.id, WordProgress.new);
    final timestamp = _clock();
    final now = timestamp.millisecondsSinceEpoch;
    activityDays.add(dayKey(timestamp));
    p.seen++;
    p.lastAt = now;
    if (correct) {
      p.correct++;
      p.box = min(5, p.box + 1);
    } else {
      p.wrong++;
      p.box = max(0, p.box - 1);
    }
    p.dueAt = now + (correct ? _intervalsMin[p.box] : 10) * 60000;
    if (correct && mode != null) {
      modeCorrect[mode] = (modeCorrect[mode] ?? 0) + 1;
      if (mode == 'speak') speakPass++;
    }
    if (correct && earnedXp > 0) _applyXp(earnedXp);
    _changed();
  }

  void openTopic(String topicId) {
    lastTopicId = topicId;
    topicsOpened.add(topicId);
    _changed();
  }

  int get wordsSeen => _wp.values.where((p) => p.seen > 0).length;
  int get wordsMastered => _wp.values.where((p) => p.mastered).length;
  List<Word> dueWords(Repository repo, {int limit = 1000}) {
    final now = _clock().millisecondsSinceEpoch, out = <Word>[];
    _wp.forEach((id, p) {
      final w = repo.word(id);
      if (p.seen > 0 && p.dueAt <= now && w != null) out.add(w);
    });
    out.sort((a, b) {
      final x = _wp[a.id]!, y = _wp[b.id]!;
      final byDue = x.dueAt.compareTo(y.dueAt);
      return byDue != 0 ? byDue : x.box.compareTo(y.box);
    });
    return out.take(max(0, limit)).toList();
  }

  List<Word> weakWords(Repository repo, {int limit = 20}) {
    final list = <MapEntry<Word, double>>[];
    _wp.forEach((id, p) {
      final w = repo.word(id);
      if (p.wrong > 0 && p.box < 4 && w != null) {
        list.add(MapEntry(w, (p.wrong - p.correct * .5) + (5 - p.box)));
      }
    });
    list.sort((a, b) => b.value.compareTo(a.value));
    return list.take(max(0, limit)).map((e) => e.key).toList();
  }

  List<Word> starredWords(Repository repo) =>
      repo.allWords.where((w) => isStarred(w.id)).toList();
  ({int mastered, int seen, int total}) topicStats(Topic t) {
    var m = 0, s = 0;
    for (final w in t.words) {
      final p = _wp[w.id];
      if (p == null) continue;
      if (p.seen > 0) s++;
      if (p.mastered) m++;
    }
    return (mastered: m, seen: s, total: t.words.length);
  }

  double topicFraction(Topic t) {
    if (t.words.isEmpty) return 0;
    final st = topicStats(t);
    return (st.mastered + (st.seen - st.mastered) * .4) / st.total;
  }

  double unitFraction(Repository repo, Unit u) {
    final ts = repo.topicsOf(u).where((t) => t.words.isNotEmpty).toList();
    return ts.isEmpty
        ? 0
        : ts.map(topicFraction).reduce((a, b) => a + b) / ts.length;
  }

  int get todayXp => xpByDay[dayKey(_clock())] ?? 0;
  bool get goalReached =>
      goalDays.contains(dayKey(_clock())) || todayXp >= dailyGoal;
  int _streakAt(DateTime now) {
    var day = DateTime(now.year, now.month, now.day);
    if (!goalDays.contains(dayKey(day))) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var run = 0;
    while (goalDays.contains(dayKey(day))) {
      run++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return run;
  }

  int get activeStreak => _streakAt(_clock());
  int get streak => activeStreak;
  void _refreshStreak() {
    bestStreak = max(bestStreak, streak);
  }

  void _applyXp(int amount) {
    if (amount <= 0) return;
    final today = dayKey(_clock());
    activityDays.add(today);
    xp += amount;
    xpByDay[today] = (xpByDay[today] ?? 0) + amount;
    if (xpByDay[today]! >= dailyGoal) {
      goalDays.add(today);
      lastActive = today;
    }
    _refreshStreak();
  }

  void addXp(int amount) {
    if (amount <= 0) return;
    _applyXp(amount);
    _changed();
  }

  int get level => 1 + sqrt(xp / 100).floor();
  int get xpForLevel => 100 * (level - 1) * (level - 1);
  int get xpForNext => 100 * level * level;
  double get levelFraction =>
      ((xp - xpForLevel) / (xpForNext - xpForLevel)).clamp(0.0, 1.0).toDouble();
  String get levelTitle {
    const t = [
      'Seedling',
      'Explorer',
      'Word Hunter',
      'Chatterbox',
      'Storyteller',
      'Wordsmith',
      'Scholar',
      'Linguist',
      'Maestro',
      'Legend',
    ];
    return t[min(level - 1, t.length - 1)];
  }

  void finishSession({
    required bool perfect,
    int bonusXp = 0,
    bool memoryWin = false,
    bool lightningWin = false,
  }) {
    sessions++;
    if (perfect) perfectSessions++;
    if (memoryWin) memoryWins++;
    if (lightningWin) lightningWins++;
    _applyXp(bonusXp);
    _changed();
  }

  void addSpeakPass() {
    speakPass++;
    _changed();
  }

  List<BadgeDef> checkBadges({Repository? repo}) {
    int count(List<String> modes) =>
        modes.fold(0, (sum, m) => sum + (modeCorrect[m] ?? 0));
    final practiced = _wp.entries
        .where((e) => e.value.correct + e.value.wrong > 0)
        .toList();
    final practicedTopics = <String>{
      if (repo != null)
        for (final e in practiced)
          if (repo.word(e.key) != null) repo.word(e.key)!.topicId,
    };
    final eligible = <String, bool>{
      'first_steps': sessions >= 1,
      'bookworm': practiced.length >= 50,
      'explorer': practicedTopics.length >= 10,
      'eagle_eye':
          count(['pictureQuiz', 'wordToPicture', 'sceneHunt', 'trueFalse']) >=
          50,
      'good_listener': count(['listenPick']) >= 50,
      'spelling_bee': count(['spell', 'typeIt']) >= 50,
      'confident_voice': speakPass >= 25,
      'memory_master': memoryWins >= 10,
      'lightning_fast': lightningWins >= 1,
      'on_fire': bestStreak >= 7,
      'unstoppable': bestStreak >= 30,
      'perfectionist': perfectSessions >= 10,
      'vocabulary_legend': wordsMastered >= 1000,
    };
    final unlocked = badgeDefs
        .where((b) => eligible[b.id] == true && badges.add(b.id))
        .toList();
    if (unlocked.isNotEmpty) _changed();
    return unlocked;
  }
}

