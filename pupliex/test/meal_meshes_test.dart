import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/meal_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id)=>Word(id:id,label:'',text:id,kind:'word',page:0,topicId:'t046');
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('Fast food has exact source inventory and distinct finite cached geometry',(){
  expect(fastFoodIds,{'t046_01','t046_02','t046_03','t046_04','t046_05','t046_06','t046_07','t046_08','t046_09','t046_010','t046_011','t046_012','t046_013','t046_014','t046_015','t046_016','t046_017','t046_018','t046_019','t046_020','t046_021','t046_022','t046_023','t046_024','t046_025','t046_026'});
  expect(meshCollections['t046'],fastFoodIds);
  expect(meshStudyTopicIds,contains('t046'));
  final signatures=<String>{};
  for(final id in fastFoodIds){
   final w=_word(id),faces=mealFaces(id);
   expect(hasMeshObject(w),isTrue,reason:id);
   expect(identical(faces,objectFaces(w)),isTrue,reason:id);
   expect(faces.length,greaterThan(20),reason:id);
   expect(faces.every((f)=>f.wordId==id&&f.vertices.length>=3&&f.vertices.every((v)=>v.x.isFinite&&v.y.isFinite&&v.z.isFinite)),isTrue,reason:id);
   expect(signatures.add(faces.map((f)=>f.color.toARGB32().toString()+f.vertices.map((v)=>[v.x,v.y,v.z].join(',')).join(';')).join('|')),isTrue,reason:id);
  }
  expect(mealFaces('t046_unknown'),isEmpty);
  expect(hasMeshObject(_word('t046_unknown')),isFalse);
 });
 test('Fast food examples remain study only until visual acceptance',()async{
  final repo=Repository.fromJson({'units':[{'id':'u','title':'Unit','emoji':'','color':'abcdef','topics':['t046']}],
   'topics':[{'id':'t046','unit':'u','title':'Fast Food','emoji':'','pages':[{'image':'p001.webp','w':100,'h':100,'book':1}],
    'words':[for(final id in fastFoodIds){'id':id,'label':'','text':id,'kind':'word','page':0}]}]});
  expect((await PictureApprovals.load(repo)).ids.intersection(fastFoodIds),isEmpty);
 });
 testWidgets('All 26 food models paint in previews',(t)async{
  for(final id in fastFoodIds){
   await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox.square(dimension:180,child:MeshObjectPreview(word:_word(id)))))));
   expect(t.takeException(),isNull,reason:id);
  }
 });
}
