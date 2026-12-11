import '../core/models.dart';
import 'mesh_world.dart';
import 'kitchen_world.dart';
import 'living_room_world.dart';
import 'expanded_worlds.dart';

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
bool supportsKitchenWorld(Topic topic)=>topic.id==kitchenTopicId&&supportsMeshWorld(topic);
