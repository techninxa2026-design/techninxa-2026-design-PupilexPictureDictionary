import 'dart:math';

import '../data/models.dart';
import '../guided/guided_learning.dart';
import 'course_engine.dart';

const progressSkills = [
  Skill.recognition,
  Skill.listening,
  Skill.production,
  Skill.speech,
  Skill.scene,
];

final class CourseSkillSummary {
  final Skill skill;
  final int eligible, met, learned, mastered, attempted, recalled, due;
  const CourseSkillSummary(
    this.skill,
    this.eligible,
    this.met,
    this.learned,
    this.mastered,
    this.attempted,
    this.recalled,
    this.due,
  );
}

/// A current reviewed skill state, not a self-rating or a historical success.
enum ReviewedSkillStatus { notLearned, learned, mastered }

enum ReviewedWordFilter { all, saved, weak, due }

typedef ReviewedHomeReview = ({
  int dueSkills,
  int dueWords,
  int blockedDue,
  bool resumable,
});

final class CourseUnitProgress {
  final CourseUnit unit;
  final int words, learned, mastered;
  const CourseUnitProgress(this.unit, this.words, this.learned, this.mastered);
  double get fraction => words == 0 ? 0 : learned / words;
}

final class CourseProgressSummary {
  final int words,
      exposed,
      learnedWords,
      masteredWords,
      saved,
      actionableDue,
      blockedDue;
  final List<CourseSkillSummary> skills;
  final Map<String, Map<Skill, ReviewedSkillStatus>> wordSkills;
  final Map<String, Set<Skill>> dueSkills;
  final Set<String> dueSenseIds, weakSenseIds;
  const CourseProgressSummary(
    this.words,
    this.exposed,
    this.learnedWords,
    this.masteredWords,
    this.saved,
    this.actionableDue,
    this.blockedDue,
    this.skills,
    this.wordSkills,
    this.dueSkills,
    this.dueSenseIds,
    this.weakSenseIds,
  );

  List<CourseUnitProgress> unitProgress(
    MultilingualEngine engine,
    String course,
  ) => [
    for (final unit in engine.units(course))
      CourseUnitProgress(
        unit,
        unit.senseIds.length,
        unit.senseIds
            .where(
              (id) =>
                  statusFor(id).values
                      .any((s) => s != ReviewedSkillStatus.notLearned),
            )
            .length,
        unit.senseIds
            .where(
              (id) =>
                  statusFor(id).isNotEmpty &&
                  statusFor(id).values
                      .every((s) => s == ReviewedSkillStatus.mastered),
            )
            .length,
      ),
  ];

  Map<Skill, ReviewedSkillStatus> statusFor(String senseId) =>
      wordSkills[senseId] ?? const {};

  /// Distinguish reviewed and currently usable skill scope from exposures
  /// and first-attempt success. Match the existing Leitner definition: a
  /// positive current box is learned, and box 4 or 5 is mastered. Only
  /// currently eligible reviewed skills can contribute to either count.
  factory CourseProgressSummary.calculate(
    MultilingualEngine engine,
    String courseId, {
    required List<Json> progress,
    required Set<String> exposures,
    required Set<String> saved,
    required int now,
  }) {
    final words = engine.words(courseId);
    final ids = words.map((w) => w.senseId).toSet();
    final planner = GuidedPlanner(engine, courseId);
    final allowed = <Skill, Set<String>>{
      for (final skill in progressSkills) skill: <String>{},
    };
    for (final word in words) {
      for (final kind in [
        GuidedKind.recognition,
        GuidedKind.listening,
        GuidedKind.production,
      ]) {
        if (planner.exercise(word, kind, Random(0)) != null ||
            (kind == GuidedKind.production &&
                engine.directRecallAvailable(
                  courseId,
                  word.senseId,
                  Skill.production,
                ))) {
          allowed[Skill.values.byName(kind.name)]!.add(word.senseId);
        }
      }
      if (engine.directRecallAvailable(courseId, word.senseId, Skill.speech)) {
        allowed[Skill.speech]!.add(word.senseId);
      }
      if (engine.sceneFor(courseId, word.senseId) != null) {
        allowed[Skill.scene]!.add(word.senseId);
      }
    }
    final rows = progress.where((r) => ids.contains(r['sense_id'])).toList();
    final encountered = {
      ...exposures.where(ids.contains),
      ...rows
          .where((r) => (r['seen'] as int) > 0)
          .map((r) => r['sense_id'] as String),
    };
    final result = <CourseSkillSummary>[];
    final statuses = <String, Map<Skill, ReviewedSkillStatus>>{
      for (final id in ids)
        id: {
          for (final skill in progressSkills)
            if (allowed[skill]!.contains(id))
              skill: ReviewedSkillStatus.notLearned,
        },
    };
    var actionable = 0, blocked = 0;
    final dueSkills = <String, Set<Skill>>{}, weak = <String>{};
    for (final skill in progressSkills) {
      final scope = allowed[skill]!;
      var met = 0,
          learned = 0,
          mastered = 0,
          attempted = 0,
          recalled = 0,
          due = 0;
      for (final row in rows.where((r) => r['skill'] == skill.name)) {
        final graded = (row['correct'] as int) + (row['wrong'] as int) > 0;
        final id = row['sense_id'] as String;
        final isDue = (row['due_at'] as int) <= now;
        if (!scope.contains(id)) {
          if (graded && isDue) blocked++;
          continue;
        }
        if ((row['seen'] as int) > 0) met++;
        if (!graded) continue;
        final box = row['box'] as int? ?? 0;
        // The persisted box can drop after an incorrect due recall.
        if ((row['correct'] as int) > 0 && box > 0) {
          learned++;
          if (box >= 4) {
            mastered++;
            statuses[id]![skill] = ReviewedSkillStatus.mastered;
          } else {
            statuses[id]![skill] = ReviewedSkillStatus.learned;
          }
        }
        attempted++;
        if ((row['correct'] as int) > 0) recalled++;
        if ((row['wrong'] as int) > 0 && box <= 1) weak.add(id);
        if (isDue) {
          due++;
          dueSkills.putIfAbsent(id, () => <Skill>{}).add(skill);
        }
      }
      actionable += due;
      result.add(
        CourseSkillSummary(
          skill,
          scope.length,
          met,
          learned,
          mastered,
          attempted,
          recalled,
          due,
        ),
      );
    }
    final learnedWords = statuses.values
        .where(
          (skills) =>
              skills.values.any((s) => s != ReviewedSkillStatus.notLearned),
        )
        .length;
    final masteredWords = statuses.values
        .where(
          (skills) =>
              skills.isNotEmpty &&
              skills.values.every((s) => s == ReviewedSkillStatus.mastered),
        )
        .length;
    return CourseProgressSummary(
      words.length,
      encountered.length,
      learnedWords,
      masteredWords,
      saved.where(ids.contains).length,
      actionable,
      blocked,
      List.unmodifiable(result),
      Map<String, Map<Skill, ReviewedSkillStatus>>.unmodifiable({
        for (final row in statuses.entries)
          row.key: Map<Skill, ReviewedSkillStatus>.unmodifiable(row.value),
      }),
      Map<String, Set<Skill>>.unmodifiable({
        for (final e in dueSkills.entries)
          e.key: Set<Skill>.unmodifiable(e.value),
      }),
      Set<String>.unmodifiable(dueSkills.keys),
      Set<String>.unmodifiable(weak),
    );
  }
}
