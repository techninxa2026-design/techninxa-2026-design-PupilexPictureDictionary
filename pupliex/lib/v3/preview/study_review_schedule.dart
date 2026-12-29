import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'picture_study.dart';
import 'study_production.dart';

enum StudyReviewSkill { recognition, listening, production, speech }

typedef StudyReviewEntry = ({String revision, int box, int dueAt});

/// Owner-local, learner-entered practice reminders. This data is deliberately
/// separate from reviewed skill mastery, English progress, learning events,
/// badges and XP. Exact prompt revisions invalidate obsolete reminders.
final class StudyReviewSchedule {
  static const _intervals = [10, 1440, 4320, 10080, 20160, 43200];
  static const _prefix = 'pupilex.v3.draftReview.';
  static const _version = 1;
  final SharedPreferences _prefs;
  final String _key;
  final List<StudyProductionPrompt> _prompts;
  final Map<String, String> _revisions;
  final int Function() clock;
  Map<String, StudyReviewEntry> _entries;
  static final _activeWrites = <String>{};

  StudyReviewSchedule._(
    this._prefs,
    this._key,
    this._prompts,
    this._revisions,
    this.clock,
    this._entries,
  );

  static String _revision(StudyProductionPrompt prompt) => sha256
      .convert(
        utf8.encode(
          jsonEncode([
            prompt.word.id,
            prompt.word.sourceText,
            prompt.word.kind,
            prompt.word.topicId,
            prompt.word.page,
            prompt.source,
            prompt.target,
          ]),
        ),
      )
      .toString();

  static Map<String, StudyReviewEntry> _read(
    SharedPreferences prefs,
    String key,
  ) {
    final result = <String, StudyReviewEntry>{};
    try {
      final raw = prefs.get(key);
      if (raw is! String || raw.length > 2000000) return result;
      final data = jsonDecode(raw);
      if (data is! Map ||
          data['version'] != _version ||
          data['entries'] is! Map) {
        return result;
      }
      final entries = data['entries'] as Map;
      if (entries.length > 10000) return result;
      for (final item in entries.entries) {
        final id = item.key, row = item.value;
        if (id is! String || id.isEmpty || row is! Map) continue;
        final revision = row['revision'],
            box = row['box'],
            dueAt = row['dueAt'];
        if (revision is! String ||
            !RegExp(r'^[0-9a-f]{64}$').hasMatch(revision) ||
            box is! int ||
            box < 0 ||
            box > 5 ||
            dueAt is! int ||
            dueAt < 0) {
          continue;
        }
        result[id] = (revision: revision, box: box, dueAt: dueAt);
      }
    } catch (_) {
      // Malformed local reminders never affect reviewed or legacy progress.
    }
    return result;
  }

  static Future<StudyReviewSchedule> open(
    SharedPreferences prefs, {
    required StudyDirection direction,
    required StudyReviewSkill skill,
    required List<StudyProductionPrompt> prompts,
    int Function()? clock,
  }) async {
    if (direction.target == null) throw ArgumentError('Choose a language pair');
    final key = '$_prefix${direction.name}.${skill.name}';
    final byId = {for (final p in prompts) p.word.id: p};
    final revisions = {for (final p in byId.values) p.word.id: _revision(p)};
    return StudyReviewSchedule._(
      prefs,
      key,
      List.unmodifiable(byId.values),
      Map.unmodifiable(revisions),
      clock ?? () => DateTime.now().millisecondsSinceEpoch,
      _read(prefs, key),
    );
  }

  StudyReviewEntry? _entryById(String id) {
    final row = _entries[id], revision = _revisions[id];
    return revision != null && row?.revision == revision ? row : null;
  }

  StudyReviewEntry? entry(StudyProductionPrompt prompt) {
    final id = prompt.word.id;
    return _revisions[id] == _revision(prompt) ? _entryById(id) : null;
  }

  /// Read-only snapshot of valid current revisions, without rehashing every
  /// prompt on row rendering. Stale or out-of-scope ratings are excluded.
  Map<String, StudyReviewEntry> get validEntries => Map.unmodifiable({
    for (final prompt in _prompts)
      if (_entryById(prompt.word.id) case final entry?) prompt.word.id: entry,
  });

  int get totalCount => _prompts.length;

  List<StudyProductionPrompt> get newWords =>
      List.unmodifiable(_prompts.where((p) => _entryById(p.word.id) == null));

  List<StudyProductionPrompt> get due {
    final now = clock();
    final prompts = _prompts.where((p) {
      final row = _entryById(p.word.id);
      return row != null && row.dueAt <= now;
    }).toList();
    prompts.sort((a, b) {
      final x = _entryById(a.word.id)!, y = _entryById(b.word.id)!;
      final due = x.dueAt.compareTo(y.dueAt);
      if (due != 0) return due;
      final box = x.box.compareTo(y.box);
      return box != 0 ? box : a.word.id.compareTo(b.word.id);
    });
    return List.unmodifiable(prompts);
  }

  int get scheduledCount {
    final now = clock();
    return _prompts.where((p) {
      final row = _entryById(p.word.id);
      return row != null && row.dueAt > now;
    }).length;
  }

  /// A rating is allowed only for a new or due exact prompt revision. It
  /// updates the reminder, not a learning score. Preserve valid reminders
  /// outside the selected scope (e.g. a different dictionary topic).
  Future<bool> rate(
    StudyProductionPrompt prompt, {
    required bool remembered,
  }) async {
    final id = prompt.word.id, revision = _revisions[id];
    if (revision == null ||
        revision != _revision(prompt) ||
        !_activeWrites.add(_key)) {
      return false;
    }
    try {
      _entries = _read(_prefs, _key);
      final prior = entry(prompt), now = clock();
      if (now < 0 || prior != null && prior.dueAt > now) return false;
      final oldBox = prior?.box ?? 0;
      final box = remembered ? min(5, oldBox + 1) : max(0, oldBox - 1);
      final value = (
        revision: revision,
        box: box,
        dueAt: now + (remembered ? _intervals[box] : 10) * 60000,
      );
      final next = {..._entries, id: value};
      final encoded = jsonEncode({
        'version': _version,
        'entries': {
          for (final e in next.entries)
            e.key: {
              'revision': e.value.revision,
              'box': e.value.box,
              'dueAt': e.value.dueAt,
            },
        },
      });
      if (!await _prefs.setString(_key, encoded)) {
        await _prefs.reload();
        return false;
      }
      _entries = next;
      return true;
    } catch (_) {
      try {
        await _prefs.reload();
      } catch (_) {}
      return false;
    } finally {
      _activeWrites.remove(_key);
    }
  }
}
