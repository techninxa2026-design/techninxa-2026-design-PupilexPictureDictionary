import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Zero-XP word study persists across midnight without changing reward streak',() async {
    SharedPreferences.setMockInitialValues({});
    var now=DateTime(2026,12,21,23,59);
    var progress=await ProgressStore.load(clock:()=>now);
    const word=Word(id:'one',label:'1',text:'test',kind:'word',page:0,topicId:'fixture');
    progress.markSeen(word);
    final due=progress.progressOf(word.id)!.dueAt;
    expect(homeActivityStreak(progress,now),1);
    expect(progress.xp,0);
    expect(progress.streak,0);
    now=DateTime(2026,12,22,0,1);
    progress.markSeen(word);
    expect(progress.progressOf(word.id)!.dueAt,due);
    expect(progress.progressOf(word.id)!.seen,1);
    expect(homeActivityStreak(progress,now),2);
    await progress.flush();
    progress.dispose();
    progress=await ProgressStore.load(clock:()=>now);
    expect(homeActivityStreak(progress,now),2);
    expect(progress.xp,0);
    expect(progress.goalDays,isEmpty);
    now=DateTime(2026,12,23,10);
    progress.recordAnswer(word,false);
    expect(homeActivityStreak(progress,now),3);
    expect(progress.xp,0);
    final export=jsonDecode(progress.exportLocalData()) as Map<String,dynamic>;
    expect(export['format'],'pupilex-english-local-data');
    final data=export['data'] as Map<String,dynamic>;
    expect((data['stats'] as Map)['activityDays'],hasLength(3));
    expect((data['words'] as Map).containsKey(word.id),isTrue);
    expect(progress.activityDays,hasLength(3));
    await progress.resetAll();
    expect((jsonDecode(progress.exportLocalData())['data']['words'] as Map),isEmpty);
    expect(progress.activityDays,isEmpty);
    expect(homeActivityStreak(progress,now),0);
    progress.dispose();
  });
}
