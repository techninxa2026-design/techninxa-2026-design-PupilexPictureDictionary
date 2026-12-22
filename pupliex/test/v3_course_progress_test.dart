import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/database.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_progress.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;

void main() {
  test('Reviewed skill scope, exposure, due and saved counts stay separate', () {
    final engine=MultilingualEngine.fromCatalog(Catalog.parse(approvedDirectFixture()),
      verifiedActivePacks:{'fixture-pack@1.0.0'});
    Json row(String sense,String skill,int correct,int wrong)=>{'sense_id':sense,
      'skill':skill,'correct':correct,'wrong':wrong,'seen':1,'due_at':100};
    final summary=CourseProgressSummary.calculate(engine,'en-es',
      progress:[
        row('bank-finance','production',1,0),
        row('bank-river','listening',1,0), // No reviewed listening capability.
        row('bank-river','speech',0,0), // Ungraded exposure only.
      ],exposures:{'bank-river','not-in-course'},
      saved:{'bank-finance','not-in-course'},now:200);
    expect(summary.words,2);
    expect(summary.exposed,2);
    expect(summary.saved,1);
    expect(summary.actionableDue,1);
    expect(summary.blockedDue,1);
    final production=summary.skills.firstWhere((s)=>s.skill==Skill.production);
    expect(production.eligible,2);
    expect(production.attempted,1);
    expect(production.recalled,1);
    expect(summary.skills.firstWhere((s)=>s.skill==Skill.speech).attempted,0);
    expect(summary.skills.firstWhere((s)=>s.skill==Skill.scene).eligible,0);
    expect(engine.search('en-es','bank',senseIds:{'bank-river'}).single.senseId,'bank-river');
    expect(engine.search('en-es','',senseIds:{}),isEmpty);
    expect(engine.search('en-es','bank',senseIds:{'bank-river'},offset:1),isEmpty);
  });

  test('Local course progress export is scoped and strips raw answers',() async {
    sqfliteFfiInit();
    final db=await V3Database.open(databaseFactoryFfi,inMemoryDatabasePath);
    try {
      await db.importCatalog(Catalog.parse(approvedDirectFixture()));
      await db.createProfile('first-profile');
      await db.createProfile('second-profile');
      Future<bool> event(String id,String profile,String course,String sense,String response,{int xp=10})=>
        db.recordEvent(LearningEvent(id:id,profileId:profile,courseId:course,
          senseId:sense,sessionId:'session-$id',skill:Skill.production,
          outcome:Outcome.correct,firstAttempt:true,timestamp:1,earnedXp:xp,response:response));
      expect(await event('one','first-profile','en-es','bank-finance','private-typed-answer'),isTrue);
      expect(await event('other-course','first-profile','en-bn','bank-river','other-answer'),isTrue);
      expect(await event('other-profile','second-profile','en-es','bank-river','other-private-answer'),isTrue);
      await expectLater(event('inflated','first-profile','en-es','bank-river','no',xp:999),
        throwsA(isA<DataViolation>()));
      await db.saveSense('first-profile','en-es','bank-finance',true,timestamp:1);
      await db.saveSense('first-profile','en-bn','bank-river',true,timestamp:1);
      final report=await db.exportCourseProgress('first-profile','en-es');
      expect(report['format'],'pupilex-course-progress-report');
      expect(report['courseId'],'en-es');
      expect(records(report,'progress').single['sense_id'],'bank-finance');
      expect(records(report,'events').single['outcome'],'correct');
      expect(records(report,'saved').single['sense_id'],'bank-finance');
      final encoded=jsonEncode(report);
      for(final unwanted in ['private-typed-answer','other-answer','other-private-answer',
        'first-profile','second-profile','bank-river','session-one','payload']) {
        expect(encoded, isNot(contains(unwanted)));
      }
      expect((await db.db.query('events')).length,3);
      for(final table in ['guided_exposure','guided_sessions']) {
        for(final pair in [('first-profile','en-es'),('first-profile','en-bn'),('second-profile','en-es')]) {
          await db.db.insert(table,{'profile_id':pair.$1,'course_id':pair.$2,
            if(table=='guided_exposure') 'sense_id':'bank-river',
            if(table=='guided_sessions') ...{'revision':1,'session_id':'fixture','payload':'{}'},
          });
        }
      }
      final activity=await db.db.query('activity');
      final courses=await db.db.query('courses');
      await expectLater(db.resetCourseProgress('first-profile',V3Database.legacyCourse),
        throwsA(isA<DataViolation>()));
      await expectLater(db.resetCourseProgress('missing-profile','en-es'),
        throwsA(isA<DataViolation>()));
      expect((await db.db.query('events')).length,3);
      await db.resetCourseProgress('first-profile','en-es');
      for(final table in ['events','progress','saved','guided_exposure','guided_sessions']) {
        expect(await db.db.query(table,where:'profile_id=? AND course_id=?',
          whereArgs:['first-profile','en-es']),isEmpty);
        expect(await db.db.query(table,where:'profile_id=? AND course_id=?',
          whereArgs:['first-profile','en-bn']),isNotEmpty);
      }
      for(final table in ['events','progress','guided_exposure','guided_sessions']) {
        expect(await db.db.query(table,where:'profile_id=? AND course_id=?',
          whereArgs:['second-profile','en-es']),isNotEmpty);
      }
      expect(await db.db.query('activity'),activity);
      expect((await db.db.query('profiles')).length,2);
      expect(await db.db.query('courses'),courses);
    } finally {
      await db.close();
    }
  });
}
