import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

import 'catalog.dart';
import 'models.dart';

typedef TransactionHook = Future<void> Function();

/// Reward metadata is committed in the same CAS as the reviewed event and
/// is independently checked against the old checkpoint and actual events.
final class GuidedRewardClaim {
  final int comboBonus,perfectBonus;
  final int? completedAt;
  final String mode;
  const GuidedRewardClaim({required this.mode,this.comboBonus=0,this.perfectBonus=0,this.completedAt});
}

abstract interface class V3Repository {
  Future<void> importCatalog(Catalog catalog);
  Future<List<Json>> lexemesFor(
    String courseId,
    String locale, {
    int limit = 50,
    int offset = 0,
  });
  Future<bool> recordEvent(LearningEvent event);
  Future<Json?> progress(
    String profileId,
    String courseId,
    String senseId,
    Skill skill,
  );
  Future<void> saveSense(
    String profileId,
    String courseId,
    String senseId,
    bool saved, {
    required int timestamp,
  });
  Future<List<String>> savedSenses(String profileId, String courseId);
}

abstract interface class FlashcardRepository {
  Future<List<Json>> flashcardReviews(String profileId,String courseId);
  Future<bool> rateFlashcard(String profileId,String courseId,String senseId,
    {required bool know,required int timestamp});
}

final class V3Database implements V3Repository,FlashcardRepository {
  static const version = 6;
  static const defaultReviewedGoal = 50;
  static const legacyCourse = 'legacy-en';
  final Database db;
  V3Database._(this.db);
  static Future<V3Database> open(DatabaseFactory factory, String path) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          for (final sql in _schema) {
            await db.execute(sql);
          }
          await db.insert('courses', {
            'id': legacyCourse,
            'source_locale': 'en',
            'target_locale': 'en',
            'payload': '{"legacy":true}',
          });
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            for (final sql in _guidedSchema) {
              await db.execute(sql);
            }
          }
          if(oldVersion<3) {
            for(final sql in _flashcardSchema) {
              await db.execute(sql);
            }
          }
          if(oldVersion<4) {
            await db.execute(_focusedGuidedSchema);
          }
          if(oldVersion<5) {
            for(final sql in _reviewedRewardSchema) {
              await db.execute(sql);
            }
          }
          if(oldVersion<6) {
            for(final sql in _reviewedRoundSchema) {
              await db.execute(sql);
            }
          }
        },
        onDowngrade: (db, oldVersion, newVersion) async {
          throw const DataViolation('Unsupported database downgrade');
        },
      ),
    );
    return V3Database._(db);
  }

  Future<void> close() => db.close();
  static const _schema = [
    'CREATE TABLE rights(id TEXT PRIMARY KEY,payload TEXT NOT NULL)',
    'CREATE TABLE categories(id TEXT PRIMARY KEY,parent_id TEXT REFERENCES categories(id) DEFERRABLE INITIALLY DEFERRED,rights_id TEXT NOT NULL REFERENCES rights(id),payload TEXT NOT NULL)',
    'CREATE TABLE concepts(id TEXT PRIMARY KEY,category_id TEXT NOT NULL REFERENCES categories(id),rights_id TEXT NOT NULL REFERENCES rights(id),payload TEXT NOT NULL)',
    'CREATE TABLE senses(id TEXT PRIMARY KEY,concept_id TEXT NOT NULL REFERENCES concepts(id),rights_id TEXT NOT NULL REFERENCES rights(id),payload TEXT NOT NULL)',
    'CREATE TABLE legacy_map(word_id TEXT PRIMARY KEY,sense_id TEXT NOT NULL REFERENCES senses(id))',
    'CREATE TABLE lexemes(id TEXT PRIMARY KEY,sense_id TEXT NOT NULL REFERENCES senses(id),locale TEXT NOT NULL,headword TEXT NOT NULL,rights_id TEXT NOT NULL REFERENCES rights(id),payload TEXT NOT NULL)',
    'CREATE INDEX lexemes_locale ON lexemes(locale,headword,id)',
    'CREATE INDEX lexemes_sense_locale ON lexemes(sense_id,locale)',
    'CREATE TABLE media(id TEXT PRIMARY KEY,sense_id TEXT REFERENCES senses(id),rights_id TEXT NOT NULL REFERENCES rights(id),revision INTEGER NOT NULL CHECK(revision>0),payload TEXT NOT NULL)',
    'CREATE TABLE scenes(id TEXT PRIMARY KEY,asset_id TEXT NOT NULL REFERENCES media(id),payload TEXT NOT NULL)',
    'CREATE TABLE catalog_packs(id TEXT NOT NULL,version TEXT NOT NULL,payload TEXT NOT NULL,PRIMARY KEY(id,version))',
    'CREATE TABLE courses(id TEXT PRIMARY KEY,source_locale TEXT NOT NULL,target_locale TEXT NOT NULL,payload TEXT NOT NULL)',
    'CREATE TABLE lessons(id TEXT PRIMARY KEY,course_id TEXT NOT NULL REFERENCES courses(id),payload TEXT NOT NULL)',
    'CREATE TABLE course_senses(course_id TEXT NOT NULL REFERENCES courses(id),sense_id TEXT NOT NULL REFERENCES senses(id),PRIMARY KEY(course_id,sense_id))',
    'CREATE TABLE profiles(id TEXT PRIMARY KEY,ui_locale TEXT NOT NULL,settings TEXT NOT NULL,legacy_rewards TEXT NOT NULL)',
    'CREATE TABLE progress(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL REFERENCES courses(id),sense_id TEXT NOT NULL REFERENCES senses(id),skill TEXT NOT NULL,seen INTEGER NOT NULL CHECK(seen>=0),correct INTEGER NOT NULL CHECK(correct>=0),wrong INTEGER NOT NULL CHECK(wrong>=0),box INTEGER NOT NULL CHECK(box BETWEEN 0 AND 5),due_at INTEGER NOT NULL,last_at INTEGER NOT NULL,PRIMARY KEY(profile_id,course_id,sense_id,skill))',
    'CREATE INDEX due_progress ON progress(profile_id,course_id,due_at,box)',
    'CREATE TABLE saved(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL REFERENCES courses(id),sense_id TEXT NOT NULL REFERENCES senses(id),saved_at INTEGER NOT NULL,PRIMARY KEY(profile_id,course_id,sense_id))',
    'CREATE TABLE events(id TEXT PRIMARY KEY,profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL REFERENCES courses(id),sense_id TEXT NOT NULL REFERENCES senses(id),skill TEXT NOT NULL,session_id TEXT NOT NULL,first_attempt INTEGER NOT NULL CHECK(first_attempt IN (0,1)),timestamp INTEGER NOT NULL,earned_xp INTEGER NOT NULL CHECK(earned_xp>=0),due_at INTEGER NOT NULL,payload TEXT NOT NULL)',
    'CREATE UNIQUE INDEX first_event ON events(profile_id,course_id,sense_id,skill,session_id) WHERE first_attempt=1',
    'CREATE TABLE activity(profile_id TEXT NOT NULL REFERENCES profiles(id),day TEXT NOT NULL,PRIMARY KEY(profile_id,day))',
    'CREATE TABLE legacy_import(profile_id TEXT PRIMARY KEY REFERENCES profiles(id),sha256 TEXT NOT NULL UNIQUE,raw TEXT NOT NULL,recovery TEXT,imported_at INTEGER NOT NULL)',
    'CREATE TABLE legacy_words(profile_id TEXT NOT NULL REFERENCES profiles(id),word_id TEXT NOT NULL,sense_id TEXT REFERENCES senses(id),payload TEXT NOT NULL,PRIMARY KEY(profile_id,word_id))',
    'CREATE TABLE installed_packs(id TEXT NOT NULL,version TEXT NOT NULL,path TEXT NOT NULL,manifest TEXT NOT NULL,PRIMARY KEY(id,version))',
    'CREATE TABLE active_packs(id TEXT PRIMARY KEY,version TEXT NOT NULL,FOREIGN KEY(id,version) REFERENCES installed_packs(id,version))',
    ..._guidedSchema,
    ..._flashcardSchema,
    _focusedGuidedSchema,
    ..._reviewedRewardSchema,
    ..._reviewedRoundSchema,
  ];

  static const _guidedSchema = [
    'CREATE TABLE guided_sessions(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL REFERENCES courses(id),revision INTEGER NOT NULL,session_id TEXT NOT NULL,payload TEXT NOT NULL,PRIMARY KEY(profile_id,course_id))',
    'CREATE TABLE guided_exposure(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL,sense_id TEXT NOT NULL,PRIMARY KEY(profile_id,course_id,sense_id),FOREIGN KEY(course_id,sense_id) REFERENCES course_senses(course_id,sense_id))',
  ];

  static const _focusedGuidedSchema =
    'CREATE TABLE focused_guided_sessions(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL REFERENCES courses(id),scope_key TEXT NOT NULL,revision INTEGER NOT NULL,session_id TEXT NOT NULL,payload TEXT NOT NULL,PRIMARY KEY(profile_id,course_id,scope_key))';

  static const _reviewedRewardSchema=[
    'CREATE TABLE reviewed_goal_preferences(profile_id TEXT PRIMARY KEY REFERENCES profiles(id),daily_goal INTEGER NOT NULL CHECK(daily_goal BETWEEN 1 AND 1000))',
    'CREATE TABLE course_goal_days(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL REFERENCES courses(id),day TEXT NOT NULL,goal_xp INTEGER NOT NULL CHECK(goal_xp BETWEEN 1 AND 1000),reached_at INTEGER NOT NULL CHECK(reached_at>=0),PRIMARY KEY(profile_id,course_id,day))',
    'CREATE INDEX reviewed_events_course_time ON events(profile_id,course_id,timestamp)',
  ];

  static const _reviewedRoundSchema=[
    "CREATE TABLE reviewed_bonus_events(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL REFERENCES courses(id),session_id TEXT NOT NULL,award_key TEXT NOT NULL,kind TEXT NOT NULL CHECK(kind IN ('combo','perfect')),earned_xp INTEGER NOT NULL CHECK(earned_xp IN (5,20)),timestamp INTEGER NOT NULL CHECK(timestamp>=0),PRIMARY KEY(profile_id,course_id,session_id,award_key))",
    'CREATE INDEX reviewed_bonus_course_time ON reviewed_bonus_events(profile_id,course_id,timestamp)',
    'CREATE TABLE reviewed_round_results(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL REFERENCES courses(id),session_id TEXT NOT NULL,mode TEXT NOT NULL,planned INTEGER NOT NULL CHECK(planned>0),attempted INTEGER NOT NULL CHECK(attempted>0),correct INTEGER NOT NULL CHECK(correct>=0),skipped INTEGER NOT NULL CHECK(skipped>=0),perfect INTEGER NOT NULL CHECK(perfect IN (0,1)),completed_at INTEGER NOT NULL CHECK(completed_at>=0),PRIMARY KEY(profile_id,course_id,session_id))',
  ];

  static String _dayKey(DateTime date)=>date.toIso8601String().substring(0,10);
  static DateTime _dayStart(DateTime date)=>DateTime(date.year,date.month,date.day);

  Future<int> _reviewedGoal(DatabaseExecutor tx,String profile) async {
    final rows=await tx.query('reviewed_goal_preferences',columns:['daily_goal'],
      where:'profile_id=?',whereArgs:[profile]);
    return (rows.firstOrNull?['daily_goal'] as int?)??defaultReviewedGoal;
  }

  Future<int> _dayXp(DatabaseExecutor tx,String profile,String course,int timestamp) async {
    final date=DateTime.fromMillisecondsSinceEpoch(timestamp);
    final start=_dayStart(date).millisecondsSinceEpoch;
    final rows=await tx.rawQuery('SELECT COALESCE(SUM(earned_xp),0) AS xp FROM events '
      'WHERE profile_id=? AND course_id=? AND timestamp>=? AND timestamp<=?',
      [profile,course,start,timestamp]);
    final bonus=await tx.rawQuery('SELECT COALESCE(SUM(earned_xp),0) AS xp FROM reviewed_bonus_events '
      'WHERE profile_id=? AND course_id=? AND timestamp>=? AND timestamp<=?',
      [profile,course,start,timestamp]);
    return (rows.single['xp'] as int)+(bonus.single['xp'] as int);
  }

  Future<void> _markReviewedGoal(DatabaseExecutor tx,String profile,String course,int timestamp,int goal) async {
    final day=_dayKey(DateTime.fromMillisecondsSinceEpoch(timestamp));
    final previous=await tx.query('course_goal_days',columns:['day'],
      where:'profile_id=? AND course_id=? AND day=?',whereArgs:[profile,course,day]);
    if(previous.isNotEmpty)return;
    if(await _dayXp(tx,profile,course,timestamp)<goal)return;
    await tx.insert('course_goal_days',{'profile_id':profile,'course_id':course,
      'day':day,'goal_xp':goal,'reached_at':timestamp},conflictAlgorithm:ConflictAlgorithm.ignore);
  }

  /// Store a profile's current learning target. Only today can be newly
  /// achieved by changing the target; earlier thresholds remain immutable.
  Future<void> setReviewedDailyGoal(String profile,int goal,{required int timestamp}) =>
    db.transaction((tx) async {
      requireData(goal>=1&&goal<=1000&&timestamp>=0,'Invalid reviewed daily goal');
      final known=await tx.query('profiles',columns:['id'],where:'id=?',whereArgs:[profile]);
      requireData(known.isNotEmpty,'Unknown profile');
      await tx.insert('reviewed_goal_preferences',{'profile_id':profile,'daily_goal':goal},
        conflictAlgorithm:ConflictAlgorithm.replace);
      final start=_dayStart(DateTime.fromMillisecondsSinceEpoch(timestamp)).millisecondsSinceEpoch;
      final courses=await tx.query('events',distinct:true,columns:['course_id'],
        where:'profile_id=? AND course_id<>? AND timestamp>=? AND timestamp<=?',
        whereArgs:[profile,legacyCourse,start,timestamp]);
      for(final row in courses) {
        await _markReviewedGoal(tx,profile,row['course_id'] as String,timestamp,goal);
      }
    });

  /// Read a consistent earned-reward snapshot. Activity is profile-local;
  /// XP and achieved-goal days are independently scoped to each course.
  Future<({int goal,int totalXp,Map<String,int> xpByDay,Set<String> activeDays,Set<String> goalDays})>
    reviewedRewards(String profile,String course,{required DateTime now}) => db.transaction((tx) async {
      requireData(course!=legacyCourse,'Select a reviewed course');
      final date=now.toLocal(),start=DateTime(date.year,date.month,date.day-13);
      final total=await tx.rawQuery('SELECT COALESCE(SUM(earned_xp),0) AS xp FROM events '
        'WHERE profile_id=? AND course_id=?',[profile,course]);
      final bonusTotal=await tx.rawQuery('SELECT COALESCE(SUM(earned_xp),0) AS xp FROM reviewed_bonus_events '
        'WHERE profile_id=? AND course_id=?',[profile,course]);
      final recent=[
        for(final table in ['events','reviewed_bonus_events'])
          ...await tx.query(table,columns:['timestamp','earned_xp'],
            where:'profile_id=? AND course_id=? AND timestamp>=? AND timestamp<=?',
            whereArgs:[profile,course,start.millisecondsSinceEpoch,date.millisecondsSinceEpoch]),
      ];
      final xp=<String,int>{};
      for(final row in recent) {
        final day=_dayKey(DateTime.fromMillisecondsSinceEpoch(row['timestamp'] as int));
        xp[day]=(xp[day]??0)+(row['earned_xp'] as int);
      }
      final activities=await tx.query('activity',columns:['day'],where:'profile_id=?',whereArgs:[profile]);
      final goals=await tx.query('course_goal_days',columns:['day'],
        where:'profile_id=? AND course_id=?',whereArgs:[profile,course]);
      return (goal:await _reviewedGoal(tx,profile),totalXp:(total.single['xp'] as int)+(bonusTotal.single['xp'] as int),
        xpByDay:Map<String,int>.unmodifiable(xp),
        activeDays:Set<String>.unmodifiable(activities.map((r)=>r['day'] as String)),
        goalDays:Set<String>.unmodifiable(goals.map((r)=>r['day'] as String)));
    });

  static const _flashcardSchema=[
    'CREATE TABLE flashcard_reviews(profile_id TEXT NOT NULL REFERENCES profiles(id),course_id TEXT NOT NULL,sense_id TEXT NOT NULL,box INTEGER NOT NULL CHECK(box BETWEEN 0 AND 5),due_at INTEGER NOT NULL CHECK(due_at>=0),last_at INTEGER NOT NULL CHECK(last_at>=0),PRIMARY KEY(profile_id,course_id,sense_id),FOREIGN KEY(course_id,sense_id) REFERENCES course_senses(course_id,sense_id))',
    'CREATE INDEX due_flashcards ON flashcard_reviews(profile_id,course_id,due_at,box)',
  ];

  @override
  Future<List<Json>> flashcardReviews(String profileId,String courseId) =>
    db.query('flashcard_reviews',where:'profile_id=? AND course_id=?',
      whereArgs:[profileId,courseId],columns:['sense_id','box','due_at','last_at'],orderBy:'due_at,sense_id');

  /// Self-ratings schedule reminders but never create graded events or XP.
  /// An early "know" cannot climb the Leitner boxes, while "again" can
  /// deliberately request a sooner reminder. The learned skill history is
  /// still determined only by verified exercises.
  @override
  Future<bool> rateFlashcard(String profileId,String courseId,String senseId,
      {required bool know,required int timestamp}) => db.transaction((tx) async {
    requireData(timestamp>=0,'Invalid flashcard rating timestamp');
    await _assertCourseSense(tx,courseId,senseId);
    await _assertReviewedStudyWord(tx,courseId,senseId);
    final key=[profileId,courseId,senseId];
    final rows=await tx.query('flashcard_reviews',where:'profile_id=? AND course_id=? AND sense_id=?',whereArgs:key);
    final previous=rows.firstOrNull;
    requireData(previous==null||timestamp>=(previous['last_at'] as int),'Out-of-order flashcard rating');
    if(know&&previous!=null&&(previous['due_at'] as int)>timestamp) return false;
    final box=know?math.min(5,((previous?['box'] as int?)??0)+1):0;
    final due=timestamp+[10,1440,4320,10080,20160,43200][box]*60000;
    await tx.insert('flashcard_reviews',{'profile_id':profileId,'course_id':courseId,
      'sense_id':senseId,'box':box,'due_at':due,'last_at':timestamp},
      conflictAlgorithm:ConflictAlgorithm.replace);
    await tx.insert('guided_exposure',{'profile_id':profileId,'course_id':courseId,'sense_id':senseId},
      conflictAlgorithm:ConflictAlgorithm.ignore);
    await tx.insert('activity',{'profile_id':profileId,
      'day':_dayKey(DateTime.fromMillisecondsSinceEpoch(timestamp))},
      conflictAlgorithm:ConflictAlgorithm.ignore);
    return true;
  });

  Future<Json?> guidedCheckpoint(String profile, String course, {String? scope}) async {
    final rows = await db.query(scope==null?'guided_sessions':'focused_guided_sessions',
      where: scope==null?'profile_id=? AND course_id=?':'profile_id=? AND course_id=? AND scope_key=?',
      whereArgs: [profile, course, if(scope!=null) scope]);
    return rows.isEmpty ? null : rows.single;
  }

  Future<Set<String>> guidedExposures(String profile, String course) async =>
    (await db.query('guided_exposure', columns: ['sense_id'],
      where: 'profile_id=? AND course_id=?', whereArgs: [profile, course]))
      .map((r) => r['sense_id'] as String).toSet();

  Future<List<Json>> courseProgress(String profile, String course) =>
    db.query('progress', where: 'profile_id=? AND course_id=?',
      whereArgs: [profile, course]);

  /// Read-only, single-transaction local report. Raw answers, content
  /// lexemes, rights records, signing keys and profile metadata are excluded.
  /// This is an activity report, not a restorative database backup.
  Future<Json> exportCourseProgress(String profile, String course) =>
    db.transaction((tx) async {
      requireData(course != legacyCourse,'Select a multilingual course');
      final known = await tx.query('courses',where:'id=?',whereArgs:[course]);
      requireData(known.isNotEmpty,'Unknown course');
      final profileRows=await tx.query('profiles',columns:['id'],where:'id=?',whereArgs:[profile]);
      requireData(profileRows.isNotEmpty,'Unknown profile');
      Future<List<Json>> scoped(String table,{List<String>? columns,String? orderBy}) =>
        tx.query(table,columns:columns,where:'profile_id=? AND course_id=?',
          whereArgs:[profile,course],orderBy:orderBy);
      final events=await scoped('events',
        columns:['sense_id','skill','first_attempt','timestamp','earned_xp','due_at','payload'],
        orderBy:'timestamp,id');
      return {
        'format':'pupilex-course-progress-report',
        'schemaVersion':1,
        'courseId':course,
        'sourceLocale':known.single['source_locale'],
        'targetLocale':known.single['target_locale'],
        'exportedAt':DateTime.now().toUtc().toIso8601String(),
        'progress':await scoped('progress',columns:['sense_id','skill','seen','correct','wrong','box','due_at','last_at'],orderBy:'sense_id,skill'),
        'events': [
          for(final event in events) {
            for(final entry in event.entries)
              if(entry.key!='payload') entry.key:entry.value,
            'outcome':jsonMap(jsonDecode(event['payload'] as String))['correctness'],
          },
        ],
        'saved':await scoped('saved',columns:['sense_id','saved_at'],orderBy:'sense_id'),
        'exposure':await scoped('guided_exposure',columns:['sense_id'],orderBy:'sense_id'),
        'flashcardReviews':await scoped('flashcard_reviews',columns:['sense_id','box','due_at','last_at'],orderBy:'sense_id'),
        'dailyGoal':await _reviewedGoal(tx,profile),
        'goalDays':await scoped('course_goal_days',columns:['day','goal_xp','reached_at'],orderBy:'day'),
        'bonusRewards':await scoped('reviewed_bonus_events',columns:['kind','earned_xp','timestamp'],orderBy:'timestamp'),
        'rounds':await scoped('reviewed_round_results',columns:['mode','planned','attempted','correct','skipped','perfect','completed_at'],orderBy:'completed_at'),
      };
    });

  /// Reset only this profile's selected multilingual course. Shared activity,
  /// profile preferences, English dictionary history and installed packs remain.
  Future<void> resetCourseProgress(String profile, String course) =>
    db.transaction((tx) async {
      requireData(course != legacyCourse,'Select a multilingual course');
      requireData((await tx.query('courses',columns:['id'],where:'id=?',
        whereArgs:[course])).isNotEmpty,'Unknown course');
      requireData((await tx.query('profiles',columns:['id'],where:'id=?',
        whereArgs:[profile])).isNotEmpty,'Unknown profile');
      for (final table in ['guided_sessions','focused_guided_sessions','guided_exposure','flashcard_reviews','course_goal_days','reviewed_bonus_events','reviewed_round_results','saved','events','progress']) {
        await tx.delete(table,where:'profile_id=? AND course_id=?',whereArgs:[profile,course]);
      }
    });

  Future<void> _insertRoundBonus(DatabaseExecutor tx,String profile,String course,String session,
    String key,String kind,int xp,int timestamp) async {
    requireData((kind=='combo'&&xp==5)||(kind=='perfect'&&xp==20),'Invalid round bonus');
    final existing=await tx.query('reviewed_bonus_events',columns:['award_key'],
      where:'profile_id=? AND course_id=? AND session_id=? AND award_key=?',
      whereArgs:[profile,course,session,key]);
    requireData(existing.isEmpty,'Round bonus already awarded');
    await tx.insert('reviewed_bonus_events',{'profile_id':profile,'course_id':course,
      'session_id':session,'award_key':key,'kind':kind,'earned_xp':xp,'timestamp':timestamp});
    await _markReviewedGoal(tx,profile,course,timestamp,await _reviewedGoal(tx,profile));
  }

  Future<void> _recordGuidedRewards(DatabaseExecutor tx,String profile,String course,String session,
    Json previous,Json next,LearningEvent? event,GuidedRewardClaim reward) async {
    requireData({'guided','daily','mixed','listening','typing','tiles'}.contains(reward.mode),'Invalid guided reward mode');
    final before=nonnegative(previous['combo']??0,'previous combo');
    final oldCursor=nonnegative(previous['cursor'],'previous cursor');
    final cursor=nonnegative(next['cursor'],'cursor');
    final priorTasks=records(previous,'tasks');
    final skippedPrompt=event==null&&previous['stage']=='prompt'&&cursor>oldCursor&&
      oldCursor<priorTasks.length&&priorTasks[oldCursor]['kind']!='teach';
    final combo=event?.firstAttempt==true?(event!.outcome==Outcome.correct?before+1:0)
      :(skippedPrompt?0:before);
    final expectedCombo=event?.firstAttempt==true&&event!.outcome==Outcome.correct&&combo%3==0?5:0;
    requireData(nonnegative(next['combo']??0,'combo')==combo&&reward.comboBonus==expectedCombo,
      'Invalid reviewed combo reward');
    if(expectedCombo>0) {
      requireData(event!.earnedXp==10,'Combo requires an earned first-attempt recall');
      await _insertRoundBonus(tx,profile,course,session,'combo-$oldCursor','combo',expectedCombo,event.timestamp);
    }
    var perfectBonus=0;
    if(next['stage']=='complete') {
      final completed=reward.completedAt;
      requireData(completed!=null&&completed>=0&&cursor==priorTasks.length,'Invalid completion time or cursor');
      final tasks=priorTasks.where((task)=>task['kind']!='teach').toList();
      final rows=await tx.query('events',columns:['sense_id','skill','payload','earned_xp'],
        where:'profile_id=? AND course_id=? AND session_id=? AND first_attempt=1',whereArgs:[profile,course,session]);
      requireData(rows.length<=tasks.length&&rows.every((row)=>tasks.any((task)=>
        task['sense']==row['sense_id']&&task['kind']==row['skill'])),'Round contains unexpected attempts');
      final correct=rows.where((row)=>jsonMap(jsonDecode(row['payload'] as String))['correctness']=='correct').length;
      final skipped=tasks.length-rows.length;
      requireData(correct==next['correct']&&skipped==next['skipped'],'Invalid reviewed round result');
      final perfect=tasks.isNotEmpty&&correct==tasks.length&&skipped==0;
      perfectBonus=perfect&&tasks.length>=5?20:0;
      requireData(reward.perfectBonus==perfectBonus,'Invalid perfect round bonus');
      if(rows.isNotEmpty) {
        await tx.insert('reviewed_round_results',{'profile_id':profile,'course_id':course,
          'session_id':session,'mode':reward.mode,'planned':tasks.length,'attempted':rows.length,
          'correct':correct,'skipped':skipped,'perfect':perfect?1:0,'completed_at':completed});
      }
      if(perfectBonus>0) {
        requireData(rows.every((row)=>row['earned_xp']==10),'Perfect bonus requires earned first attempts');
        await _insertRoundBonus(tx,profile,course,session,'perfect','perfect',perfectBonus,completed!);
      }
    } else {
      requireData(reward.completedAt==null&&reward.perfectBonus==0,'Round is not complete');
    }
    requireData(nonnegative(next['xp'],'xp')==nonnegative(previous['xp'],'previous xp')+
      (event?.earnedXp??0)+expectedCombo+perfectBonus,'Invalid reviewed round XP');
  }

  /// A checkpoint and its optional event/exposure commit as one transaction.
  /// A stale UI or another open route cannot replay an answer or replace a
  /// newer checkpoint. The caller reloads the saved state on conflict.
  Future<bool> writeGuidedCheckpoint({
    required String profile, required String course, required String session,
    required int? expectedRevision, required Json payload,
    LearningEvent? event, String? exposure, int? exposureAt,
    String? scope, GuidedRewardClaim? reward, TransactionHook? beforeCommit,
  }) => db.transaction((tx) async {
    requireData(scope==null||(scope.isNotEmpty&&scope.length<=1024),'Invalid focused practice scope');
    final table=scope==null?'guided_sessions':'focused_guided_sessions';
    final rows = await tx.query(table,
      where: scope==null?'profile_id=? AND course_id=?':'profile_id=? AND course_id=? AND scope_key=?',
      whereArgs: [profile, course, if(scope!=null) scope]);
    final prior = rows.firstOrNull;
    if (prior?['revision'] != expectedRevision) return false;
    if (prior != null && prior['session_id'] != session) {
      requireData(jsonMap(jsonDecode(prior['payload'] as String))['stage'] == 'complete',
        'Cannot replace an active guided session');
    }
    if (event != null) {
      requireData(event.profileId == profile && event.courseId == course &&
        event.sessionId == session && event.outcome != Outcome.ungraded,
        'Event does not belong to guided checkpoint');
      requireData(await _recordEvent(tx, event),
        'Guided task is no longer due; skip without penalty');
    }
    if (exposure != null) {
      await _assertCourseSense(tx, course, exposure);
      final timestamp=exposureAt??event?.timestamp;
      requireData(timestamp!=null&&timestamp>=0,'Missing exposure activity timestamp');
      await tx.insert('guided_exposure', {'profile_id': profile,
        'course_id': course, 'sense_id': exposure},
        conflictAlgorithm: ConflictAlgorithm.ignore);
      final day=DateTime.fromMillisecondsSinceEpoch(timestamp!).toIso8601String().substring(0,10);
      await tx.insert('activity',{'profile_id':profile,'day':day},
        conflictAlgorithm:ConflictAlgorithm.ignore);
    }
    if(reward!=null) {
      requireData(prior!=null&&prior['session_id']==session,'Missing round checkpoint');
      await _recordGuidedRewards(tx,profile,course,session,jsonMap(jsonDecode(prior!['payload'] as String)),payload,event,reward);
    }
    await tx.insert(table, {'profile_id': profile,
      'course_id': course, if(scope!=null) 'scope_key': scope, 'session_id': session,
      'revision': (expectedRevision ?? -1) + 1, 'payload': canonicalJson(payload)},
      conflictAlgorithm: ConflictAlgorithm.replace);
    if (beforeCommit != null) await beforeCommit();
    return true;
  });


  Future<void> _immutable(
    DatabaseExecutor tx,
    String table,
    Json row, {
    String where = 'id = ?',
    List<Object?>? args,
  }) async {
    final old = await tx.query(
      table,
      where: where,
      whereArgs: args ?? [row['id']],
    );
    if (old.isNotEmpty) {
      requireData(
        row.entries.every((e) => old.single[e.key] == e.value),
        'Conflicting stable identity in $table',
      );
      return;
    }
    await tx.insert(table, row);
  }

  @override
  Future<void> importCatalog(Catalog input) async {
    await db.transaction((tx) => importCatalogInto(tx, input));
  }

  /// Caller owns the transaction, including any pack activation pointer.
  Future<void> importCatalogInto(DatabaseExecutor tx, Catalog input) async {
    // Revalidate a detached snapshot at the persistence boundary.
    final c = Catalog.parse(jsonMap(jsonDecode(jsonEncode(input.source))));
      for (final row in records(c.source, 'rights')) {
        await _immutable(tx, 'rights', {
          'id': row['rightsId'],
          'payload': jsonEncode(row),
        });
      }
      for (final row in records(c.source, 'categories')) {
        await _immutable(tx, 'categories', {
          'id': row['categoryId'],
          'parent_id': row['parentId'],
          'rights_id': row['rightsId'],
          'payload': jsonEncode(row),
        });
      }
      for (final row in records(c.source, 'concepts')) {
        await _immutable(tx, 'concepts', {
          'id': row['conceptId'],
          'category_id': row['categoryId'],
          'rights_id': row['rightsId'],
          'payload': jsonEncode(row),
        });
      }
      for (final row in records(c.source, 'senses')) {
        await _immutable(tx, 'senses', {
          'id': row['senseId'],
          'concept_id': row['conceptId'],
          'rights_id': row['rightsId'],
          'payload': jsonEncode(row),
        });
      }
      for (final e in c.legacyMap.entries) {
        await _immutable(
          tx,
          'legacy_map',
          {'word_id': e.key, 'sense_id': e.value},
          where: 'word_id = ?',
          args: [e.key],
        );
      }
      for (final row in records(c.source, 'lexemes')) {
        await _immutable(tx, 'lexemes', {
          'id': row['lexemeId'],
          'sense_id': row['senseId'],
          'locale': row['locale'],
          'headword': row['headword'],
          'rights_id': row['rightsId'],
          'payload': jsonEncode(row),
        });
      }
      for (final row in records(c.source, 'media')) {
        await _immutable(tx, 'media', {
          'id': row['assetId'],
          'sense_id': row['senseId'],
          'rights_id': row['rightsId'],
          'revision': row['revision'],
          'payload': jsonEncode(row),
        });
      }
      for (final row in records(c.source, 'scenes')) {
        await _immutable(tx, 'scenes', {
          'id': row['sceneId'],
          'asset_id': row['assetId'],
          'payload': jsonEncode(row),
        });
      }
      for (final row in records(c.source, 'packs')) {
        await _immutable(
          tx,
          'catalog_packs',
          {
            'id': row['packId'],
            'version': row['version'],
            'payload': jsonEncode(row),
          },
          where: 'id = ? AND version = ?',
          args: [row['packId'], row['version']],
        );
      }
      for (final row in records(c.source, 'courses')) {
        await _immutable(tx, 'courses', {
          'id': row['courseId'],
          'source_locale': row['sourceLocale'],
          'target_locale': row['targetLocale'],
          'payload': jsonEncode(row),
        });
      }
      for (final row in records(c.source, 'lessons')) {
        await _immutable(tx, 'lessons', {
          'id': row['lessonId'],
          'course_id': row['courseId'],
          'payload': jsonEncode(row),
        });
        for (final id in stringList(
          row['orderedSenseIds'],
          'orderedSenseIds',
        )) {
          await tx.insert('course_senses', {
            'course_id': row['courseId'],
            'sense_id': id,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }
  }

  Future<void> createProfile(
    String id, {
    String uiLocale = 'en',
    Json settings = const {},
  }) async {
    stableId(id);
    localeTag(uiLocale);
    await db.transaction(
      (tx) => _immutable(tx, 'profiles', {
        'id': id,
        'ui_locale': uiLocale,
        'settings': jsonEncode(settings),
        'legacy_rewards': '{}',
      }),
    );
  }

  @override
  Future<List<Json>> lexemesFor(
    String courseId,
    String locale, {
    int limit = 50,
    int offset = 0,
  }) async {
    requireData(limit > 0 && limit <= 200 && offset >= 0, 'Invalid pagination');
    final courses = await db.query(
      'courses',
      where: 'id = ?',
      whereArgs: [courseId],
    );
    requireData(
      courses.isNotEmpty &&
          [
            courses.first['source_locale'],
            courses.first['target_locale'],
          ].contains(locale),
      'Locale not in course',
    );
    final rows = await db.rawQuery(
      'SELECT l.payload FROM lexemes l JOIN course_senses cs ON cs.sense_id=l.sense_id WHERE cs.course_id=? AND l.locale=? ORDER BY l.headword,l.id LIMIT ? OFFSET ?',
      [courseId, locale, limit, offset],
    );
    return rows
        .map((r) => jsonMap(jsonDecode(r['payload'] as String)))
        .toList(growable: false);
  }

  static const _key =
      'profile_id = ? AND course_id = ? AND sense_id = ? AND skill = ?';

  @override
  Future<Json?> progress(
    String profileId,
    String courseId,
    String senseId,
    Skill skill,
  ) async {
    final rows = await db.query(
      'progress',
      where: _key,
      whereArgs: [profileId, courseId, senseId, skill.name],
    );
    return rows.isEmpty ? null : rows.single;
  }

  Future<void> _assertCourseSense(
    DatabaseExecutor tx,
    String course,
    String sense,
  ) async {
    final rows = await tx.query(
      'course_senses',
      where: 'course_id = ? AND sense_id = ?',
      whereArgs: [course, sense],
      limit: 1,
    );
    requireData(rows.isNotEmpty, 'Sense not in course');
  }

  // Catalog storage is permitted for pending review, but new multilingual
  // learning events require an approved course and explicitly supported
  // per-lesson sense/skill. Legacy migration inserts historical rows directly.
  Future<Course> _assertReviewedStudyWord(DatabaseExecutor tx,String courseId,String senseId) async {
    requireData(courseId!=legacyCourse,'Legacy progress is migration-only');
    final courses=await tx.query('courses',where:'id=?',whereArgs:[courseId]);
    requireData(courses.length==1,'Unknown learning course');
    final course=Course.fromJson(jsonMap(jsonDecode(courses.single['payload'] as String)));
    requireData(course.reviewStatus=='approved','Course is not approved');
    Future<bool> rightsApproved(Object? id) async {
      final row=await tx.query('rights',where:'id=?',whereArgs:[id]);
      return row.length==1&&jsonMap(jsonDecode(row.single['payload'] as String))['reviewStatus']=='approved';
    }
    final senses=await tx.query('senses',where:'id=?',whereArgs:[senseId]);
    requireData(senses.length==1&&jsonMap(jsonDecode(senses.single['payload'] as String))['reviewStatus']=='approved'&&
      await rightsApproved(senses.single['rights_id']),'Sense is not approved');
    for(final locale in [course.sourceLocale,course.targetLocale]) {
      final lexemes=await tx.query('lexemes',where:'sense_id=? AND locale=?',whereArgs:[senseId,locale]);
      var approved=0;
      for(final lexeme in lexemes) {
        if(jsonMap(jsonDecode(lexeme['payload'] as String))['reviewStatus']=='approved'&&
          await rightsApproved(lexeme['rights_id'])) {
          approved++;
        }
      }
      requireData(approved==1,'Missing or ambiguous approved lexeme');
    }
    return course;
  }

  Future<void> _assertEventEligibility(DatabaseExecutor tx, LearningEvent e) async {
    requireData(e.skill!=Skill.legacyComposite,'Legacy progress is migration-only');
    final course=await _assertReviewedStudyWord(tx,e.courseId,e.senseId);
    requireData(course.capabilities.contains(e.skill.name),'Course skill is not approved');
    final lessons = await tx.query('lessons', where: 'course_id=?', whereArgs: [e.courseId]);
    requireData(lessons.any((row) {
      final lesson = jsonMap(jsonDecode(row['payload'] as String));
      return course.lessonIds.contains(lesson['lessonId']) &&
        stringList(lesson['orderedSenseIds'], 'lesson senses').contains(e.senseId) &&
        stringList(lesson['capabilities'], 'lesson skills').contains(e.skill.name);
    }), 'Sense skill is not approved');
  }

  @override
  Future<bool> recordEvent(LearningEvent e) => db.transaction((tx) => _recordEvent(tx, e));

  Future<bool> _recordEvent(DatabaseExecutor tx, LearningEvent e) async {
    final payload = canonicalJson(e.toJson());
    final prior = await tx.query('events', where: 'id = ?', whereArgs: [e.id]);
    if (prior.isNotEmpty) {
      requireData(
        prior.single['payload'] == payload,
        'Event ID reused with changed payload',
      );
      return false;
    }
    await _assertCourseSense(tx, e.courseId, e.senseId);
    await _assertEventEligibility(tx, e);
    requireData(e.earnedXp <= 10,'Course event reward exceeds first-attempt limit');
    final ids = [e.profileId, e.courseId, e.senseId, e.skill.name];
    final old = await tx.query('progress', where: _key, whereArgs: ids);
    final p = old.isEmpty ? <String, Object?>{} : old.single;
    final earlier = await tx.query(
      'events',
      where: 'profile_id=? AND course_id=? AND sense_id=? AND skill=? AND session_id=? AND first_attempt=1',
      whereArgs: [...ids, e.sessionId],
      limit: 1,
    );
    requireData(
      e.firstAttempt ? earlier.isEmpty : earlier.isNotEmpty,
      'Invalid first attempt/retry ordering',
    );
    var box = (p['box'] as int?) ?? 0,
        seen = (p['seen'] as int?) ?? 0,
        correct = (p['correct'] as int?) ?? 0,
        wrong = (p['wrong'] as int?) ?? 0;
    var due = (p['due_at'] as int?) ?? 0, last = (p['last_at'] as int?) ?? 0;
    requireData(e.timestamp >= last, 'Out-of-order learning event');
    // An independently reopened word or another unfinished lesson cannot
    // farm rewards by repeating a skill before its scheduled recall.
    if (e.firstAttempt && due > e.timestamp && e.outcome != Outcome.ungraded) {
      return false;
    }
    if (e.firstAttempt) {
      seen++;
      last = e.timestamp;
      if (e.outcome == Outcome.correct) {
        correct++;
        box = math.min(5, box + 1);
        due = last + [10, 1440, 4320, 10080, 20160, 43200][box] * 60000;
      } else if (e.outcome == Outcome.incorrect) {
        wrong++;
        box = math.max(0, box - 1);
        due = last + 600000;
      } else if (due == 0) {
        due = last + 600000;
      }
      await tx.insert('progress', {
        'profile_id': e.profileId,
        'course_id': e.courseId,
        'sense_id': e.senseId,
        'skill': e.skill.name,
        'seen': seen,
        'correct': correct,
        'wrong': wrong,
        'box': box,
        'due_at': due,
        'last_at': last,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await tx.insert('events', {
      'id': e.id,
      'profile_id': e.profileId,
      'course_id': e.courseId,
      'sense_id': e.senseId,
      'skill': e.skill.name,
      'session_id': e.sessionId,
      'first_attempt': e.firstAttempt ? 1 : 0,
      'timestamp': e.timestamp,
      'earned_xp': e.earnedXp,
      'due_at': due,
      'payload': payload,
    });
    final day = DateTime.fromMillisecondsSinceEpoch(e.timestamp)
        .toIso8601String()
        .substring(0, 10);
    await tx.insert('activity', {
      'profile_id': e.profileId,
      'day': day,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    if(e.earnedXp>0) {
      await _markReviewedGoal(tx,e.profileId,e.courseId,e.timestamp,await _reviewedGoal(tx,e.profileId));
    }
    return true;
  }

  @override
  Future<void> saveSense(
    String profileId,
    String courseId,
    String senseId,
    bool saved, {
    required int timestamp,
  }) async {
    nonnegative(timestamp, 'savedAt');
    await db.transaction((tx) async {
      await _assertCourseSense(tx, courseId, senseId);
      if (saved) {
        await tx.insert('saved', {
          'profile_id': profileId,
          'course_id': courseId,
          'sense_id': senseId,
          'saved_at': timestamp,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      } else {
        await tx.delete(
          'saved',
          where: 'profile_id=? AND course_id=? AND sense_id=?',
          whereArgs: [profileId, courseId, senseId],
        );
      }
    });
  }

  @override
  Future<List<String>> savedSenses(String profileId, String courseId) async =>
      (await db.query(
        'saved',
        columns: ['sense_id'],
        where: 'profile_id=? AND course_id=?',
        whereArgs: [profileId, courseId],
        orderBy: 'saved_at DESC,sense_id',
      )).map((x) => x['sense_id'] as String).toList();

  /// Explicit one-time cutover only. Source preferences remain untouched.
  /// An unmapped or ambiguous legacy entry stays in legacy_words losslessly.
  Future<bool> migrateLegacy({
    required String profileId,
    required String raw,
    String? recovery,
    required int importedAt,
    TransactionHook? beforeCommit,
  }) async {
    stableId(profileId);
    nonnegative(importedAt, 'importedAt');
    final hash = sha256.convert(utf8.encode(raw)).toString();
    final source = jsonMap(jsonDecode(raw));
    requireData(
      source['schemaVersion'] == null || source['schemaVersion'] == 1,
      'Unsupported legacy schema',
    );
    final settings = jsonMap(source['profile'] ?? <String, dynamic>{});
    final rewards = jsonMap(source['stats'] ?? <String, dynamic>{});
    final words = jsonMap(source['words'] ?? <String, dynamic>{});
    return db.transaction((tx) async {
      final prior = await tx.query(
        'legacy_import',
        where: 'profile_id=?',
        whereArgs: [profileId],
      );
      if (prior.isNotEmpty) {
        requireData(
          prior.single['sha256'] == hash && prior.single['raw'] == raw,
          'Legacy source changed after cutover; manual reconciliation required',
        );
        return false;
      }
      requireData(
        (await tx.query(
          'legacy_import',
          where: 'sha256=?',
          whereArgs: [hash],
        )).isEmpty,
        'Legacy source already imported under another profile',
      );
      requireData(
        (await tx.query(
          'profiles',
          where: 'id=?',
          whereArgs: [profileId],
        )).isEmpty,
        'Profile already exists before legacy migration',
      );
      await tx.insert('profiles', {
        'id': profileId,
        'ui_locale': 'en',
        'settings': jsonEncode(settings),
        'legacy_rewards': jsonEncode(rewards),
      });
      final maps = await tx.query('legacy_map');
      final lookup = {
        for (final row in maps)
          row['word_id'] as String: row['sense_id'] as String,
      };
      final counts = <String, int>{};
      for (final key in words.keys) {
        final id = lookup[key];
        if (id != null) {
          counts[id] = (counts[id] ?? 0) + 1;
        }
      }
      for (final e in words.entries) {
        stableId(e.key);
        final p = jsonMap(e.value);
        int v(String k) => nonnegative(p[k] ?? 0, k);
        final box = v('b');
        requireData(
          box <= 5 && {0, 1}.contains(v('st')),
          'Invalid legacy mastery/star',
        );
        final seen = v('s'),
            correct = v('c'),
            wrong = v('w'),
            due = v('d'),
            last = v('l');
        final mapped = lookup[e.key],
            sense = mapped != null && counts[mapped] == 1 ? mapped : null;
        await tx.insert('legacy_words', {
          'profile_id': profileId,
          'word_id': e.key,
          'sense_id': sense,
          'payload': jsonEncode(p),
        });
        if (sense != null) {
          await tx.insert('course_senses', {
            'course_id': legacyCourse,
            'sense_id': sense,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
          await tx.insert('progress', {
            'profile_id': profileId,
            'course_id': legacyCourse,
            'sense_id': sense,
            'skill': Skill.legacyComposite.name,
            'seen': seen,
            'correct': correct,
            'wrong': wrong,
            'box': box,
            'due_at': due,
            'last_at': last,
          });
          if (v('st') == 1) {
            await tx.insert('saved', {
              'profile_id': profileId,
              'course_id': legacyCourse,
              'sense_id': sense,
              'saved_at': last,
            });
          }
        }
      }
      final rows = await tx.query(
        'legacy_words',
        where: 'profile_id=?',
        whereArgs: [profileId],
      );
      requireData(
        rows.length == words.length &&
            rows.every((r) => jsonEncode(words[r['word_id']]) == r['payload']),
        'Legacy readback mismatch',
      );
      final profile = (await tx.query(
        'profiles',
        where: 'id=?',
        whereArgs: [profileId],
      )).single;
      requireData(
        profile['settings'] == jsonEncode(settings) &&
            profile['legacy_rewards'] == jsonEncode(rewards),
        'Legacy profile readback mismatch',
      );
      await tx.insert('legacy_import', {
        'profile_id': profileId,
        'sha256': hash,
        'raw': raw,
        'recovery': recovery,
        'imported_at': importedAt,
      });
      if (beforeCommit != null) {
        await beforeCommit();
      }
      return true;
    });
  }

  Future<Json?> legacyBackup(String profileId) async {
    final rows = await db.query(
      'legacy_import',
      where: 'profile_id=?',
      whereArgs: [profileId],
    );
    return rows.isEmpty ? null : rows.single;
  }

  Future<List<Json>> unmappedLegacy(String profileId) => db.query(
    'legacy_words',
    where: 'profile_id=? AND sense_id IS NULL',
    whereArgs: [profileId],
    orderBy: 'word_id',
  );
}


