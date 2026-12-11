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
  test('Seventeen distinct registered hair-care and hairstyle models use finite cached geometry',(){
    expect(hairToolMeshIds,{'t017_018','t017_019','t017_020','t017_021'});
    expect(hairStyleMeshIds.length,13);
    expect(hairStudyMeshIds.length,17);
    expect(meshCollections['t017'],hairStudyMeshIds);
    expect(meshStudyTopicIds,contains('t017'));
    final signatures=<String>{};
    for(final id in hairStudyMeshIds){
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
  test('Hair color examples isolate hue and bald model removes scalp geometry',(){
    final ids=['t017_013','t017_014','t017_015','t017_016','t017_017'];
    String geometry(String id)=>hairToolFaces(id).map((f)=>f.vertices.map((v)=>'${v.x},${v.y},${v.z}').join(';')).join('|');
    expect(ids.map(geometry).toSet().length,1);
    expect(ids.map((id)=>signature(hairToolFaces(id))).toSet().length,5);
    expect(hairToolFaces('t017_012').length,lessThan(hairToolFaces('t017_04').length));
  });
  test('Unreviewed hair-care art stays out of graded pictures',() async {
    final repo=Repository.fromJson({'units':[{'id':'u','title':'Unit','emoji':'','color':'abcdef','topics':['t017']}],
      'topics':[{'id':'t017','unit':'u','title':'Hair','emoji':'','pages':[{'image':'p001.webp','w':100,'h':100,'book':1}],
      'words':[for(final id in hairStudyMeshIds){'id':id,'label':'','text':id,'kind':'word','page':0}]}]});
    final approvals=await PictureApprovals.load(repo);
    expect(approvals.ids.intersection(hairStudyMeshIds),isEmpty);
  });
  testWidgets('Every hair study model paints at study thumbnail size',(t) async {
    for(final id in hairStudyMeshIds){
      await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox.square(
        dimension:180,child:MeshObjectPreview(word:word(id)))))));
      expect(t.takeException(),isNull,reason:id);
    }
  });
}
