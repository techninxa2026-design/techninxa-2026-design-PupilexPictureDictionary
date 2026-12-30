import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/progress_store.dart';
import '../../core/study_history.dart';
import 'picture_study.dart';
import 'study_production.dart';
import 'study_review_schedule.dart';

enum StudyRoundKind { lesson, mixed, daily, cards }

typedef StudyTask = ({StudyProductionPrompt prompt, StudyReviewSkill skill});

/// A self-check lesson has a discovery pass, retrieval, and at most one
/// extra attempt for each card. Daily, mixed and flashcard rounds start
/// directly in retrieval. All checkpoints refer to exact prompt revisions.
class StudyRound {
  StudyRound._(
    this.kind,
    this.history,
    this.key,
    this.day,
    this.schedules,
    this.tasks,
    this.teaching,
    this.index,
    this.retries,
    this.clock,
  );

  final StudyRoundKind kind;
  final StudyHistory history;
  final String key;
  final String day;
  final DateTime Function() clock;
  final Map<StudyReviewSkill, StudyReviewSchedule> schedules;
  final List<StudyTask> tasks;
  bool teaching;
  int index;
  List<int> retries;
  int get total => tasks.length + retries.length;
  bool get complete => index >= total;
  bool get retrying => !complete && index >= tasks.length;
  StudyTask get current =>
      tasks[retrying ? retries[index - tasks.length] : index];
  static const skills = [
    StudyReviewSkill.recognition,
    StudyReviewSkill.production,
    StudyReviewSkill.listening,
  ];

  static String _digest(Object data) =>
      sha256.convert(utf8.encode(jsonEncode(data))).toString();

  static String _revision(List<StudyTask> tasks) => _digest([
    for (final t in tasks)
      [StudyReviewSchedule.revisionFor(t.prompt), t.skill.name],
  ]);

  static Future<StudyRound> open({
    required StudyRoundKind kind,
    required StudyHistory history,
    required StudyDirection direction,
    required List<StudyProductionPrompt> prompts,
    String? topic,
    DateTime Function()? clock,
    Random? random,
  }) async {
    final now = clock ?? DateTime.now;
    final today = now();
    final day = dayKey(today);
    if (kind == StudyRoundKind.lesson && (topic == null || topic.isEmpty)) {
      throw ArgumentError('A lesson requires a topic');
    }
    final byId = {for (final p in prompts) p.word.id: p};
    final key = switch (kind) {
      StudyRoundKind.lesson => 'lesson.$topic',
      StudyRoundKind.daily => 'daily',
      _ => '${kind.name}.${_digest(byId.keys.toList()..sort())}',
    };
    final prefs = await SharedPreferences.getInstance();
    final schedules = <StudyReviewSkill, StudyReviewSchedule>{};
    for (final skill in skills) {
      schedules[skill] = await StudyReviewSchedule.open(
        prefs,
        direction: direction,
        skill: skill,
        prompts: prompts,
        clock: () => now().millisecondsSinceEpoch,
      );
    }
    StudyRound create(
      List<StudyTask> tasks,
      bool teaching,
      int index,
      List<int> retries,
    ) => StudyRound._(
      kind,
      history,
      key,
      day,
      schedules,
      tasks,
      teaching,
      index,
      retries,
      now,
    );

    if (kind == StudyRoundKind.daily && history.completedDaily(day)) {
      return create([], false, 0, []);
    }
    final saved = history.round(key);
    if (saved != null &&
        (kind != StudyRoundKind.daily || saved['day'] == day)) {
      try {
        final items = saved['items'] as List;
        if (items.isEmpty ||
            items.length > (kind == StudyRoundKind.lesson ? 5 : 10)) {
          throw const FormatException();
        }
        final tasks = <StudyTask>[
          for (final item in items)
            (prompt: byId[item[0]]!, skill: skills.byName(item[1] as String)),
        ];
        final retries = List<int>.from(saved['retries'] as List);
        final index = saved['index'] as int;
        final teaching = saved['teaching'] as bool;
        if (_revision(tasks) == saved['revision'] &&
            tasks.map((t) => t.prompt.word.id).toSet().length == tasks.length &&
            index >= 0 &&
            index < tasks.length + retries.length &&
            retries.toSet().length == retries.length &&
            retries.every((i) => i >= 0 && i < min(index, tasks.length)) &&
            (!teaching || (retries.isEmpty && kind == StudyRoundKind.lesson))) {
          return create(tasks, teaching, index, retries);
        }
      } catch (_) {
        // A removed word, changed revision or invalid position starts a fresh round.
      }
    }
    final pool = byId.values.toList();
    final daily = kind == StudyRoundKind.daily;
    final lesson = kind == StudyRoundKind.lesson;
    if (daily && pool.isNotEmpty) {
      final ordinal = DateTime.utc(
        today.year,
        today.month,
        today.day,
      ).difference(DateTime.utc(2000)).inDays;
      pool.shuffle(Random(ordinal));
    } else if (!lesson) {
      pool.shuffle(random ?? Random());
    }
    final limit = lesson ? 5 : 10;
    final tasks = <StudyTask>[];
    final seen = <String>{};
    final scheduled = {for (final s in skills) s: schedules[s]!.validEntries};
    final due = <({StudyTask task, int dueAt})>[];
    final weak = <StudyTask>[];
    final fresh = <StudyProductionPrompt>[];
    for (final p in pool) {
      var newWord = !history.practiced(p.word.id);
      for (final skill in skills) {
        final row = scheduled[skill]![p.word.id];
        if (row == null) continue;
        newWord = false;
        final task = (prompt: p, skill: skill);
        if (row.dueAt <= today.millisecondsSinceEpoch) {
          due.add((task: task, dueAt: row.dueAt));
        } else if (row.box == 0) {
          weak.add(task);
        }
      }
      if (newWord) fresh.add(p);
    }
    due.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    void add(Iterable<StudyTask> candidates, int quota) {
      for (final task in candidates) {
        if (tasks.length == limit || quota == 0) break;
        if (!seen.add(task.prompt.word.id)) continue;
        tasks.add(task);
        quota--;
      }
    }

    Iterable<StudyTask> rotate(Iterable<StudyProductionPrompt> list) sync* {
      for (final prompt in list) {
        final skill = kind == StudyRoundKind.cards
            ? StudyReviewSkill.recognition
            : skills[tasks.length % skills.length];
        yield (prompt: prompt, skill: skill);
      }
    }

    if (daily) {
      add(due.map((v) => v.task), 5);
      add(weak, 2);
      add(rotate(fresh), 3);
      add(due.map((v) => v.task), limit);
      add(weak, limit);
    }
    if (lesson || daily) {
      add(rotate(fresh), limit);
      add(due.map((v) => v.task), limit);
    }
    add(rotate(pool), limit);
    return create(tasks, lesson && tasks.isNotEmpty, 0, []);
  }

  Map<String, dynamic> _snapshot(bool discover, int step, List<int> repeats) =>
      {
        'day': day,
        'teaching': discover,
        'index': step,
        'items': [
          for (final t in tasks) [t.prompt.word.id, t.skill.name],
        ],
        'revision': _revision(tasks),
        'retries': repeats,
      };

  Future<bool> checkpoint() => complete
      ? Future.value(true)
      : history.save(key: key, checkpoint: _snapshot(teaching, index, retries));

  bool _busy = false;

  /// Only the learner can rate a word. A failed or bypassed listening cue
  /// cannot schedule listening, and retries cannot schedule another rating.
  Future<bool> advance({bool? remembered, bool heard = false}) async {
    if (_busy || complete) return false;
    _busy = true;
    try {
      final task = current;
      final nextRetries = [...retries];
      if (!teaching && !retrying && remembered != null) {
        final skill = task.skill == StudyReviewSkill.listening && !heard
            ? StudyReviewSkill.recognition
            : task.skill;
        final schedule = schedules[skill]!;
        final prior = schedule.entry(task.prompt);
        if (prior == null || prior.dueAt <= clock().millisecondsSinceEpoch) {
          if (!await schedule.rate(task.prompt, remembered: remembered)) {
            return false;
          }
        }
        if (!remembered) nextRetries.add(index);
      }
      final last = index + 1 == tasks.length + nextRetries.length;
      final discover = teaching && !last;
      final next = teaching && last ? 0 : index + 1;
      final done = !teaching && last;
      final ok = await history.save(
        key: key,
        checkpoint: done ? null : _snapshot(discover, next, nextRetries),
        completedDaily: done && kind == StudyRoundKind.daily ? day : null,
        day: dayKey(clock()),
        word: teaching ? null : task.prompt.word.id,
      );
      if (!ok) return false;
      teaching = discover;
      index = next;
      retries = nextRetries;
      return true;
    } finally {
      _busy = false;
    }
  }
}
