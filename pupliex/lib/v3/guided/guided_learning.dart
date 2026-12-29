import 'dart:convert';
import 'dart:math';

import '../data/database.dart';
import '../data/models.dart';
import '../multilingual/course_engine.dart';
import '../multilingual/language_rules.dart';

enum GuidedKind { teach, recognition, listening, production }
enum GuidedStage { prompt, feedback, retry, retryFeedback, complete }

enum GuidedFocusMode { listening, typing, tiles, mixed }

/// A distinct, resumable skill-specific round. Selection is a stable scope
/// while the available words are re-planned from current course progress.
final class GuidedFocus {
  final GuidedFocusMode mode;
  final String? lessonId,senseId,categoryId;
  final bool savedOnly,dueOnly;
  const GuidedFocus(this.mode,{this.lessonId,this.senseId,this.categoryId,this.savedOnly=false,this.dueOnly=false});

  GuidedKind get kind => switch(mode) {
    GuidedFocusMode.listening=>GuidedKind.listening,
    GuidedFocusMode.typing||GuidedFocusMode.tiles=>GuidedKind.production,
    GuidedFocusMode.mixed=>throw StateError('Mixed round has multiple skills'),
  };
  String get key => canonicalJson({'mode':mode.name,'lesson':lessonId,'saved':savedOnly,'due':dueOnly,
    if(senseId!=null)'sense':senseId,if(categoryId!=null)'category':categoryId});
}

final class GuidedTask {
  final String senseId;
  final GuidedKind kind;
  final List<String> options;
  final bool picture;

  GuidedTask(this.senseId, this.kind, {List<String> options = const [], this.picture = false})
      : options = List.unmodifiable(options);

  Skill get skill => Skill.values.byName(kind.name);
  bool get choice => kind == GuidedKind.recognition || kind == GuidedKind.listening;
  Json toJson() => {'sense': senseId, 'kind': kind.name, 'options': options, 'picture': picture};
  factory GuidedTask.fromJson(Json j) => GuidedTask(
    stableId(j['sense']), GuidedKind.values.byName(requiredText(j['kind'],'kind')),
    options: stringList(j['options'],'options'), picture: j['picture'] == true,
  );
}

Set<String> _answers(Lexeme l) => [l.headword,...l.variants].map(answerKey).toSet();

/// Select a short deterministic mixture of due reviews, weak due reviews,
/// newly introduced words and next-skill practice. Never drill a not-yet-due
/// skill for additional mastery or XP. Curriculum order breaks ties.
final class GuidedPlanner {
  final MultilingualEngine engine;
  final String courseId;
  late final List<CourseWord> words=engine.words(courseId);
  late final _byId={for(final word in words)word.senseId:word};
  late final Map<String,int> _pictureDigests=() {
    final counts=<String,int>{};
    for(final word in words) {
      final picture=engine.pictures[courseId]?[word.senseId];
      if(picture!=null)counts[picture.sha256]=(counts[picture.sha256]??0)+1;
    }
    return counts;
  }();
  // Normalize each lexeme once, not once per distractor or skill. Reverse
  // indexes make homograph detection linear in installed course size.
  late final Map<String,Set<String>> _source={for(final w in words) w.senseId:_answers(w.source)};
  late final Map<String,Set<String>> _target={for(final w in words) w.senseId:_answers(w.target)};
  late final Map<String,int> _sourceCounts=_counts(_source);
  late final Map<String,int> _targetCounts=_counts(_target);
  GuidedPlanner(this.engine, this.courseId);

  static Map<String,int> _counts(Map<String,Set<String>> keys) {
    final counts=<String,int>{};
    for(final answers in keys.values) {
      for(final key in answers) {counts[key]=(counts[key]??0)+1;}
    }
    return counts;
  }
  bool _unique(CourseWord word, bool target) {
    final keys=target?_target:_source;
    final counts=target?_targetCounts:_sourceCounts;
    return keys[word.senseId]!.every((key)=>key.isNotEmpty&&counts[key]==1);
  }

  bool _uniquePicture(CourseWord word) {
    final picture=engine.pictures[courseId]?[word.senseId];
    return picture!=null&&_pictureDigests[picture.sha256]==1;
  }

  /// A resumed prompt is still required to identify one approved sense,
  /// including its exact stored alternatives. A catalog/media revision
  /// cannot turn a formerly valid checkpoint into an ambiguous scored cue.
  bool taskAllowed(GuidedTask task) {
    final word=_byId[task.senseId];
    if(word==null||task.kind==GuidedKind.teach||!word.capabilities.contains(task.kind.name))return false;
    if(task.picture) {
      if(task.kind!=GuidedKind.recognition||!_uniquePicture(word))return false;
    } else if(!_unique(word,task.kind==GuidedKind.listening)) {
      return false;
    }
    if(!task.choice)return !task.picture&&task.options.isEmpty;
    if(task.options.length<2||task.options.length>4||
      task.options.toSet().length!=task.options.length||!task.options.contains(task.senseId)) {
      return false;
    }
    final keys=task.kind==GuidedKind.recognition?_target:_source;
    final occupied=<String>{};
    for(final id in task.options) {
      final forms=keys[id];
      if(forms==null||forms.isEmpty||forms.contains('')||forms.any(occupied.contains))return false;
      occupied.addAll(forms);
    }
    return true;
  }

  GuidedTask? exercise(CourseWord word, GuidedKind kind, Random rng) {
    if (!word.capabilities.contains(kind.name) || kind == GuidedKind.teach) return null;
    final picture = kind == GuidedKind.recognition && _uniquePicture(word);
    if (kind == GuidedKind.listening ? !_unique(word,true) : !picture && !_unique(word,false)) return null;
    if (kind == GuidedKind.production) return GuidedTask(word.senseId, kind);
    final target = kind == GuidedKind.recognition;
    final keys=target?_target:_source;
    final occupied={...keys[word.senseId]!};
    if(occupied.contains(''))return null;
    final picks=<CourseWord>[word];
    final start=rng.nextInt(words.length);
    // A seeded circular scan needs only a few entries for ordinary lessons,
    // while still finding valid distractors in highly repetitive catalogs.
    for(var i=0;i<words.length;i++) {
      final w=words[(start+i)%words.length];
      if(w.senseId==word.senseId||keys[w.senseId]!.contains('')||keys[w.senseId]!.any(occupied.contains)) continue;
      picks.add(w);
      occupied.addAll(keys[w.senseId]!);
      if(picks.length==4) break;
    }
    if (picks.length < 2) return null;
    return GuidedTask(word.senseId, kind,
      options: picks.map((w) => w.senseId).toList()..shuffle(rng), picture: picture);
  }

  /// Select one eligible prompt per sense, oldest due tasks first, then
  /// rotate through safe unattempted skills for an explicitly short mixed round.
  List<GuidedTask> mixedPlan({required List<Json> progress,required int now,required int seed,
    String? lessonId,String? senseId,String? categoryId,Set<String>? saved,bool dueOnly=false}) {
    final scope=engine.scopeIds(courseId,lessonId:lessonId,categoryId:categoryId);
    final kinds=[GuidedKind.recognition,GuidedKind.listening,GuidedKind.production];
    final rows={for(final p in progress)(p['sense_id'],p['skill']):p};
    final rng=Random(seed);
    final due=<({GuidedTask task,int at,int rank})>[];
    final fresh={for(final kind in kinds)kind:<GuidedTask>[]};
    for(var i=0;i<words.length;i++) {
      final word=words[i];
      if((scope!=null&&!scope.contains(word.senseId))||(saved!=null&&!saved.contains(word.senseId))||
        (senseId!=null&&word.senseId!=senseId)) {continue;}
      for(final kind in kinds) {
        final row=rows[(word.senseId,kind.name)];
        if(row!=null&&(row['due_at'] as int)>now)continue;
        final attempted=row!=null&&((row['correct'] as int)+(row['wrong'] as int))>0;
        if(dueOnly&&!attempted)continue;
        final task=exercise(word,kind,rng);
        if(task==null)continue;
        if(attempted) {
          due.add((task:task,at:row['due_at'] as int,rank:i));
        } else {
          fresh[kind]!.add(task);
        }
      }
    }
    due.sort((a,b){
      var cmp=a.at.compareTo(b.at);
      if(cmp==0)cmp=a.rank.compareTo(b.rank);
      if(cmp==0)cmp=a.task.kind.index.compareTo(b.task.kind.index);
      return cmp;
    });
    final result=<GuidedTask>[],used=<String>{};
    for(final row in due) {
      if(used.add(row.task.senseId))result.add(row.task);
    }
    final cursors={for(final kind in kinds)kind:0};
    var remaining=true;
    while(remaining) {
      remaining=false;
      for(final kind in kinds) {
        final pool=fresh[kind]!;
        var cursor=cursors[kind]!;
        while(cursor<pool.length&&!used.add(pool[cursor].senseId)) {cursor++;}
        if(cursor<pool.length) {
          result.add(pool[cursor++]);
          remaining=true;
        }
        cursors[kind]=cursor;
      }
    }
    return List.unmodifiable(result);
  }

  List<GuidedTask> focusedPlan(GuidedFocus focus,{required List<Json> progress,
    required Set<String> saved,required int now,required int seed}) {
    if(focus.mode==GuidedFocusMode.mixed) {
      return mixedPlan(progress:progress,now:now,seed:seed,lessonId:focus.lessonId,senseId:focus.senseId,categoryId:focus.categoryId,
        saved:focus.savedOnly?saved:null,dueOnly:focus.dueOnly);
    }
    final scope=engine.scopeIds(courseId,lessonId:focus.lessonId,categoryId:focus.categoryId);
    final rows={for(final p in progress) if(p['skill']==focus.kind.name) p['sense_id']:p};
    final due=<({GuidedTask task,int at,int rank})>[], fresh=<GuidedTask>[];
    final rng=Random(seed);
    for(var i=0;i<words.length;i++) {
      final w=words[i];
      if((scope!=null&&!scope.contains(w.senseId))||(focus.savedOnly&&!saved.contains(w.senseId))||
        (focus.senseId!=null&&w.senseId!=focus.senseId)) {continue;}
      final row=rows[w.senseId];
      if(row!=null&&(row['due_at'] as int)>now) continue;
      final attempted=row!=null&&((row['correct'] as int)+(row['wrong'] as int))>0;
      if(focus.dueOnly&&!attempted) continue;
      if(focus.mode==GuidedFocusMode.tiles) {
        final tiles=graphemeTiles(w.target.headword);
        if(tiles.length>40||tiles.toSet().length<2) continue;
      }
      final task=exercise(w,focus.kind,rng);
      if(task==null) continue;
      if(attempted) {
        due.add((task:task,at:row['due_at'] as int,rank:i));
      } else {
        fresh.add(task);
      }
    }
    due.sort((a,b){
      final cmp=a.at.compareTo(b.at);
      return cmp==0?a.rank.compareTo(b.rank):cmp;
    });
    return List.unmodifiable([for(final item in due)item.task,...fresh]);
  }

  List<GuidedTask> plan({required List<Json> progress, required Set<String> exposures,
    required int now, required int seed,String? lessonId,String? categoryId}) {
    final scope=engine.scopeIds(courseId,lessonId:lessonId,categoryId:categoryId);
    final rng = Random(seed);
    final rows = {for (final p in progress) (p['sense_id'], p['skill']): p};
    final rank = {for (var i=0;i<words.length;i++) words[i].senseId:i};
    final encountered={...exposures,...progress.map((p)=>p['sense_id'] as String)};
    final due = <({GuidedTask task,int at,bool weak})>[];
    final fresh = <GuidedTask>[], next = <GuidedTask>[], teachOnly = <GuidedTask>[];
    for (final word in words) {
      if(scope!=null&&!scope.contains(word.senseId))continue;
      final seen = encountered.contains(word.senseId);
      final kinds = [GuidedKind.recognition, GuidedKind.listening, GuidedKind.production];
      final available = <GuidedTask>[];
      for(final kind in kinds) {
        final task = exercise(word,kind,rng);
        if(task != null) available.add(task);
      }
      if (!seen) {
        if(available.isEmpty) {
          teachOnly.add(GuidedTask(word.senseId,GuidedKind.teach));
        } else {
          fresh.add(available.first);
        }
        continue;
      }
      for (final task in available) {
        final p = rows[(word.senseId,task.kind.name)];
        if (p != null && (p['due_at'] as int) <= now) {
          due.add((task:task,at:p['due_at'] as int,
            weak:(p['wrong'] as int)>0 && (p['box'] as int)<=1));
        }
      }
      // Advance to an untested skill only after successful recall on the
      // preceding eligible skill (or after exposure if no skill tried yet).
      for (final task in available) {
        final p=rows[(word.senseId,task.kind.name)];
        if (p == null) {
          next.add(task);
          break;
        }
        if ((p['correct'] as int)==0 || (p['box'] as int)==0) break;
      }
    }
    due.sort((a,b) {
      var c=a.at.compareTo(b.at);
      if(c==0) c=rank[a.task.senseId]!.compareTo(rank[b.task.senseId]!);
      if(c==0) c=a.task.kind.index.compareTo(b.task.kind.index);
      return c;
    });
    final selected=<GuidedTask>[], used=<String>{};
    void take(Iterable<GuidedTask> source,int count) {
      var remaining=count;
      for(final task in source) {
        if(remaining==0) break;
        if(used.add(task.senseId)) {
          selected.add(task);
          remaining--;
        }
      }
    }
    take(due.where((x)=>x.weak).map((x)=>x.task),2);
    take(due.map((x)=>x.task),3);
    take(next,2);
    final newTasks=<GuidedTask>[];
    final newLimit=selected.isEmpty ? 5 : 3;
    for(final task in fresh) {
      if(newTasks.length==newLimit) break;
      if(used.add(task.senseId)) newTasks.add(task);
    }
    final instruction = [
      for(final task in newTasks) GuidedTask(task.senseId,GuidedKind.teach),
      ...teachOnly.take(newLimit-newTasks.length),
    ];
    return List.unmodifiable([...instruction,...selected,...newTasks]);
  }
}

final class GuidedSession {
  final String id;
  final int revision, cursor, xp, correct, skipped,combo;
  final List<GuidedTask> tasks;
  final GuidedStage stage;
  final Outcome? feedback;

  GuidedSession({required this.id,required this.revision,required List<GuidedTask> tasks,
    this.cursor=0,this.stage=GuidedStage.prompt,this.feedback,this.xp=0,this.correct=0,this.skipped=0,this.combo=0})
    : tasks=List.unmodifiable(tasks) {
    requireData(tasks.isNotEmpty && cursor>=0 && cursor<=tasks.length &&
      (stage==GuidedStage.complete)==(cursor==tasks.length),
      'Invalid guided cursor');
  }

  GuidedTask get current => tasks[cursor];
  bool get complete => stage==GuidedStage.complete;
  int get questions => tasks.where((t)=>t.kind!=GuidedKind.teach).length;
  Json toJson()=> {'version':1,'tasks':tasks.map((t)=>t.toJson()).toList(),
    'cursor':cursor,'stage':stage.name,'feedback':feedback?.name,
    'xp':xp,'correct':correct,'skipped':skipped,'combo':combo};
  factory GuidedSession.fromRow(Json row) {
    final j=jsonMap(jsonDecode(row['payload'] as String));
    requireData(j['version']==1,'Unsupported guided checkpoint');
    return GuidedSession(id:stableId(row['session_id']),revision:nonnegative(row['revision'],'revision'),
      tasks:records(j,'tasks').map(GuidedTask.fromJson).toList(),
      cursor:nonnegative(j['cursor'],'cursor'),stage:GuidedStage.values.byName(j['stage'] as String),
      feedback:j['feedback']==null?null:Outcome.values.byName(j['feedback'] as String),
      xp:nonnegative(j['xp'],'xp'),correct:nonnegative(j['correct'],'correct'),skipped:nonnegative(j['skipped'],'skipped'),combo:nonnegative(j['combo']??0,'combo'));
  }
}

/// All UI changes use compare-and-swap checkpoints. No mutable XP counters
/// outside the atomic event transaction, and no learning event for exposure,
/// skip, revealing feedback or a missing cue.
final class GuidedLearning {
  final V3Database database;
  final MultilingualEngine engine;
  final String profileId,courseId;
  final int Function() clock;
  final Random random;
  final GuidedFocus? focus;
  final DateTime? dailyDate;
  final String? guidedLessonId,guidedCategoryId;
  late final _planner=GuidedPlanner(engine,courseId);
  GuidedLearning({required this.database,required this.engine,required this.profileId,required this.courseId,
    int Function()? clock,Random? random,this.focus,this.dailyDate,this.guidedLessonId,this.guidedCategoryId})
    : assert([focus,dailyDate,if(guidedLessonId!=null||guidedCategoryId!=null)1].where((v)=>v!=null).length<=1),clock=clock??(()=>DateTime.now().millisecondsSinceEpoch),random=random??Random.secure();

  String? get _scopeKey => dailyDate==null?(focus?.key??
    (guidedLessonId==null&&guidedCategoryId==null?null:canonicalJson({if(guidedLessonId!=null)'guidedLesson':guidedLessonId,if(guidedCategoryId!=null)'guidedCategory':guidedCategoryId}))):canonicalJson({
    'daily':dailyDate!.toLocal().toIso8601String().substring(0,10),
  });
  int get _dailySeed => '$courseId:${_scopeKey!}'.codeUnits.fold<int>(1,(value,code)=>(value*31+code)&0x7fffffff);

  Future<GuidedSession?> load() async {
    final row=await database.guidedCheckpoint(profileId,courseId,scope:_scopeKey);
    return row==null?null:GuidedSession.fromRow(row);
  }

  Set<String>? get _currentScope=>engine.scopeIds(courseId,
    lessonId:focus?.lessonId??guidedLessonId,categoryId:focus?.categoryId??guidedCategoryId);

  /// Scope and cue validity are checked again after a signed catalog change.
  /// Never grade a stale saved prompt merely because its checkpoint exists.
  bool taskAvailable(GuidedTask task) {
    final scope=_currentScope;
    if(!engine.hasWord(courseId,task.senseId)||(scope!=null&&!scope.contains(task.senseId))||
      (focus?.senseId!=null&&focus!.senseId!=task.senseId)) {return false;}
    return task.kind==GuidedKind.teach||_planner.taskAllowed(task);
  }

  Future<GuidedSession?> start({bool next=false}) async {
    // Fail closed if an old signed category/lesson is no longer in the course.
    _currentScope;
    final current=await load();
    if(current!=null&&(dailyDate!=null||!current.complete||!next)) return current;
    final planner=_planner;
    final progress=await database.courseProgress(profileId,courseId);
    final selection=focus;
    final tasks=dailyDate!=null?planner.mixedPlan(progress:progress,now:clock(),seed:_dailySeed)
      .take(10).toList():selection==null?planner.plan(
      progress:progress,exposures:await database.guidedExposures(profileId,courseId),
      now:clock(),seed:random.nextInt(1<<31),lessonId:guidedLessonId,categoryId:guidedCategoryId):planner.focusedPlan(selection,
      progress:progress,saved:selection.savedOnly
        ?(await database.savedSenses(profileId,courseId)).toSet():const {},
      now:clock(),seed:random.nextInt(1<<31)).take(10).toList();
    if(tasks.isEmpty) return null;
    final id='guided-${clock()}-${random.nextInt(1<<31)}-${random.nextInt(1<<31)}';
    final session=GuidedSession(id:id,revision:(current?.revision??-1)+1,tasks:tasks);
    await database.writeGuidedCheckpoint(profile:profileId,course:courseId,session:id,
      expectedRevision:current?.revision,payload:session.toJson(),scope:_scopeKey);
    return load();
  }

  Future<GuidedSession> _write(GuidedSession old, {
    required GuidedStage stage,int? cursor,Outcome? feedback,
    int xp=0,int correct=0,int skipped=0,int? combo,int comboBonus=0,LearningEvent? event,String? exposure,
  }) async {
    final index=cursor??old.cursor,complete=index==old.tasks.length;
    final totalCorrect=old.correct+correct,totalSkipped=old.skipped+skipped;
    final perfectBonus=complete&&old.questions>=5&&totalCorrect==old.questions&&totalSkipped==0?20:0;
    final state=GuidedSession(id:old.id,revision:old.revision+1,tasks:old.tasks,
      cursor:index,stage:complete?GuidedStage.complete:stage,
      feedback:feedback,xp:old.xp+xp+comboBonus+perfectBonus,correct:totalCorrect,skipped:totalSkipped,
      combo:combo??old.combo);
    await database.writeGuidedCheckpoint(profile:profileId,course:courseId,session:old.id,
      expectedRevision:old.revision,payload:state.toJson(),event:event,exposure:exposure,
      exposureAt:exposure==null?null:clock(),scope:_scopeKey,
      reward:GuidedRewardClaim(mode:dailyDate!=null?'daily':focus?.mode.name??'guided',
        comboBonus:comboBonus,perfectBonus:perfectBonus,completedAt:complete?clock():null));
    return (await load())!;
  }

  Future<GuidedSession> advance(GuidedSession s) {
    requireData(!s.complete,'Lesson is complete');
    if(s.current.kind==GuidedKind.teach && s.stage==GuidedStage.prompt) {
      requireData(taskAvailable(s.current),'Reviewed prompt no longer available; skip without penalty');
      return _write(s,stage:GuidedStage.prompt,cursor:s.cursor+1,exposure:s.current.senseId);
    }
    requireData(s.stage==GuidedStage.feedback||s.stage==GuidedStage.retryFeedback,'Answer not checked');
    if(s.stage==GuidedStage.feedback&&s.feedback==Outcome.incorrect) {
      return _write(s,stage:GuidedStage.retry);
    }
    return _write(s,stage:GuidedStage.prompt,cursor:s.cursor+1);
  }

  Future<GuidedSession> skipUnavailable(GuidedSession s) {
    requireData(!s.complete&&!taskAvailable(s.current),'Prompt is still available');
    final ungraded=s.stage==GuidedStage.prompt&&s.current.kind!=GuidedKind.teach;
    return _write(s,stage:GuidedStage.prompt,cursor:s.cursor+1,
      skipped:ungraded?1:0,combo:ungraded?0:s.combo);
  }

  Future<GuidedSession> skip(GuidedSession s) {
    requireData(!s.complete&&s.current.kind!=GuidedKind.teach&&
      (s.stage==GuidedStage.prompt||s.stage==GuidedStage.retry),'Cannot skip exposure or feedback');
    return _write(s,stage:GuidedStage.prompt,cursor:s.cursor+1,
      skipped:s.stage==GuidedStage.prompt&&s.current.kind!=GuidedKind.teach?1:0,
      combo:s.stage==GuidedStage.prompt?0:s.combo);
  }

  Future<GuidedSession> answer(GuidedSession s,String response,{bool cueReady=false}) async {
    requireData(!s.complete&&(s.stage==GuidedStage.prompt||s.stage==GuidedStage.retry),'Not awaiting answer');
    final task=s.current;
    requireData(task.kind!=GuidedKind.teach,'Exposure cannot be graded');
    requireData(!task.picture&&task.kind!=GuidedKind.listening||cueReady,'Required cue unavailable');
    requireData(taskAvailable(task),'Reviewed prompt no longer available; skip without penalty');
    final word=engine.word(courseId,task.senseId);
    final bool correct;
    if(task.choice) {
      requireData(task.options.contains(response),'Not an offered answer');
      correct=response==task.senseId;
    } else {
      requireData(answerKey(response).isNotEmpty,'Empty answer');
      correct=acceptsLexeme(word.target,response);
    }
    final first=s.stage==GuidedStage.prompt;
    final outcome=correct?Outcome.correct:Outcome.incorrect;
    final xp=first&&correct?10:0;
    final combo=first?(correct?s.combo+1:0):s.combo;
    final bonus=first&&correct&&combo%3==0?5:0;
    final event=LearningEvent(id:'${s.id}-${s.cursor}-${first?1:2}',profileId:profileId,
      courseId:courseId,senseId:task.senseId,sessionId:s.id,skill:task.skill,outcome:outcome,
      firstAttempt:first,timestamp:clock(),earnedXp:xp,
      cueKind:task.kind==GuidedKind.recognition&&task.picture?'picture':null);
    return _write(s,stage:first?GuidedStage.feedback:GuidedStage.retryFeedback,
      feedback:outcome,xp:xp,combo:combo,comboBonus:bonus,correct:first&&correct?1:0,event:event);
  }
}

