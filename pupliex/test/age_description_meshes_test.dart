import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/age_description_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id)=>Word(id:id,label:'',text:id,kind:'word',page:0,topicId:'t016');
String _signature(List<MeshFace> faces)=>faces.map((f)=>'${f.color.toARGB32()}:${f.vertices.map((v)=>'${v.x},${v.y},${v.z}').join(';')}').join('|');

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('22 age and physical-description IDs have distinct registered finite geometry',(){
    expect(ageDescriptionMeshIds,{for(var i=1;i<=22;i++)'t016_0$i'});
    expect(meshCollections['t016'],ageDescriptionMeshIds);
    expect(meshStudyTopicIds,contains('t016'));
    final signatures=<String>{};
    for(final id in ageDescriptionMeshIds){
      final w=_word(id);
      expect(hasMeshObject(w),isTrue,reason:id);
      final faces=objectFaces(w);
      expect(faces.length,greaterThan(100),reason:id);
      expect(faces.every((f)=>f.wordId==id&&f.vertices.length>=3),isTrue,reason:id);
      expect(faces.expand((f)=>f.vertices).every((v)=>v.x.isFinite&&v.y.isFinite&&v.z.isFinite),isTrue);
      expect(identical(faces,ageDescriptionFaces(id)),isTrue);
      expect(signatures.add(_signature(faces)),isTrue,reason:id);
    }
    for(final id in ['t016_023','t016_024','t016_025','t016_026','t016_027']){
      expect(ageDescriptionFaces(id),isEmpty);
      expect(hasMeshObject(_word(id)),isFalse);
    }
  });
  test('Height comparisons alter vertical extent while body-size scenes retain the same head heights',(){
    double top(String id)=>ageDescriptionFaces(id).expand((f)=>f.vertices)
      .where((v)=>v.x<-.1).map((v)=>v.z).reduce((a,b)=>a>b?a:b);
    expect(top('t016_016'),greaterThan(top('t016_017')));
    expect(top('t016_017'),greaterThan(top('t016_018')));
    expect(top('t016_020'),closeTo(top('t016_021'),.001));
    expect(top('t016_021'),closeTo(top('t016_022'),.001));
  });
  test('Contextual age and body descriptions remain excluded from graded image questions',()async{
    final repo=Repository.fromJson({'units':[{'id':'u','title':'Unit','emoji':'','color':'abcdef','topics':['t016']}],
      'topics':[{'id':'t016','unit':'u','title':'People','emoji':'','pages':[{'image':'p001.webp','w':100,'h':100,'book':1}],
      'words':[for(final id in ageDescriptionMeshIds){'id':id,'label':'','text':id,'kind':'word','page':0,'hx':.5,'hy':.5}]}]});
    final approvals=await PictureApprovals.load(repo);
    expect(approvals.ids.intersection(ageDescriptionMeshIds),isEmpty);
  });
  testWidgets('All 22 study scenes paint without exceptions',(t)async{
    for(final id in ageDescriptionMeshIds){
      await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox.square(
        dimension:180,child:MeshObjectPreview(word:_word(id)))))));
      expect(t.takeException(),isNull,reason:id);
    }
  });
}
