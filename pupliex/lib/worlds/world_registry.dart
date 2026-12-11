import '../core/models.dart';
import 'mesh_world.dart';
import 'kitchen_world.dart';
import 'living_room_world.dart';
import 'expanded_worlds.dart';
import 'fruit_meshes.dart';
import 'utensil_meshes.dart';
import 'vegetable_meshes.dart';

const meshWorldTopicIds=[kitchenTopicId,livingRoomTopicId,bedroomTopicId,
 bathroomTopicId,classroomTopicId,diningTopicId];
MeshWorld? meshForTopic(String id)=>switch(id){
 kitchenTopicId=>kitchenWorld,
 livingRoomTopicId=>livingRoomWorld,
 bedroomTopicId=>bedroomWorld,
 bathroomTopicId=>bathroomWorld,
 classroomTopicId=>classroomWorld,
 diningTopicId=>diningWorld,
 _=>null,
};
bool supportsMeshWorld(Topic topic){
 final mesh=meshForTopic(topic.id);
 return mesh!=null&&topic.words.any((w)=>mesh.visibleIds.contains(w.id));
}
const meshStudyTopicIds=[...meshWorldTopicIds,'t037','t038','t045'];
bool supportsMeshCollection(Topic topic)=>(topic.id=='t037'&&topic.words.any((w)=>fruitMeshIds.contains(w.id)))||
 (topic.id=='t045'&&topic.words.any((w)=>utensilMeshIds.contains(w.id)))||
 (topic.id=='t038'&&topic.words.any((w)=>vegetableMeshIds.contains(w.id)));
bool supports3DTopic(Topic topic)=>supportsMeshCollection(topic)||supportsMeshWorld(topic);
bool supportsKitchenWorld(Topic topic)=>topic.id==kitchenTopicId&&supportsMeshWorld(topic);
