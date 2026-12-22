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
    await progress.resetAll();
    expect(progress.activityDays,isEmpty);
    expect(homeActivityStreak(progress,now),0);
    progress.dispose();
  });
}
