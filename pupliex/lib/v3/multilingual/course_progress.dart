import 'dart:math';

import '../data/models.dart';
import '../guided/guided_learning.dart';
import 'course_engine.dart';

const progressSkills = [
  Skill.recognition, Skill.listening, Skill.production, Skill.speech, Skill.scene,
];

final class CourseSkillSummary {
  final Skill skill;
  final int eligible, attempted, recalled, due;
  const CourseSkillSummary(this.skill, this.eligible, this.attempted, this.recalled, this.due);
}

final class CourseProgressSummary {
  final int words, exposed, saved, actionableDue, blockedDue;
  final List<CourseSkillSummary> skills;
  const CourseProgressSummary(this.words, this.exposed, this.saved, this.actionableDue,
    this.blockedDue, this.skills);

  /// Distinguish reviewed and currently usable skill scope from exposures
  /// and first-attempt success. A successful recall is not a mastery claim.
  factory CourseProgressSummary.calculate(MultilingualEngine engine, String courseId, {
    required List<Json> progress, required Set<String> exposures,
    required Set<String> saved, required int now,
  }) {
    final words = engine.words(courseId);
    final ids = words.map((w)=>w.senseId).toSet();
    final planner = GuidedPlanner(engine,courseId);
    final allowed = <Skill,Set<String>>{for(final skill in progressSkills) skill:<String>{}};
    for(final word in words) {
      for(final kind in [GuidedKind.recognition,GuidedKind.listening,GuidedKind.production]) {
        if(planner.exercise(word,kind,Random(0))!=null ||
           (kind==GuidedKind.production&&engine.directRecallAvailable(courseId,word.senseId,Skill.production))) {
          allowed[Skill.values.byName(kind.name)]!.add(word.senseId);
        }
      }
      if(engine.directRecallAvailable(courseId,word.senseId,Skill.speech)) {
        allowed[Skill.speech]!.add(word.senseId);
      }
      // Scene capability requires an actual multilingual scene exercise
      // implementation. Do not present a catalog declaration as usable.
    }
    final rows = progress.where((r)=>ids.contains(r['sense_id'])).toList();
    final encountered = {...exposures.where(ids.contains),
      ...rows.where((r)=>(r['seen'] as int)>0).map((r)=>r['sense_id'] as String)};
    final result=<CourseSkillSummary>[];
    var actionable=0, blocked=0;
    for(final skill in progressSkills) {
      final scope=allowed[skill]!;
      var attempted=0,recalled=0,due=0;
      for(final row in rows.where((r)=>r['skill']==skill.name)) {
        final graded=(row['correct'] as int)+(row['wrong'] as int)>0;
        if(!graded) continue;
        final isDue=(row['due_at'] as int)<=now;
        if(!scope.contains(row['sense_id'])) {
          if(isDue) blocked++;
          continue;
        }
        attempted++;
        if((row['correct'] as int)>0) recalled++;
        if(isDue) due++;
      }
      actionable+=due;
      result.add(CourseSkillSummary(skill,scope.length,attempted,recalled,due));
    }
    return CourseProgressSummary(words.length,encountered.length,
      saved.where(ids.contains).length,actionable,blocked,List.unmodifiable(result));
  }
}
