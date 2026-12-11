import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/clothing_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';
Word _word(String id)=>Word(id:id,label:'',text:id,kind:'word',page:0,topicId:id.split('_').first);
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('Clothing inventory is exact and geometry is finite, distinct and cached',(){
  expect(clothingOneIds,{'t049_01','t049_02','t049_03','t049_04','t049_05','t049_06','t049_07','t049_09','t049_010','t049_011','t049_012','t049_013','t049_014','t049_015','t049_116','t049_117','t049_118','t049_119','t049_120','t049_121','t049_122','t049_123','t049_124','t049_125','t049_126','t049_127','t049_128','t049_129'});
  expect(clothingTwoIds,{'t050_01','t050_02','t050_03','t050_04','t050_05','t050_06','t050_07','t050_08','t050_09','t050_010','t050_011','t050_012','t050_013','t050_014','t050_015','t050_016','t050_017','t050_018','t050_019','t050_020','t050_021','t050_022','t050_023','t050_024','t050_025','t050_026','t050_027'});
  expect(meshCollections['t049'],clothingOneIds);
  expect(meshCollections['t050'],clothingTwoIds);
  expect(meshStudyTopicIds,containsAll(['t049','t050']));
  final signatures=<String>{};
  for(final id in clothingIds){
   final w=_word(id),faces=clothingFaces(id);
   expect(hasMeshObject(w),isTrue,reason:id);
   expect(identical(faces,objectFaces(w)),isTrue,reason:id);
   expect(faces.length,greaterThan(5),reason:id);
   expect(faces.every((f)=>f.wordId==id&&f.vertices.length>=3&&f.vertices.every((v)=>v.x.isFinite&&v.y.isFinite&&v.z.isFinite)),isTrue,reason:id);
   expect(signatures.add(faces.map((f)=>f.color.toARGB32().toString()+f.vertices.map((v)=>[v.x,v.y,v.z].join(',')).join(';')).join('|')),isTrue,reason:id);
  }
  expect(clothingFaces('t049_unknown'),isEmpty);
  expect(hasMeshObject(_word('t049_unknown')),isFalse);
 });
 test('Clothing models are study only pending visual acceptance',()async{
  final repo=Repository.fromJson({'units':[{'id':'u','title':'Unit','emoji':'','color':'abcdef','topics':['t049','t050']}],
   'topics':[for(final topic in ['t049','t050']){'id':topic,'unit':'u','title':topic,'emoji':'','pages':[{'image':'p001.webp','w':100,'h':100,'book':1}],
    'words':[for(final id in clothingIds.where((id)=>id.startsWith(topic+'_'))){'id':id,'label':'','text':id,'kind':'word','page':0,'hx':.5,'hy':.5}]}]});
  expect((await PictureApprovals.load(repo)).ids.intersection(clothingIds),isEmpty);
  expect(clothingStudyNote('t049_01'),contains('waistcoat'));
 });
 testWidgets('All 55 clothing models paint',(t)async{
  for(final id in clothingIds){
   await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox.square(dimension:180,child:MeshObjectPreview(word:_word(id)))))));
   expect(t.takeException(),isNull,reason:id);
  }
 });
}
