import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/worlds/native_model_review.dart';
import 'package:pupliex/screens/memory_match_screen.dart';
import 'package:pupliex/screens/topic_screen.dart';
Repository demo()=>Repository.fromJson({'units':[{'id':'u','title':'Test','emoji':'x','color':'6755D8','topics':['t099','t031']}],
 'topics':[{'id':'t099','unit':'u','title':'Test sea life','emoji':'x','pages':[{'image':'p001.webp','w':100,'h':100,'book':1}],
 'words':[for(final e in {'t099_04':'octopus','t099_05':'eel','t099_010':'squid','t099_011':'fish','t099_012':'swordfish','t099_013':'flatfish'}.entries)
 {'id':e.key,'label':'1','text':e.value,'kind':'word','page':0}]},
 {'id':'t031','unit':'u','title':'Test provisional','emoji':'x','pages':[{'image':'p002.webp','w':100,'h':100,'book':2}],
 'words':[{'id':'t031_017','label':'1','text':'tone','kind':'word','page':0}]}]});
Map<String,dynamic> entry(Word w)=>{'id':w.id,'fingerprint':nativeReviewFingerprint(w)};
Map<String,dynamic> manifest(List<Object?> entries)=>{'version':1,'entries':entries};
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('Native review requires exact label and mesh fingerprint, rejects duplicate, stale and provisional IDs',(){
 final repo=demo(),word=repo.word('t099_04')!;
 final good=entry(word);expect(good['fingerprint'],matches(RegExp(r'^[0-9a-f]{8}$')));
 expect(readNativeReview(manifest([good]),repo),{word.id});
 expect(readNativeReview(manifest([]),repo),isEmpty);
 expect(()=>readNativeReview({...manifest([good]),'draft':true},repo),throwsFormatException);
 expect(()=>readNativeReview(manifest([{...good,'reviewed':false}]),repo),throwsFormatException);
 expect(()=>readNativeReview(manifest([good,good]),repo),throwsFormatException);
 expect(()=>readNativeReview(manifest([{'id':word.id,'fingerprint':'00000000'}]),repo),throwsFormatException);
 expect(()=>readNativeReview(manifest([{'id':'unknown','fingerprint':'00000000'}]),repo),throwsFormatException);
 expect(nativeReviewFingerprint(repo.word('t031_017')!),isNull);
 expect(()=>readNativeReview(manifest([{'id':'t031_017','fingerprint':'00000000'}]),repo),throwsFormatException);
 final changed=Word(id:word.id,label:word.label,text:'different label',kind:word.kind,page:word.page,topicId:word.topicId);
 expect(nativeReviewFingerprint(changed),isNot(good['fingerprint']));
 });
 test('Reviewed new models unlock picture, find, lightning and memory without opening unreviewed models or unsupported scene hunt',()async{
 SharedPreferences.setMockInitialValues({});
 final store=await ProgressStore.load(),repo=demo(),words=repo.topic('t099').words;
 try{
 final ids=readNativeReview(manifest(words.map(entry).toList()),repo);
 final engine=SessionBuilder(repo,store,approvedPictures:ids,meshArt:true,nativeArt:true,audioAvailable:false,rnd:Random(3));
 expect(engine.make(QType.pictureQuiz,words.first),isNotNull);
 expect(engine.make(QType.wordToPicture,words.first)!.options.length,4);
 expect(engine.make(QType.trueFalse,words.first),isNotNull);
 expect(engine.make(QType.sceneHunt,words.first),isNull);
 expect(engine.visual(repo.word('t031_017')!),isFalse);
 expect(memoryDeck(words,ids,meshOnly:true).length,12);
 expect(visualPracticeBlock(PracticeKind.memory,repo,words,ids),isNull);
 expect(visualPracticeBlock(PracticeKind.memory,repo,words,{words.first.id}),isNotNull);
 expect(visualPracticeBlock(PracticeKind.find,repo,words,{words.first.id}),isNotNull);
 expect(visualPracticeBlock(PracticeKind.find,repo,words,ids),isNull);
 expect(visualPracticeBlock(PracticeKind.scene,repo,words,ids),isNotNull);
 expect(visualPracticeBlock(PracticeKind.listen,repo,words,{}),isNull);
 expect(memoryDeck(words,{},meshOnly:true),isEmpty);
 final blocked=SessionBuilder(repo,store,meshArt:true,nativeArt:true,audioAvailable:false);
 expect(blocked.make(QType.pictureQuiz,words.first),isNull);
 }finally{await store.flush();store.dispose();}
 });
}
