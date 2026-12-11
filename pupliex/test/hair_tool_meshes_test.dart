import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/worlds/hair_tool_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/mesh_world.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word word(String id)=>Word(id:id,label:'',text:id,kind:'word',page:0,topicId:'t017');
String signature(List<MeshFace> faces)=>faces.map((f)=>'${f.color.toARGB32()}:${f.vertices.map((v)=>'${v.x},${v.y},${v.z}').join(';')}').join('|');

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Four distinct registered hair-care models use finite cached geometry',(){
    expect(hairToolMeshIds,{'t017_018','t017_019','t017_020','t017_021'});
    expect(meshCollections['t017'],hairToolMeshIds);
    expect(meshStudyTopicIds,contains('t017'));
    final signatures=<String>{};
    for(final id in hairToolMeshIds){
      final w=word(id);
      expect(hasMeshObject(w),isTrue);
      final faces=objectFaces(w);
      expect(faces.length,greaterThan(25),reason:id);
      expect(faces.every((f)=>f.wordId==id&&f.vertices.length>=3),isTrue,reason:id);
      expect(faces.expand((f)=>f.vertices).every((v)=>v.x.isFinite&&v.y.isFinite&&v.z.isFinite),isTrue);
      expect(identical(faces,hairToolFaces(id)),isTrue);
      expect(signatures.add(signature(faces)),isTrue);
    }
    expect(hairToolFaces('t017_unknown'),isEmpty);
    expect(hasMeshObject(word('t017_unknown')),isFalse);
    expect(objectFaces(word('t017_unknown')),isEmpty);
  });
  test('Unreviewed hair-care art stays out of graded pictures',() async {
    final repo=Repository.fromJson({'units':[{'id':'u','title':'Unit','emoji':'','color':'abcdef','topics':['t017']}],
      'topics':[{'id':'t017','unit':'u','title':'Hair','emoji':'','pages':[{'image':'p001.webp','w':100,'h':100,'book':1}],
      'words':[for(final id in hairToolMeshIds){'id':id,'label':'','text':id,'kind':'word','page':0}]}]});
    final approvals=await PictureApprovals.load(repo);
    expect(approvals.ids.intersection(hairToolMeshIds),isEmpty);
  });
  testWidgets('Every hair-care model paints at study thumbnail size',(t) async {
    for(final id in hairToolMeshIds){
      await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox.square(
        dimension:180,child:MeshObjectPreview(word:word(id)))))));
      expect(t.takeException(),isNull,reason:id);
    }
  });
}
