import '../core/models.dart';
import 'mesh_world.dart';
import 'kitchen_world.dart';
import 'living_room_world.dart';
import 'expanded_worlds.dart';
import 'fruit_meshes.dart';
import 'utensil_meshes.dart';
import 'vegetable_meshes.dart';
import 'meat_meshes.dart';
import 'deli_meshes.dart';
import 'package_meshes.dart';
import 'cleaning_meshes.dart';
import 'garden_meshes.dart';
import 'house_meshes.dart';
import 'housing_place_meshes.dart';
import 'room_extra_meshes.dart';
import 'concept_meshes.dart';
import 'weather_meshes.dart';
import 'money_meshes.dart';
import 'school_phone_meshes.dart';
import 'classroom_learning_meshes.dart';
import 'time_calendar_meshes.dart';
import 'everyday_records_meshes.dart';
import 'everyday_contrast_meshes.dart';
import 'hair_tool_meshes.dart';
import 'age_description_meshes.dart';
import 'family_meshes.dart';
import 'feeling_meshes.dart';
import 'routine_meshes.dart';
import 'anatomy_meshes.dart';
import 'city_meshes.dart';
import 'clothing_meshes.dart';
import 'meal_meshes.dart';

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
/// Shared registry keeps discovery and object rendering in sync.
const meshCollections=<String,Set<String>>{
 't028':kitchenExtraIds,'t029':diningExtraIds,'t030':livingExtraIds,'t031':bathExtraIds,'t032':bedExtraIds,'t033':childrenExtraIds,'t034':houseworkIds,'t036':repairMeshIds,'t025':apartmentMeshIds,'t024':findingHomeIds,'t023':housingPlaceIds,'t022':graduationMeshIds,'t020':lifeMeshIds,'t019':routineMeshIds,'t021':feelingMeshIds,'t018':familyMeshIds,'t016':ageDescriptionMeshIds,'t017':hairStudyMeshIds,
 't037':fruitMeshIds,'t038':vegetableMeshIds,'t039':meatMeshIds,
 't040':deliMeshIds,'t041':marketMeshIds,'t043':kitchenMeasureIds,'t044':foodPrepIds,'t046':fastFoodIds,'t047':coffeeMenuIds,'t048':restaurantIds,'t049':clothingOneIds,'t050':clothingTwoIds,'t051':clothingThreeIds,'t052':accessoryIds,'t053':clothingDescriptionIds,'t055':sewingIds,'t054':laundryIds,'t056':anatomyIds,'t057':hygieneIds,'t058':symptomIds,'t059':conditionIds,'t060':healthcareIds,'t061':emergencyIds,'t062':firstAidIds,'t063':clinicIds,'t064':examIds,'t065':hospitalIds,'t066':cityStreetIds,'t067':intersectionIds,'t068':mallIds,'t070':mailIds,'t071':bankIds,'t072':libraryIds,'t077':transitIds,'t078':motionIds,'t079':vehicleIds,'t080':trafficSignIds,'t081':carPartIds,'t069':childcareIds,'t107':officeIds,'t108':computerIds,'t114':toolSupplyIds,'t089':mathematicsIds,'t090':scienceIds,'t096':universeIds,'t097':treePlantIds,'t098':flowerIds,'t082':airportIds,'t083':planeTripIds,'t091':musicStudyIds,'t084':schoolTypeIds,'t088':terrainIds,'t095':energyIds,'t109':hotelIds,'t110':factoryIds,'t112':farmIds,'t113':constructionIds,'t116':parkIds,'t117':outdoorIds,'t118':beachIds,'t123':sportEquipmentIds,'t124':hobbyIds,'t125':electronicsStudyIds,'t085':compositionIds,'t092':schoolSubjectIds,'t128':partyIds,'t099':marineAnimalIds,'t100':birdInsectIds,'t101':domesticAnimalIds,'t102':wildMammalIds,'t103':jobAHIds,'t104':jobHWIds,'t105':jobSkillIds,'t106':jobSearchIds,'t111':jobSafetyIds,'t073':lawStudyIds,'t074':crimeStudyIds,'t075':publicSafetyIds,'t076':disasterStudyIds,'t087':citizenshipIds,'t094':continentStudyIds,'t115':venueIds,'t119':sportVerbIds,'t120':teamSportIds,'t121':individualSportIds,'t122':winterWaterSportIds,'t126':entertainmentIds,'t127':holidayIds,'t042':packageMeshIds,'t045':utensilMeshIds,'t035':cleaningMeshIds,'t027':gardenMeshIds,'t026':houseMeshIds,
 't001':classroomExtraIds,'t004':studyingMeshIds,'t005':conversationMeshIds,'t003':schoolMeshIds,'t006':phoneMeshIds,'t007':weatherMeshIds,'t014':moneyMeshIds,'t009':colorMeshIds,'t010':positionMeshIds,'t011':{...quantityMeshIds,...measurementMeshIds},'t002':personalMeshIds,'t008':contrastMeshIds,'t015':shoppingMeshIds,'t012':timeMeshIds,'t013':calendarMeshIds,
};
const meshStudyTopicIds=[...meshWorldTopicIds,'t037','t038','t039','t040','t042','t045','t035','t027','t026','t009','t010','t011','t007','t014','t003','t006','t004','t005','t012','t013','t002','t008','t015','t017','t016','t018','t021','t019','t020','t022','t023','t024','t025','t033','t034','t036','t046','t047','t048','t041','t043','t044','t049','t050','t051','t052','t053','t055','t054','t056','t057','t058','t059','t060','t061','t062','t063','t064','t065','t066','t067','t068','t070','t071','t072','t077','t078','t079','t080','t081','t069','t107','t108','t114','t089','t090','t096','t097','t098','t082','t083','t091','t084','t088','t095','t109','t110','t112','t113','t116','t117','t118','t123','t124','t125','t085','t092','t128','t099','t100','t101','t102','t103','t104','t105','t106','t111','t073','t074','t075','t076','t087','t094','t115','t119','t120','t121','t122','t126','t127'];
/// Supplemental, source-reconciled models preserve the original collection inventories.
const meshReconciliationCollections=<String,Set<String>>{
 't002':{'t002_0B'},
 't007':{'t007_04'},
 't010':{'t010_010'},
 't016':{'t016_026'},
 't031':{'t031_017','t031_018'},
 't045':{'t045_03'},
 't047':{'t047_017'},
 't052':{'t052_140','t052_141'},
 't053':{'t053_131','t053_133'},
 't055':{'t055_05'},
 't065':{'t065_126'},
 't067':{'t067_122'},
 't080':{'t080_012'},
 't101':{'t101_014'},
 't125':{'t125_09'},
 't127':{'t127_01'},
};
Set<String> meshCollectionIdsForTopic(String id)=>{...?meshCollections[id],...?meshReconciliationCollections[id]};
bool supportsMeshCollection(Topic topic)=>topic.words.any((w)=>meshCollectionIdsForTopic(topic.id).contains(w.id));
bool supports3DTopic(Topic topic)=>supportsMeshCollection(topic)||supportsMeshWorld(topic);
bool supportsKitchenWorld(Topic topic)=>topic.id==kitchenTopicId&&supportsMeshWorld(topic);
