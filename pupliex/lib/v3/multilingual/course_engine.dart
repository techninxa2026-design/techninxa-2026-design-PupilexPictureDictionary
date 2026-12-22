import '../data/catalog.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'language_rules.dart';

final class CourseWord {
  final String senseId;
  final Lexeme source, target;
  final Set<String> capabilities;
  const CourseWord(this.senseId,this.source,this.target, {this.capabilities = const {}});
}

final class CourseLesson {
  final String id;
  final List<String> senseIds, objectives;
  CourseLesson(Json j):id=stableId(j['lessonId']),
    senseIds=stringList(j['orderedSenseIds'],'lesson senses'),
    objectives=stringList(j['objectives'],'lesson objectives');
}

final class CoursePicture {
  final String path, sha256;
  final int bytes;
  const CoursePicture(this.path, this.sha256, this.bytes);
}

/// Course discovery consumes a catalog obtained through a verified pack.
/// The caller must supply only versions actually verified and active.
final class MultilingualEngine {
  final Map<String,Course> courses;
  final Map<String,List<CourseWord>> _words;
  final Map<String, Map<String, CoursePicture>> pictures;
  final Map<String,List<CourseLesson>> lessons;
  MultilingualEngine._(this.courses,this._words,this.pictures,this.lessons);

  factory MultilingualEngine.fromCatalog(Catalog catalog, {
    required Set<String> verifiedActivePacks,
    Map<String, Map<String, CoursePicture>> verifiedPictures = const {},
  }) {
    final courses=<String,Course>{}, words=<String,List<CourseWord>>{};
    final rights={for(final r in records(catalog.source,'rights')) r['rightsId']:r};
    final lessons={for(final r in records(catalog.source,'lessons')) r['lessonId']:r};
    final bySense=<String,List<Lexeme>>{};
    for(final lexeme in catalog.lexemes.values) {
      if(lexeme.reviewStatus=='approved' && rights[lexeme.rightsId]?['reviewStatus']=='approved') {
        (bySense[lexeme.senseId]??=[]).add(lexeme);
      }
    }
    for(final course in catalog.courses.values) {
      if(course.reviewStatus!='approved'||course.lessonIds.isEmpty||
          !course.packVersions.every((p)=>verifiedActivePacks.contains("${p['packId']}@${p['version']}"))) {
        continue;
      }
      final pairs=<CourseWord>[];
      final capabilities=<String,Set<String>>{};
      for (final lessonId in course.lessonIds) {
        final lesson = lessons[lessonId]!;
        for (final id in stringList(lesson['orderedSenseIds'],'sense IDs')) {
          (capabilities[id] ??= {}).addAll(
            stringList(lesson['capabilities'], 'lesson capabilities').where(course.capabilities.contains));
        }
      }
      final ids=<String>{};
      var complete=true;
      for(final lessonId in course.lessonIds) {
        for(final id in stringList(lessons[lessonId]!['orderedSenseIds'],'sense IDs')) {
          if(!ids.add(id)) continue;
          final sense=catalog.senses[id]!;
          final lexemes=bySense[id]??const <Lexeme>[];
          final source=lexemes.where((l)=>l.locale==course.sourceLocale).toList();
          final target=lexemes.where((l)=>l.locale==course.targetLocale).toList();
          if(sense.reviewStatus!='approved'||rights[sense.rightsId]?['reviewStatus']!='approved'||
              source.length!=1||target.length!=1) {
            complete=false;
            break;
          }
          pairs.add(CourseWord(id,source.single,target.single, capabilities:Set.unmodifiable(capabilities[id]!)));
        }
        if(!complete) break;
      }
      if(complete&&pairs.isNotEmpty) {
        courses[course.id]=course;
        words[course.id]=List.unmodifiable(pairs);
      }
    }
    return MultilingualEngine._(Map.unmodifiable(courses),Map.unmodifiable(words),
      Map.unmodifiable({for (final e in verifiedPictures.entries)
        if(courses.containsKey(e.key)) e.key: Map<String, CoursePicture>.unmodifiable(e.value)}),
      Map.unmodifiable({for(final course in courses.values)
        course.id:List<CourseLesson>.unmodifiable(course.lessonIds.map((id)=>CourseLesson(lessons[id]!)))}));
  }

  List<CourseWord> words(String courseId) {
    requireData(courses.containsKey(courseId),'Course is not available');
    return _words[courseId]!;
  }

  List<CourseWord> search(String courseId,String query,{int limit=50,int offset=0}) {
    requireData(limit>0&&limit<=200&&offset>=0,'Invalid pagination');
    final hits=words(courseId).where((w)=>[w.source,w.target].any((l){
      final q=searchKey(query,l.locale);
      return [l.headword,...l.variants,if(l.plural!=null) l.plural!,if(l.transliteration!=null) l.transliteration!]
          .any((v)=>searchKey(v,l.locale).contains(q));
    }));
    return List.unmodifiable(hits.skip(offset).take(limit));
  }

  CourseWord word(String courseId,String senseId) {
    final hit=words(courseId).where((w)=>w.senseId==senseId).firstOrNull;
    requireData(hit!=null,'Sense not in available course');
    return hit!;
  }

  /// Production recall uses the target lexeme only. Source text and search
  /// aliases cannot award credit unless explicitly accepted by the reviewer.
  Outcome grade(String courseId,String senseId,String answer) {
    final target=word(courseId,senseId).target;
    return answerKey(answer).isEmpty ? Outcome.ungraded :
      acceptsLexeme(target,answer) ? Outcome.correct : Outcome.incorrect;
  }

  Future<bool> recordProduction(V3Repository repository,{
    required String profileId,required String courseId,required String senseId,
    required String eventId,required String sessionId,required String answer,
    required int timestamp,required bool firstAttempt,
    Skill skill=Skill.production,
  }) {
    requireData(skill==Skill.production||skill==Skill.speech,'Unsupported recall skill');
    final outcome=grade(courseId,senseId,answer);
    return repository.recordEvent(LearningEvent(
      id:eventId,profileId:profileId,courseId:courseId,senseId:senseId,
      sessionId:sessionId,skill:skill,outcome:outcome,
      firstAttempt:firstAttempt,timestamp:timestamp,
      earnedXp:firstAttempt&&outcome==Outcome.correct?10:0,
    ));
  }
}
