import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'repository.dart';

String dayKey(DateTime d)=>'${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

class WordProgress {
  int box,correct,wrong,seen,dueAt,lastAt;
  bool starred;
  WordProgress({this.box=0,this.correct=0,this.wrong=0,this.seen=0,this.dueAt=0,this.lastAt=0,this.starred=false});
  bool get mastered=>box>=4;
  bool get isNew=>seen==0;
  Map<String,dynamic> toJson()=>{'b':box,'c':correct,'w':wrong,'s':seen,'d':dueAt,'l':lastAt,'st':starred?1:0};
  factory WordProgress.fromJson(Map<String,dynamic> j)=>WordProgress(
    box:((j['b']??0) as int).clamp(0,5).toInt(),correct:(j['c']??0) as int,
    wrong:(j['w']??0) as int,seen:(j['s']??0) as int,dueAt:(j['d']??0) as int,
    lastAt:(j['l']??0) as int,starred:j['st']==1);
}
class BadgeDef {
  final String id,emoji,title,desc;
  const BadgeDef(this.id,this.emoji,this.title,this.desc);
}
const badgeDefs=[
  BadgeDef('first','🌱','First Steps','Finish your first lesson'),
  BadgeDef('words25','📘','Word Collector','Meet 25 words'),
  BadgeDef('words100','📚','Bookworm','Meet 100 words'),
  BadgeDef('words500','🏛️','Walking Dictionary','Meet 500 words'),
  BadgeDef('master10','⭐','Rising Star','Master 10 words'),
  BadgeDef('master50','🌟','Word Wizard','Master 50 words'),
  BadgeDef('streak3','🔥','On Fire','Learn 3 days in a row'),
  BadgeDef('streak7','🚀','Unstoppable','Learn 7 days in a row'),
  BadgeDef('streak30','👑','Legend','Learn 30 days in a row'),
  BadgeDef('perfect','🎯','Sharpshooter','Perfect lesson'),
  BadgeDef('speaker','🎤','Great Speaker','Pass 10 speech checks'),
  BadgeDef('explorer','🧭','Explorer','Open 10 topics'),
  BadgeDef('xp1000','💎','Diamond Learner','Earn 1,000 XP')
];

/// Source-derived local store. Phase 3 will finalize the scheduling and rewards.
class ProgressStore extends ChangeNotifier {
  static const _key='pupilex.v1.state';
  static const _intervalsMin=[5,1440,4320,10080,20160,43200];
  final SharedPreferences _prefs;
  final Map<String,WordProgress> _wp={};
  Future<void> _pending=Future.value();
  bool onboarded=false,haptics=true,autoSpeak=true;
  String name='',avatar='🦊';
  int dailyGoal=50;
  double ttsRate=.45,ttsPitch=1;
  ThemeMode themeMode=ThemeMode.system;
  int xp=0,streak=0,bestStreak=0,sessions=0,perfectSessions=0,speakPass=0;
  String? lastActive,lastTopicId;
  final Map<String,int> xpByDay={};
  final Set<String> badges={},topicsOpened={};
  Object? saveError;
  ProgressStore._(this._prefs);

  static Future<ProgressStore> load()async{
    final prefs=await SharedPreferences.getInstance();
    final s=ProgressStore._(prefs),raw=prefs.getString(_key);
    if(raw!=null){
      try{s._restore(jsonDecode(raw) as Map<String,dynamic>);}
      catch(_){return ProgressStore._(prefs);}
    }
    s._refreshStreak();return s;
  }
  void _restore(Map<String,dynamic> j){
    final p=(j['profile']??{}) as Map<String,dynamic>,s=(j['stats']??{}) as Map<String,dynamic>;
    onboarded=(p['onboarded']??false) as bool;name=(p['name']??'') as String;avatar=(p['avatar']??'🦊') as String;
    dailyGoal=((p['goal']??50) as int).clamp(1,1000).toInt();
    ttsRate=((p['rate']??.45) as num).toDouble().clamp(.1,1.0).toDouble();
    ttsPitch=((p['pitch']??1.0) as num).toDouble().clamp(.5,2.0).toDouble();
    themeMode=ThemeMode.values[((p['theme']??0) as int).clamp(0,2).toInt()];
    haptics=(p['haptics']??true) as bool;autoSpeak=(p['auto']??true) as bool;
    xp=max(0,(s['xp']??0) as int);streak=(s['streak']??0) as int;bestStreak=(s['best']??0) as int;
    lastActive=s['last'] as String?;sessions=(s['sessions']??0) as int;perfectSessions=(s['perfect']??0) as int;
    speakPass=(s['speak']??0) as int;lastTopicId=s['lastTopic'] as String?;
    xpByDay.addAll(Map<String,int>.from((s['byDay']??{}) as Map));
    badges.addAll(List<String>.from((s['badges']??[]) as List));
    topicsOpened.addAll(List<String>.from((s['opened']??[]) as List));
    ((j['words']??{}) as Map<String,dynamic>).forEach((k,v)=>_wp[k]=WordProgress.fromJson(v as Map<String,dynamic>));
  }
  Map<String,dynamic> _toJson()=>{'schemaVersion':1,'profile':{
    'onboarded':onboarded,'name':name,'avatar':avatar,'goal':dailyGoal,'rate':ttsRate,'pitch':ttsPitch,
    'theme':themeMode.index,'haptics':haptics,'auto':autoSpeak},
    'stats':{'xp':xp,'streak':streak,'best':bestStreak,'last':lastActive,'sessions':sessions,'perfect':perfectSessions,
    'speak':speakPass,'lastTopic':lastTopicId,'byDay':xpByDay,'badges':badges.toList(),'opened':topicsOpened.toList()},
    'words':_wp.map((k,v)=>MapEntry(k,v.toJson()))};
  void _changed(){
    final snapshot=jsonEncode(_toJson());
    _pending=_pending.then((_)async{
      try{if(!await _prefs.setString(_key,snapshot))throw StateError('Preference write failed');saveError=null;}
      catch(e){saveError=e;}
    });
    notifyListeners();
  }
  Future<void> flush()=>_pending;
  void completeOnboarding({required String name,required String avatar,required int goal}){
    this.name=name.trim();this.avatar=avatar;dailyGoal=goal.clamp(1,1000).toInt();onboarded=true;_changed();
  }
  void updateSettings({String? name,String? avatar,int? goal,double? rate,double? pitch,ThemeMode? theme,bool? haptics,bool? autoSpeak}){
    if(name!=null)this.name=name.trim();if(avatar!=null)this.avatar=avatar;if(goal!=null)dailyGoal=goal.clamp(1,1000).toInt();
    if(rate!=null)ttsRate=rate.clamp(.1,1.0).toDouble();if(pitch!=null)ttsPitch=pitch.clamp(.5,2.0).toDouble();
    if(theme!=null)themeMode=theme;if(haptics!=null)this.haptics=haptics;if(autoSpeak!=null)this.autoSpeak=autoSpeak;_changed();
  }
  Future<void> resetAll()async{_wp.clear();xp=0;streak=0;bestStreak=0;lastActive=null;xpByDay.clear();badges.clear();
    topicsOpened.clear();sessions=0;perfectSessions=0;speakPass=0;lastTopicId=null;_changed();await flush();}
  WordProgress? progressOf(String wordId)=>_wp[wordId];
  int boxOf(String wordId)=>_wp[wordId]?.box??0;
  bool isStarred(String wordId)=>_wp[wordId]?.starred??false;
  void toggleStar(Word w){final p=_wp.putIfAbsent(w.id,WordProgress.new);p.starred=!p.starred;_changed();}
  void markSeen(Word w){final p=_wp.putIfAbsent(w.id,WordProgress.new);if(p.seen==0){
    p.seen=1;p.lastAt=DateTime.now().millisecondsSinceEpoch;p.dueAt=p.lastAt+_intervalsMin[0]*60000;_changed();}}
  void recordAnswer(Word w,bool correct){
    final p=_wp.putIfAbsent(w.id,WordProgress.new);final now=DateTime.now().millisecondsSinceEpoch;p.seen++;p.lastAt=now;
    if(correct){p.correct++;p.box=min(5,p.box+1);}else{p.wrong++;p.box=max(0,p.box-1);}
    p.dueAt=now+_intervalsMin[p.box]*60000;_changed();
  }
  void openTopic(String topicId){lastTopicId=topicId;topicsOpened.add(topicId);_changed();}
  int get wordsSeen=>_wp.values.where((p)=>p.seen>0).length;
  int get wordsMastered=>_wp.values.where((p)=>p.mastered).length;
  List<Word> dueWords(Repository repo,{int limit=1000}){
    final now=DateTime.now().millisecondsSinceEpoch,out=<Word>[];
    _wp.forEach((id,p){final w=repo.word(id);if(p.seen>0&&p.dueAt<=now&&w!=null)out.add(w);});
    out.sort((a,b)=>_wp[a.id]!.box.compareTo(_wp[b.id]!.box));return out.take(limit).toList();
  }
  List<Word> weakWords(Repository repo,{int limit=20}){
    final list=<MapEntry<Word,double>>[];
    _wp.forEach((id,p){final w=repo.word(id);if(p.wrong>0&&w!=null)list.add(MapEntry(w,(p.wrong-p.correct*.5)+(5-p.box)));});
    list.sort((a,b)=>b.value.compareTo(a.value));return list.take(limit).map((e)=>e.key).toList();
  }
  List<Word> starredWords(Repository repo)=>repo.allWords.where((w)=>isStarred(w.id)).toList();
  ({int mastered,int seen,int total}) topicStats(Topic t){
    var m=0,s=0;for(final w in t.words){final p=_wp[w.id];if(p==null)continue;if(p.seen>0)s++;if(p.mastered)m++;}
    return(mastered:m,seen:s,total:t.words.length);
  }
  double topicFraction(Topic t){if(t.words.isEmpty)return 0;final st=topicStats(t);return(st.mastered+(st.seen-st.mastered)*.4)/st.total;}
  double unitFraction(Repository repo,Unit u){final ts=repo.topicsOf(u).where((t)=>t.words.isNotEmpty).toList();return ts.isEmpty?0:ts.map(topicFraction).reduce((a,b)=>a+b)/ts.length;}
  int get todayXp=>xpByDay[dayKey(DateTime.now())]??0;
  bool get goalReached=>todayXp>=dailyGoal;
  void _refreshStreak(){final now=DateTime.now();if(lastActive!=dayKey(now)&&lastActive!=dayKey(DateTime(now.year,now.month,now.day-1)))streak=0;}
  void addXp(int amount){if(amount<=0)return;final now=DateTime.now(),today=dayKey(DateTime.now());
    xp+=amount;xpByDay[today]=(xpByDay[today]??0)+amount;
    if(lastActive!=today){streak=lastActive==dayKey(DateTime(now.year,now.month,now.day-1))?streak+1:1;
      lastActive=today;bestStreak=max(streak,bestStreak);}_changed();
  }
  int get level=>max(1,((1+sqrt(1+xp/25))/2).floor());
  int get xpForLevel=>100*level*(level-1);
  int get xpForNext=>100*(level+1)*level;
  double get levelFraction=>((xp-xpForLevel)/(xpForNext-xpForLevel)).clamp(0.0,1.0).toDouble();
  String get levelTitle{const t=['Seedling','Explorer','Word Hunter','Chatterbox','Storyteller','Wordsmith','Scholar','Linguist','Maestro','Legend'];return t[min(level-1,t.length-1)];}
  void finishSession({required bool perfect}){sessions++;if(perfect)perfectSessions++;_changed();}
  void addSpeakPass(){speakPass++;_changed();}
  List<BadgeDef> checkBadges(){
    final eligible=<String,bool>{'first':sessions>=1,'words25':wordsSeen>=25,'words100':wordsSeen>=100,'words500':wordsSeen>=500,
      'master10':wordsMastered>=10,'master50':wordsMastered>=50,'streak3':bestStreak>=3,'streak7':bestStreak>=7,
      'streak30':bestStreak>=30,'perfect':perfectSessions>=1,'speaker':speakPass>=10,'explorer':topicsOpened.length>=10,'xp1000':xp>=1000};
    final unlocked=badgeDefs.where((b)=>eligible[b.id]==true&&badges.add(b.id)).toList();if(unlocked.isNotEmpty)_changed();return unlocked;
  }
}
