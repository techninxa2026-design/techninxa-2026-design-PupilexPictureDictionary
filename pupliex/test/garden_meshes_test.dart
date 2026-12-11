import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/worlds/garden_meshes.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

Word _word(String id)=>Word(id:id,label:'',text:id,kind:'word',page:0,topicId:'t027');
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Garden models exactly match known vocabulary IDs and have distinct finite geometry',(){
    expect(gardenMeshIds,gardenArt.keys.where((id)=>RegExp(r'^t027_0[0-9]+
    expect(gardenMeshIds.length,21);
    final signatures=<String>{};
    for(final id in gardenMeshIds){
      final faces=gardenMeshFaces(id);
      expect(faces.length,greaterThan(10),reason:id);
      expect(faces.every((f)=>f.wordId==id),isTrue);
      expect(faces.expand((f)=>f.vertices).every((v)=>v.x.isFinite&&v.y.isFinite&&v.z.isFinite),isTrue);
      final signature=faces.map((f)=>'${f.color.toARGB32()}:${f.vertices.map((v)=>'${v.x},${v.y},${v.z}').join(';')}').join('|');
      expect(signatures.add(signature),isTrue,reason:id);
      expect(hasMeshObject(_word(id)),isTrue);
      expect(objectFaces(_word(id)),same(faces));
    }
    expect(gardenMeshFaces('t027_unknown'),isEmpty);
    final topic=Topic(id:'t027',unitId:'housing',title:'Garden',emoji:'',pages:const [],words:gardenMeshIds.map(_word).toList());
    expect(supports3DTopic(topic),isTrue);
    expect(meshStudyTopicIds,contains(topic.id));
  });
  testWidgets('All garden models paint in the 3D viewer',(t)async{
    for(final id in gardenMeshIds){
      await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:180,height:180,child:MeshObjectPreview(word:_word(id)))))));
      expect(t.takeException(),isNull,reason:id);
      expect(find.byType(MeshObjectPreview),findsOneWidget);
    }
  });
}
).hasMatch(id)).toSet());
    expect(gardenMeshIds.length,24);
    final signatures=<String>{};
    for(final id in gardenMeshIds){
      final faces=gardenMeshFaces(id);
      expect(faces.length,greaterThan(10),reason:id);
      expect(faces.every((f)=>f.wordId==id),isTrue);
      expect(faces.expand((f)=>f.vertices).every((v)=>v.x.isFinite&&v.y.isFinite&&v.z.isFinite),isTrue);
      final signature=faces.map((f)=>'${f.color.toARGB32()}:${f.vertices.map((v)=>'${v.x},${v.y},${v.z}').join(';')}').join('|');
      expect(signatures.add(signature),isTrue,reason:id);
      expect(hasMeshObject(_word(id)),isTrue);
      expect(objectFaces(_word(id)),same(faces));
    }
    expect(gardenMeshFaces('t027_unknown'),isEmpty);
    final topic=Topic(id:'t027',unitId:'housing',title:'Garden supplies',emoji:'',pages:const [],words:gardenMeshIds.map(_word).toList());
    expect(supports3DTopic(topic),isTrue);
    expect(meshStudyTopicIds,contains(topic.id));
  });
  testWidgets('All garden models paint in the 3D viewer',(t)async{
    for(final id in gardenMeshIds){
      await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:180,height:180,child:MeshObjectPreview(word:_word(id)))))));
      expect(t.takeException(),isNull,reason:id);
      expect(find.byType(MeshObjectPreview),findsOneWidget);
    }
  });
}
