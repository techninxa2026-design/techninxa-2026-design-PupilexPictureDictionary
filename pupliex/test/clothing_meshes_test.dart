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
  expect(clothingThreeIds,{'t051_01','t051_02','t051_03','t051_04','t051_05','t051_06','t051_07','t051_08','t051_09','t051_010','t051_011','t051_012','t051_013','t051_014','t051_015','t051_016','t051_017','t051_018','t051_019','t051_020','t051_021','t051_022','t051_023','t051_024','t051_025','t051_026','t051_027'});
  expect(accessoryIds,{'t052_01','t052_02','t052_05','t052_012','t052_013','t052_014','t052_015','t052_016','t052_017','t052_018','t052_019','t052_020','t052_021','t052_022','t052_023','t052_024','t052_16','t052_17','t052_18','t052_19','t052_110','t052_111','t052_125','t052_126','t052_127','t052_129','t052_130','t052_131','t052_132','t052_133','t052_134','t052_135','t052_136','t052_137','t052_138','t052_139','t052_142','t052_143'});
  expect(meshCollections['t051'],clothingThreeIds);
  expect(meshCollections['t052'],accessoryIds);
  expect(meshCollections['t049'],clothingOneIds);
  expect(meshCollections['t050'],clothingTwoIds);
  expect(meshStudyTopicIds,containsAll(['t049','t050','t051','t052']));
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
  expect(clothingFaces('t052_140'),isEmpty);
  expect(clothingFaces('t052_141'),isEmpty);
  expect(hasMeshObject(_word('t049_unknown')),isFalse);
 });
 test('Clothing models are study only pending visual acceptance',()async{
  final repo=Repository.fromJson({'units':[{'id':'u','title':'Unit','emoji':'','color':'abcdef','topics':['t049','t050','t051','t052']}],
   'topics':[for(final topic in ['t049','t050','t051','t052']){'id':topic,'unit':'u','title':topic,'emoji':'','pages':[{'image':'p001.webp','w':100,'h':100,'book':1}],
    'words':[for(final id in clothingIds.where((id)=>id.startsWith(topic+'_'))){'id':id,'label':'','text':id,'kind':'word','page':0,'hx':.5,'hy':.5}]}]});
  expect((await PictureApprovals.load(repo)).ids.intersection(clothingIds),isEmpty);
  expect(clothingStudyNote('t049_01'),contains('waistcoat'));
 });
 testWidgets('All 120 clothing models paint',(t)async{
  for(final id in clothingIds){
   await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox.square(dimension:180,child:MeshObjectPreview(word:_word(id)))))));
   expect(t.takeException(),isNull,reason:id);
  }
 });
}
