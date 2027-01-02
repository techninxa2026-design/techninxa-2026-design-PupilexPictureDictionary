import 'package:material_ui/material_ui.dart' show Offset;

import '../data/catalog.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'language_rules.dart';
import 'course_scene.dart';

final class CourseWord {
  final String senseId;
  final Lexeme source, target;
  final Set<String> capabilities;
  const CourseWord(this.senseId,this.source,this.target, {this.capabilities = const {}});
}

final class CourseUnit {
  final String id, titleKey;
  final int order;
  final Set<String> senseIds;
  CourseUnit(this.id,this.titleKey,this.order,Set<String> senses):senseIds=Set.unmodifiable(senses);
}

final class CourseTopic {
  final String id,titleKey,unitId;
  final int order;
  final Set<String> senseIds;
  CourseTopic(this.id,this.titleKey,this.unitId,this.order,Set<String> senses):senseIds=Set.unmodifiable(senses);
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
  final Map<String,List<CourseUnit>> _units;
  final Map<String,Map<String,String>> _topics;
  final Map<String,List<CourseTopic>> _topicGroups;
  final Map<String,Map<String,CourseScenePrompt>> _scenePrompts;
  final Map<String,List<CourseSceneAsset>> _studyScenes;
  // Normalization of approved lexeme forms is a one-time cost, not a
  // repeated cost per keystroke or page. Separate search and grade semantics.
  late final Map<String, List<({CourseWord word, List<String> source, List<String> target})>> _searchIndex = {
    for (final entry in _words.entries)
      entry.key: List.unmodifiable(entry.value.map((word) => (
        word: word, source: _forms(word.source), target: _forms(word.target),
      ))),
  };
  late final Map<String, Map<String, CourseWord>> _senseIndex = {
    for (final entry in _words.entries)
      entry.key: {for (final word in entry.value) word.senseId: word},
  };

  // A text-only prompt must identify exactly one reviewed sense. Search
  // normalization is deliberately not used for assessment eligibility.
  late final Map<String, Set<String>> _ambiguousSource = {
    for (final entry in _words.entries)
      entry.key: _ambiguous(entry.value),
  };

  static Set<String> _sourceAnswers(CourseWord word) => {
    for (final form in [word.source.headword, ...word.source.variants])
      answerKey(form),
  };

  static Set<String> _ambiguous(List<CourseWord> words) {
    final counts = <String, int>{};
    for (final word in words) {
      for (final form in _sourceAnswers(word)) {
        counts[form] = (counts[form] ?? 0) + 1;
      }
    }
    return {
      for (final word in words)
        if (_sourceAnswers(word).any((form) => counts[form]! > 1))
          word.senseId,
    };
  }

  /// Direct word practice has only a text source prompt. Ambiguous senses
  /// remain available for study and reviewed contextual guided exercises.
  bool directRecallAvailable(String courseId, String senseId, Skill skill) {
    final item = word(courseId, senseId);
    return (skill == Skill.production || skill == Skill.speech) &&
        item.capabilities.contains(skill.name) &&
        !_ambiguousSource[courseId]!.contains(senseId);
  }

  static List<String> _forms(Lexeme word) => List.unmodifiable({
    for (final value in [
      word.headword, ...word.variants,
      if (word.plural != null) word.plural!,
      if (word.transliteration != null) word.transliteration!,
    ]) searchKey(value, word.locale),
  });

  MultilingualEngine._(this.courses,this._words,this.pictures,this.lessons,this._scenePrompts,this._studyScenes,this._units,this._topics,this._topicGroups);

  factory MultilingualEngine.fromCatalog(Catalog catalog, {
    required Set<String> verifiedActivePacks,
    Map<String, Map<String, CoursePicture>> verifiedPictures = const {},
    Map<String, List<CourseSceneAsset>> verifiedScenes = const {},
    Map<String, List<CourseSceneAsset>> verifiedStudyScenes = const {},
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
    final prompts=<String,Map<String,CourseScenePrompt>>{};
    final study=<String,List<CourseSceneAsset>>{};
    for(final course in courses.values) {
      final byId={for(final word in words[course.id]!) word.senseId:word};
      final available=<String,CourseScenePrompt>{};
      for(final scene in verifiedScenes[course.id]??const <CourseSceneAsset>[]) {
        final regions=scene.scene.regions;
        if(scene.scene.referenceOnly || regions.length<2 ||
            regions.any((r)=>!byId.containsKey(r.senseId))) { continue; }
        // Ambiguity must be resolved against all visible registered objects,
        // not just the ones selected for this particular lesson.
        final answers=<String,Set<String>>{
          for(final region in regions)
            region.senseId:{for(final form in [
              byId[region.senseId]!.target.headword,
              ...byId[region.senseId]!.target.variants]) answerKey(form)}
        };
        final counts=<String,int>{};
        for(final forms in answers.values) {
          for(final form in forms) { counts[form]=(counts[form]??0)+1; }
        }
        for(final r in regions) {
          final word=byId[r.senseId]!;
          if(!word.capabilities.contains('scene') ||
              answers[r.senseId]!.any((key)=>key.isEmpty||counts[key]!=1)) { continue; }
          available.putIfAbsent(r.senseId,()=>CourseScenePrompt(scene,word.target));
        }
      }
      prompts[course.id]=Map.unmodifiable(available);
      final browse=<String,CourseSceneAsset>{};
      for(final asset in [
        ...?verifiedStudyScenes[course.id],...?verifiedScenes[course.id]
      ]) {
        if(asset.scene.referenceOnly||asset.scene.regions.any((r)=>byId.containsKey(r.senseId))) {
          browse.putIfAbsent(asset.scene.id,()=>asset);
        }
      }
      // pageIndex is often topic-local (many scene records start at zero).
      // Preserve the approved catalog's signed page order globally.
      study[course.id]=List.unmodifiable(browse.values);
    }
    // Only signed, approved category ancestry may be surfaced as curriculum.
    // Do not invent units, or infer a topic from legacy dictionary page IDs.
    final categories={for(final row in records(catalog.source,'categories')) row['categoryId'] as String:row};
    final units=<String,List<CourseUnit>>{}, topics=<String,Map<String,String>>{},topicGroups=<String,List<CourseTopic>>{};
    for(final course in courses.values) {
      final rootSenses=<String,Set<String>>{}, leafBySense=<String,String>{};
      final leafSenses=<String,Set<String>>{},rootByLeaf=<String,String>{};
      for(final word in words[course.id]!) {
        final concept=catalog.concepts[catalog.senses[word.senseId]!.conceptId]!;
        if(rights[concept.rightsId]?['reviewStatus']!='approved')continue;
        final leaf=concept.categoryId;
        var id=leaf;
        var approved=true;
        while(true) {
          final category=categories[id]!;
          if(rights[category['rightsId']]?['reviewStatus']!='approved') {
            approved=false;break;
          }
          final parent=category['parentId'] as String?;
          if(parent==null)break;
          id=parent;
        }
        if(!approved)continue;
        leafBySense[word.senseId]=leaf;
        leafSenses.putIfAbsent(leaf,()=>{}).add(word.senseId);
        rootByLeaf[leaf]=id;
        rootSenses.putIfAbsent(id,()=>{}).add(word.senseId);
      }
      final groups=[for(final entry in rootSenses.entries)
        CourseUnit(entry.key,categories[entry.key]!['titleKey'] as String,
          categories[entry.key]!['order'] as int,entry.value)]
        ..sort((a,b){final order=a.order.compareTo(b.order);return order!=0?order:a.id.compareTo(b.id);});
      units[course.id]=List.unmodifiable(groups);
      topics[course.id]=Map.unmodifiable(leafBySense);
      final leaves=[for(final entry in leafSenses.entries)
        CourseTopic(entry.key,categories[entry.key]!['titleKey'] as String,rootByLeaf[entry.key]!,
          categories[entry.key]!['order'] as int,entry.value)]
        ..sort((a,b){final order=a.order.compareTo(b.order);return order!=0?order:a.id.compareTo(b.id);});
      topicGroups[course.id]=List.unmodifiable(leaves);
    }
    return MultilingualEngine._(Map.unmodifiable(courses),Map.unmodifiable(words),
      Map.unmodifiable({for (final e in verifiedPictures.entries)
        if(courses.containsKey(e.key)) e.key: Map<String, CoursePicture>.unmodifiable(e.value)}),
      Map.unmodifiable({for(final course in courses.values)
        course.id:List<CourseLesson>.unmodifiable(course.lessonIds.map((id)=>CourseLesson(lessons[id]!)))}),Map.unmodifiable(prompts),Map.unmodifiable(study),Map.unmodifiable(units),Map.unmodifiable(topics),Map.unmodifiable(topicGroups));
  }

  List<CourseUnit> units(String courseId) => _units[courseId]??const [];
  Map<String,String> topicBySense(String courseId)=>_topics[courseId]??const {};
  List<CourseTopic> topics(String courseId,String unitId)=>List.unmodifiable(
    (_topicGroups[courseId]??const <CourseTopic>[]).where((topic)=>topic.unitId==unitId));
  String categoryTitle(String courseId,String categoryId) {
    final root=units(courseId).where((unit)=>unit.id==categoryId).firstOrNull;
    if(root!=null)return root.titleKey;
    final topic=(_topicGroups[courseId]??const <CourseTopic>[]).where((topic)=>topic.id==categoryId).firstOrNull;
    requireData(topic!=null,'Category not in approved course');
    return topic!.titleKey;
  }
  /// Category filters are real signed taxonomy, distinct from lesson IDs.
  /// Intersect them when both are selected; never expand outside a topic.
  Set<String>? scopeIds(String courseId,{String? lessonId,String? categoryId}) {
    requireData(courses.containsKey(courseId),'Course is not available');
    Set<String>? scope;
    if(lessonId!=null) {
      final lesson=lessons[courseId]!.where((item)=>item.id==lessonId).firstOrNull;
      requireData(lesson!=null,'Lesson not in available course');
      scope=lesson!.senseIds.toSet();
    }
    if(categoryId!=null) {
      final root=units(courseId).where((item)=>item.id==categoryId).firstOrNull;
      final leaf=(_topicGroups[courseId]??const <CourseTopic>[]).where((item)=>item.id==categoryId).firstOrNull;
      final ids=root?.senseIds??leaf?.senseIds;
      requireData(ids!=null,'Category not in approved course');
      scope=scope==null?ids:scope.intersection(ids!);
    }
    return scope==null?null:Set.unmodifiable(scope);
  }
  List<CourseLesson> lessonsForScope(String courseId,{String? categoryId}) {
    final scope=scopeIds(courseId,categoryId:categoryId);
    return List.unmodifiable(lessons[courseId]!.where((lesson)=>scope==null||lesson.senseIds.any(scope.contains)));
  }


  List<CourseWord> words(String courseId) {
    requireData(courses.containsKey(courseId),'Course is not available');
    return _words[courseId]!;
  }

  List<CourseWord> search(String courseId,String query,{int limit=50,int offset=0,Set<String>? senseIds}) {
    requireData(limit>0&&limit<=200&&offset>=0,'Invalid pagination');
    requireData(courses.containsKey(courseId), 'Course is not available');
    final course = courses[courseId]!;
    final sourceQuery = searchKey(query, course.sourceLocale);
    final targetQuery = searchKey(query, course.targetLocale);
    // Empty search does not allocate or normalize the entire course.
    if (sourceQuery.isEmpty && targetQuery.isEmpty) {
      return List.unmodifiable(words(courseId).where((word)=>senseIds==null||senseIds.contains(word.senseId)).skip(offset).take(limit));
    }
    final found = <CourseWord>[];
    var skipped = 0;
    for (final row in _searchIndex[courseId]!) {
      if (senseIds != null && !senseIds.contains(row.word.senseId)) continue;
      if (!row.source.any((v) => v.contains(sourceQuery)) &&
          !row.target.any((v) => v.contains(targetQuery))) {
        continue;
      }
      if (skipped < offset) { skipped++; continue; }
      found.add(row.word);
      if (found.length == limit) break;
    }
    return List.unmodifiable(found);
  }

  bool hasWord(String courseId,String senseId)=>_senseIndex[courseId]?.containsKey(senseId)??false;

  CourseWord word(String courseId,String senseId) {
    requireData(courses.containsKey(courseId), 'Course is not available');
    final hit=_senseIndex[courseId]![senseId];
    requireData(hit!=null,'Sense not in available course');
    return hit!;
  }

  /// Study access is independent of graded capability but still requires
  /// an actually verified media asset with reviewed visual and rights
  /// evidence. No private study board can enter this catalog.
  List<CourseSceneAsset> studyScenes(String courseId) {
    requireData(courses.containsKey(courseId),'Course is not available');
    return _studyScenes[courseId]!;
  }

  List<CourseWord> studySceneWords(String courseId,CourseSceneAsset asset) {
    requireData(studyScenes(courseId).contains(asset),'Scene not in reviewed course');
    final lexemes=_senseIndex[courseId]!;
    return List.unmodifiable([
      for(final r in asset.scene.regions)
        if(lexemes.containsKey(r.senseId)) lexemes[r.senseId]!,
    ]);
  }

  CourseScenePrompt? sceneFor(String courseId,String senseId) =>
      _scenePrompts[courseId]?[senseId];

  /// Display only real available reviewed scene exercises. Due reviews come
  /// first, then unattempted words, then due-later self-checks, with the
  /// curriculum order stable within each group.
  List<CourseWord> sceneReviewWords(String courseId,{
    required List<Json> progress,required int now,String? lessonId,String? categoryId,
    Set<String>? saved,bool dueOnly=false,
  }) {
    final courseWords=words(courseId);
    final scope=scopeIds(courseId,lessonId:lessonId,categoryId:categoryId);
    final history={for(final row in progress)
      if(row['skill']==Skill.scene.name) row['sense_id']:row};
    final due=<({CourseWord word,int at,int rank})>[];
    final fresh=<CourseWord>[],later=<CourseWord>[];
    for(var i=0;i<courseWords.length;i++) {
      final word=courseWords[i],id=word.senseId;
      if(sceneFor(courseId,id)==null||(scope!=null&&!scope.contains(id))||
        (saved!=null&&!saved.contains(id))) {continue;}
      final row=history[id];
      if(row==null||((row['correct'] as int)+(row['wrong'] as int))==0) {
        fresh.add(word);
      } else if((row['due_at'] as int)<=now) {
        due.add((word:word,at:row['due_at'] as int,rank:i));
      } else {
        later.add(word);
      }
    }
    due.sort((a,b){
      final cmp=a.at.compareTo(b.at);
      return cmp==0?a.rank.compareTo(b.rank):cmp;
    });
    return List.unmodifiable([for(final item in due)item.word,
      if(!dueOnly)...fresh,if(!dueOnly)...later]);
  }

  Future<bool> recordScene(V3Repository repository,{
    required String profileId,required String courseId,required String senseId,
    required String eventId,required String sessionId,required Offset point,
    required int timestamp,
  }) {
    final prompt=sceneFor(courseId,senseId);
    requireData(prompt!=null,'Reviewed scene is missing or ambiguous');
    final grade=gradeScenePoint(prompt!.asset.scene,senseId,point);
    // A missing or ambiguous touch is a penalty-free non-attempt.
    if(grade==Outcome.ungraded) return Future.value(false);
    return repository.recordEvent(LearningEvent(
      id:eventId,profileId:profileId,courseId:courseId,senseId:senseId,
      sessionId:sessionId,skill:Skill.scene,outcome:grade,firstAttempt:true,
      timestamp:timestamp,earnedXp:grade==Outcome.correct?10:0,
    ));
  }

  /// Production recall uses the target lexeme only. Source text and search
  /// aliases cannot award credit unless explicitly accepted by the reviewer.
  Outcome grade(String courseId,String senseId,String answer) {
    final target=word(courseId,senseId).target;
    return answerKey(answer).isEmpty ? Outcome.ungraded :
      acceptsLexeme(target,answer) ? Outcome.correct : Outcome.incorrect;
  }

  /// Reviewed speech is transcript recall, not a pronunciation judgement.
  /// Near matches must reach 80% and be closer to this approved target
  /// than every competing sense. Exact approved variants retain priority.
  Outcome gradeSpeech(String courseId,String senseId,String answer) {
    if(answerKey(answer).isEmpty||!directRecallAvailable(courseId,senseId,Skill.speech)) {
      return Outcome.ungraded;
    }
    final target=word(courseId,senseId).target;
    if(acceptsLexeme(target,answer)) return Outcome.correct;
    double best(Lexeme term) {
      var score=0.0;
      for(final form in [term.headword,...term.variants]) {
        final similarity=speechTranscriptSimilarity(form,answer);
        if(similarity>score) score=similarity;
      }
      return score;
    }
    final score=best(target);
    if(score<.8) return Outcome.incorrect;
    for(final other in words(courseId)) {
      if(other.senseId!=senseId&&best(other.target)>=score) {
        return Outcome.incorrect;
      }
    }
    return Outcome.correct;
  }

  Future<bool> recordProduction(V3Repository repository,{
    required String profileId,required String courseId,required String senseId,
    required String eventId,required String sessionId,required String answer,
    required int timestamp,required bool firstAttempt,
    Skill skill=Skill.production,
  }) {
    requireData(directRecallAvailable(courseId, senseId, skill),
      'Text-only recall is not approved or is ambiguous');
    final outcome=skill==Skill.speech?gradeSpeech(courseId,senseId,answer):grade(courseId,senseId,answer);
    return repository.recordEvent(LearningEvent(
      id:eventId,profileId:profileId,courseId:courseId,senseId:senseId,
      sessionId:sessionId,skill:skill,outcome:outcome,
      firstAttempt:firstAttempt,timestamp:timestamp,
      earnedXp:firstAttempt&&outcome==Outcome.correct?10:0,
    ));
  }
}


