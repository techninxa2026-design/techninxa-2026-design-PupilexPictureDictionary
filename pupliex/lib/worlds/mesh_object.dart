import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/models.dart';
import 'mesh_world.dart';
import 'world_registry.dart';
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

/// A bounded preview cache keyed by stable native model identity. The study
/// route can prewarm adjacent objects without retaining the entire dictionary.
final _previewFaces = <String, List<MeshFace>>{};
List<MeshFace> cachedObjectFaces(Word word) {
  final key = '${word.topicId}:${word.id}';
  final hit = _previewFaces.remove(key);
  if (hit != null) {
    _previewFaces[key] = hit;
    return hit;
  }
  final faces = List<MeshFace>.unmodifiable(objectFaces(word));
  _previewFaces[key] = faces;
  if (_previewFaces.length > 96) _previewFaces.remove(_previewFaces.keys.first);
  return faces;
}

/// Uses only genuine authored faces. Never substitute a generic object.
List<MeshFace> objectFaces(Word word) {
  if (reconciledSourceIds.contains(word.id)) {
    return reconciledSourceFaces(word.id);
  }
  if (clothingIds.contains(word.id)) return clothingFaces(word.id);
  if (celebrationMediaIds.contains(word.id)) {
    return celebrationMediaFaces(word.id);
  }
  if (sportsVenueIds.contains(word.id)) return sportsVenueFaces(word.id);
  if (communityStudyIds.contains(word.id)) return communityStudyFaces(word.id);
  if (occupationIds.contains(word.id)) return occupationFaces(word.id);
  if (animalStudyIds.contains(word.id)) return animalStudyFaces(word.id);
  if (learningCelebrationIds.contains(word.id)) {
    return learningCelebrationFaces(word.id);
  }
  if (craftMediaIds.contains(word.id)) return craftMediaFaces(word.id);
  if (recreationIds.contains(word.id)) return recreationFaces(word.id);
  if (fieldWorkIds.contains(word.id)) return fieldWorkFaces(word.id);
  if (landscapeWorkIds.contains(word.id)) return landscapeWorkFaces(word.id);
  if (travelStudyIds.contains(word.id)) return travelStudyFaces(word.id);
  if (botanicalIds.contains(word.id)) return botanicalFaces(word.id);
  if (academicIds.contains(word.id)) return academicFaces(word.id);
  if (toolSupplyIds.contains(word.id)) return toolSupplyFaces(word.id);
  if (workplaceIds.contains(word.id)) return workplaceFaces(word.id);
  if (practicalIds.contains(word.id)) return practicalFaces(word.id);
  if (transportIds.contains(word.id)) return transportFaces(word.id);
  if (civicIds.contains(word.id)) return civicFaces(word.id);
  if (cityIds.contains(word.id)) return cityFaces(word.id);
  if (hospitalIds.contains(word.id)) return hospitalFaces(word.id);
  if (clinicalIds.contains(word.id)) return clinicalFaces(word.id);
  if (healthcareIds.contains(word.id)) return healthcareFaces(word.id);
  if (conditionIds.contains(word.id)) return conditionFaces(word.id);
  if (symptomIds.contains(word.id)) return symptomFaces(word.id);
  if (hygieneIds.contains(word.id)) return hygieneFaces(word.id);
  if (anatomyIds.contains(word.id)) return anatomyFaces(word.id);
  if (laundryIds.contains(word.id)) return laundryFaces(word.id);
  if (foodStudyIds.contains(word.id)) return foodStudyFaces(word.id);
  if (marketMeshIds.contains(word.id)) return marketMeshFaces(word.id);
  if (restaurantIds.contains(word.id)) return restaurantFaces(word.id);
  if (mealIds.contains(word.id)) return mealFaces(word.id);
  if (repairMeshIds.contains(word.id)) return repairFaces(word.id);
  if (houseworkIds.contains(word.id)) return houseworkFaces(word.id);
  if (roomExtraIds.contains(word.id)) return roomExtraFaces(word.id);
  if (apartmentMeshIds.contains(word.id)) return apartmentMeshFaces(word.id);
  if (findingHomeIds.contains(word.id)) return findingHomeFaces(word.id);
  if (housingPlaceIds.contains(word.id)) return housingPlaceFaces(word.id);
  if (graduationMeshIds.contains(word.id)) return graduationMeshFaces(word.id);
  if (lifeMeshIds.contains(word.id)) return lifeMeshFaces(word.id);
  if (routineMeshIds.contains(word.id)) return routineMeshFaces(word.id);
  if (feelingMeshIds.contains(word.id)) return feelingMeshFaces(word.id);
  if (familyMeshIds.contains(word.id)) return familyMeshFaces(word.id);
  if (ageDescriptionMeshIds.contains(word.id)) {
    return ageDescriptionFaces(word.id);
  }
  if (hairStudyMeshIds.contains(word.id)) return hairToolFaces(word.id);
  if (hasRecordModel(word.id)) return recordMeshFaces(word.id);
  if (contrastMeshIds.contains(word.id)) return contrastMeshFaces(word.id);
  if (hasTimeCalendarModel(word.id)) return timeCalendarFaces(word.id);
  if (isClassroomStudyOnly(word.id)) return classroomLearningFaces(word.id);
  if (word.topicId == 't003' || word.topicId == 't006') {
    return schoolPhoneFaces(word.id);
  }
  if (word.topicId == 't014') return moneyMeshFaces(word.id);
  if (word.topicId == 't007') return weatherMeshFaces(word.id);
  if (const ['t009', 't010', 't011'].contains(word.topicId)) {
    return conceptMeshFaces(word.id);
  }
  if (word.topicId == 't026') return houseMeshFaces(word.id);
  if (word.topicId == 't027') return gardenMeshFaces(word.id);
  if (word.topicId == 't035') return cleaningMeshFaces(word.id);
  if (word.topicId == 't037') return fruitMeshFaces(word.id);
  if (word.topicId == 't045') return utensilMeshFaces(word.id);
  if (word.topicId == 't038') return vegetableMeshFaces(word.id);
  if (word.topicId == 't039') return meatMeshFaces(word.id);
  if (word.topicId == 't040') return deliMeshFaces(word.id);
  if (word.topicId == 't042') return packageMeshFaces(word.id);
  final world = meshForTopic(word.topicId);
  return world == null
      ? const []
      : world.sourceFaces
            .where((f) => f.wordId == word.id)
            .toList(growable: false);
}

bool hasMeshObject(Word word) =>
    meshCollectionIdsForTopic(word.topicId).contains(word.id) ||
    (meshForTopic(word.topicId)?.ids.contains(word.id) ?? false);

bool hasContextAction(String id) =>
    hasReconciledSourceAction(id) ||
    hasSportsVenueAction(id) ||
    hasCommunityAction(id) ||
    hasOccupationAction(id) ||
    hasLearningCelebrationAction(id) ||
    hasCraftMediaAction(id) ||
    hasRecreationAction(id) ||
    hasFieldWorkAction(id) ||
    hasTravelAction(id) ||
    hasWorkplaceAction(id) ||
    hasPracticalAction(id) ||
    hasTransportAction(id) ||
    hasCivicAction(id) ||
    hasClinicalAction(id) ||
    hasHealthcareAction(id) ||
    hasSymptomAction(id) ||
    hasHygieneAction(id) ||
    hasLaundryAction(id) ||
    hasFoodStudyAction(id) ||
    hasRestaurantAction(id) ||
    hasRepairAction(id) ||
    hasHouseworkAction(id) ||
    hasClassroomAction(id) ||
    hasRecordAction(id) ||
    hasHairAction(id) ||
    hasRoutineAction(id) ||
    hasLifeAction(id) ||
    hasGraduationAction(id) ||
    hasFindingHomeAction(id) ||
    hasGardenAction(id);
List<MeshFace> contextActionFaces(String id, double phase) =>
    hasReconciledSourceAction(id)
    ? reconciledSourceActionFaces(id, phase)
    : hasSportsVenueAction(id)
    ? sportsVenueActionFaces(id, phase)
    : hasCommunityAction(id)
    ? communityActionFaces(id, phase)
    : hasOccupationAction(id)
    ? occupationActionFaces(id, phase)
    : hasLearningCelebrationAction(id)
    ? learningCelebrationActionFaces(id, phase)
    : hasCraftMediaAction(id)
    ? craftMediaActionFaces(id, phase)
    : hasRecreationAction(id)
    ? recreationActionFaces(id, phase)
    : hasFieldWorkAction(id)
    ? fieldWorkActionFaces(id, phase)
    : hasTravelAction(id)
    ? travelActionFaces(id, phase)
    : hasWorkplaceAction(id)
    ? workplaceActionFaces(id, phase)
    : hasPracticalAction(id)
    ? practicalActionFaces(id, phase)
    : hasTransportAction(id)
    ? transportActionFaces(id, phase)
    : hasCivicAction(id)
    ? civicActionFaces(id, phase)
    : hasClinicalAction(id)
    ? clinicalActionFaces(id, phase)
    : hasHealthcareAction(id)
    ? healthcareActionFaces(id, phase)
    : hasSymptomAction(id)
    ? symptomActionFaces(id, phase)
    : hasHygieneAction(id)
    ? hygieneActionFaces(id, phase)
    : hasLaundryAction(id)
    ? laundryActionFaces(id, phase)
    : hasFoodStudyAction(id)
    ? foodStudyActionFaces(id, phase)
    : hasRestaurantAction(id)
    ? restaurantActionFaces(id, phase)
    : hasRepairAction(id)
    ? repairActionFaces(id, phase)
    : hasHouseworkAction(id)
    ? houseworkActionFaces(id, phase)
    : hasGardenAction(id)
    ? gardenActionFaces(id, phase)
    : hasFindingHomeAction(id)
    ? findingHomeActionFaces(id, phase)
    : hasGraduationAction(id)
    ? graduationActionFaces(id, phase)
    : hasLifeAction(id)
    ? lifeActionFaces(id, phase)
    : hasRoutineAction(id)
    ? routineActionFaces(id, phase)
    : hasHairAction(id)
    ? hairActionFaces(id, phase)
    : hasRecordAction(id)
    ? recordMeshFaces(id, phase: phase)
    : classroomLearningFaces(id, phase: phase);
String? meshActionLabel(String id) => hasContextAction(id)
    ? 'Play action'
    : switch (id) {
        't029_04' => 'Spin fan',
        't028_023' => 'Open drawer',
        't032_03' => 'Pull drawer',
        't031_06' => 'Turn faucet',
        't030_016' => 'Open drapes',
        't001_110' => 'Move clock hands',
        't045_018' => 'Turn timer dial',
        't045_030' => 'Roll rolling pin',
        't038_027' => 'Peel husk',
        't038_019' => 'Lift peas',
        't042_01' => 'Lift bottle cap',
        't042_02' => 'Lift jar lid',
        't042_05' => 'Open container',
        't040_023' => 'Move claws',
        _ => null,
      };

/// Move only the authored moving part, leaving its mount/body in place.
/// Motion is independent of the static scene's selection and grading buffers.
V3 animatedMeshVertex(MeshFace face, V3 v, String? action, double phase) {
  if (action == 't029_04' &&
      face.vertices.every((p) => p.z >= 3.389 && p.z <= 3.436)) {
    final x = v.x - 6.97, y = v.y - .85, a = phase * math.pi * 2;
    return V3(
      6.97 + x * math.cos(a) - y * math.sin(a),
      .85 + x * math.sin(a) + y * math.cos(a),
      v.z,
    );
  }
  if (action == 't028_023' && face.vertices.every((p) => p.y >= 1.259)) {
    return V3(v.x, v.y + .42 * math.sin(phase * math.pi), v.z);
  }
  if (action == 't032_03') {
    return V3(v.x, v.y + .42 * math.sin(phase * math.pi), v.z);
  }
  if (action == 't031_06') {
    // Both vanity and bathtub spouts rotate about their vertical mounts.
    final tub = face.vertices.every((p) => p.x < 2);
    final top = tub ? 1.27 : 1.35;
    if (face.vertices.every((p) => p.z >= top)) {
      final cx = tub ? 1.10 : 4.15, cy = tub ? .47 : .24;
      final a = .65 * math.sin(phase * math.pi), x = v.x - cx, y = v.y - cy;
      return V3(
        cx + x * math.cos(a) - y * math.sin(a),
        cy + x * math.sin(a) + y * math.cos(a),
        v.z,
      );
    }
  }
  if (action == 't030_016' && face.vertices.every((p) => p.z < 3.59)) {
    final left = face.vertices.every((p) => p.y < 3.65);
    return V3(v.x, v.y + (left ? -.20 : .20) * math.sin(phase * math.pi), v.z);
  }
  if (action == 't001_110' && face.vertices.every((p) => p.y >= .154)) {
    final x = v.x - 3.3975, z = v.z - 3.7775, a = phase * math.pi * 2;
    return V3(
      3.3975 + x * math.cos(a) - z * math.sin(a),
      v.y,
      3.7775 + x * math.sin(a) + z * math.cos(a),
    );
  }
  if (action == 't045_018' &&
      face.vertices.every((p) => p.z >= .43) &&
      face.color == const Color(0xffc67761)) {
    final a = phase * math.pi * 2;
    return V3(
      v.x * math.cos(a) - v.y * math.sin(a),
      v.x * math.sin(a) + v.y * math.cos(a),
      v.z,
    );
  }
  if (action == 't045_030') {
    final a = phase * math.pi * 2;
    return V3(
      v.x,
      v.y * math.cos(a) - (v.z - .27) * math.sin(a),
      .27 + v.y * math.sin(a) + (v.z - .27) * math.cos(a),
    );
  }
  if (action == 't038_027' && face.color == const Color(0xff4b8247)) {
    // Bend the husk outward while retaining its attachment at the base.
    final t = ((v.z - .04) / .96).clamp(0.0, 1.0);
    final amount = .72 * math.sin(phase * math.pi) * t;
    return V3(
      v.x * (1 + amount),
      v.y * (1 + amount),
      .04 + (v.z - .04) * (1 - .45 * amount),
    );
  }
  if (action == 't038_019' && face.color == const Color(0xff4b8247)) {
    return V3(v.x, v.y, v.z + .38 * math.sin(phase * math.pi));
  }
  if ((action == 't042_01' && face.vertices.every((p) => p.z >= 1.39)) ||
      (action == 't042_02' && face.vertices.every((p) => p.z >= .88)) ||
      (action == 't042_05' && face.vertices.every((p) => p.z >= .52))) {
    return V3(v.x, v.y, v.z + .40 * math.sin(phase * math.pi));
  }
  if (action == 't040_023' &&
      face.vertices.every((p) => p.y < -.47 && p.x.abs() > .35)) {
    final sign = v.x.sign,
        a = sign * .24 * math.sin(phase * math.pi),
        x = v.x - sign * .63,
        y = v.y + .56;
    return V3(
      sign * .63 + x * math.cos(a) - y * math.sin(a),
      -.56 + x * math.sin(a) + y * math.cos(a),
      v.z,
    );
  }
  return v;
}

/// Separate inspection viewport; does not alter room picking or quiz grading.
/// Isolated models use a lightweight face-depth painter, while the full
/// scene continues to use the exact depth and object-ID raster buffers.
class MeshObjectPainter extends CustomPainter {
  final List<MeshFace> faces;
  final List<MeshFace>? actionBounds;
  final double angle, actionPhase;
  final String? action;
  const MeshObjectPainter(
    this.faces, {
    this.angle = 0,
    this.action,
    this.actionPhase = 0,
    this.actionBounds,
  });
  @override
  void paint(Canvas canvas, Size size) {
    if (faces.isEmpty || size.isEmpty) return;
    final dynamicFaces = action != null && hasContextAction(action!)
        ? contextActionFaces(action!, actionPhase)
        : faces;
    // Keep a stable camera over the action; include its start, midpoint and end bounds.
    final verts = (actionBounds ?? faces).expand((f) => f.vertices);
    var minX = double.infinity, minY = double.infinity, minZ = double.infinity;
    var maxX = -double.infinity,
        maxY = -double.infinity,
        maxZ = -double.infinity;
    for (final v in verts) {
      minX = math.min(minX, v.x);
      minY = math.min(minY, v.y);
      minZ = math.min(minZ, v.z);
      maxX = math.max(maxX, v.x);
      maxY = math.max(maxY, v.y);
      maxZ = math.max(maxZ, v.z);
    }
    final cx = (minX + maxX) / 2,
        cy = (minY + maxY) / 2,
        cz = (minZ + maxZ) / 2;
    final extent = math.sqrt(
      math.pow(maxX - minX, 2) +
          math.pow(maxY - minY, 2) +
          math.pow(maxZ - minZ, 2),
    );
    if (extent <= 0) return;
    final scale = math.min(size.width, size.height) * .77 / extent;
    final cos = math.cos(angle), sin = math.sin(angle);
    V3 rotate(V3 v) {
      final x = v.x - cx, y = v.y - cy;
      return V3(x * cos - y * sin, x * sin + y * cos, v.z - cz);
    }

    Offset project(V3 v) => Offset(
      size.width / 2 + (v.x - v.y) * .866 * scale,
      size.height / 2 + ((v.x + v.y) * .5 - v.z) * scale,
    );
    const camera = V3(1, 1, 1), light = V3(-.4, .65, 1.8);
    final polygons = <({Path path, Color color, double depth})>[];
    for (final f in dynamicFaces) {
      final v = f.vertices
          .map((p) => rotate(animatedMeshVertex(f, p, action, actionPhase)))
          .toList(growable: false);
      final normal = (v[1] - v[0]).cross(v[2] - v[0]).normal;
      if (normal.dot(camera) <= .0001) continue;
      final points = v.map(project).toList(growable: false);
      final path = Path()..addPolygon(points, true);
      final depth =
          v.fold<double>(0, (sum, p) => sum + p.dot(camera)) / v.length;
      final shade = .68 + .32 * math.max(0.0, normal.dot(light.normal));
      polygons.add((
        path: path,
        color: Color.lerp(const Color(0xff29434e), f.color, shade)!,
        depth: depth,
      ));
    }
    polygons.sort((a, b) => a.depth.compareTo(b.depth));
    final paint = Paint()..isAntiAlias = true;
    for (final p in polygons) {
      canvas.drawPath(p.path, paint..color = p.color);
    }
  }

  @override
  bool shouldRepaint(covariant MeshObjectPainter old) =>
      old.angle != angle ||
      old.faces != faces ||
      old.action != action ||
      old.actionPhase != actionPhase ||
      old.actionBounds != actionBounds;
}

class MeshObjectPreview extends StatelessWidget {
  final Word word;
  const MeshObjectPreview({super.key, required this.word});
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: MeshObjectPainter(cachedObjectFaces(word)),
      child: const SizedBox.expand(),
    ),
  );
}

Future<void> inspectMeshObject(BuildContext context, Word word) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => MeshObjectInspector(word: word),
    );

class MeshObjectInspector extends StatefulWidget {
  final Word word;
  const MeshObjectInspector({super.key, required this.word});
  @override
  State<MeshObjectInspector> createState() => _MeshObjectInspectorState();
}

class _MeshObjectInspectorState extends State<MeshObjectInspector>
    with SingleTickerProviderStateMixin {
  late final AnimationController turn;
  late final List<MeshFace> faces;
  List<MeshFace>? actionBounds;
  bool started = false, actionMode = false;
  @override
  void initState() {
    super.initState();
    faces = objectFaces(widget.word);
    turn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      turn.stop();
      return;
    }
    if (!started) {
      started = true;
      turn.forward(from: 0);
    }
  }

  @override
  void dispose() {
    turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context),
        actionLabel = meshActionLabel(widget.word.id);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Inspect the 3D object',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              reconciledSourceStudyNote(widget.word.id) ??
                  celebrationMediaStudyNote(widget.word.id) ??
                  sportsVenueStudyNote(widget.word.id) ??
                  communityStudyNote(widget.word.id) ??
                  occupationStudyNote(widget.word.id) ??
                  animalStudyNote(widget.word.id) ??
                  learningCelebrationStudyNote(widget.word.id) ??
                  craftMediaStudyNote(widget.word.id) ??
                  recreationStudyNote(widget.word.id) ??
                  fieldWorkStudyNote(widget.word.id) ??
                  landscapeWorkStudyNote(widget.word.id) ??
                  travelStudyNote(widget.word.id) ??
                  botanicalStudyNote(widget.word.id) ??
                  academicStudyNote(widget.word.id) ??
                  toolSupplyStudyNote(widget.word.id) ??
                  workplaceStudyNote(widget.word.id) ??
                  practicalStudyNote(widget.word.id) ??
                  transportStudyNote(widget.word.id) ??
                  civicStudyNote(widget.word.id) ??
                  cityStudyNote(widget.word.id) ??
                  hospitalStudyNote(widget.word.id) ??
                  clinicalStudyNote(widget.word.id) ??
                  healthcareStudyNote(widget.word.id) ??
                  conditionStudyNote(widget.word.id) ??
                  symptomStudyNote(widget.word.id) ??
                  hygieneStudyNote(widget.word.id) ??
                  anatomyStudyNote(widget.word.id) ??
                  laundryStudyNote(widget.word.id) ??
                  clothingStudyNote(widget.word.id) ??
                  foodStudyNote(widget.word.id) ??
                  marketStudyNote(widget.word.id) ??
                  restaurantStudyNote(widget.word.id) ??
                  mealStudyNote(widget.word.id) ??
                  apartmentStudyNote(widget.word.id) ??
                  housingPlaceNote(widget.word.id) ??
                  ageContextNote(widget.word.id) ??
                  (familyMeshIds.contains(widget.word.id)
                      ? familyStudyLegend
                      : 'Turn the model to look at it from different sides.'),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: ColoredBox(
                  color: const Color(0xffeaf1f3),
                  child: AnimatedBuilder(
                    animation: turn,
                    builder: (_, __) => RepaintBoundary(
                      child: CustomPaint(
                        painter: MeshObjectPainter(
                          faces,
                          angle: actionMode ? 0 : turn.value * math.pi * 2,
                          action: actionMode ? widget.word.id : null,
                          actionPhase: turn.value,
                          actionBounds: actionMode ? actionBounds : null,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            AnimatedBuilder(
              animation: turn,
              builder: (_, __) => Slider(
                value: turn.value,
                onChanged: (v) {
                  turn.stop();
                  turn.value = v;
                },
                label: actionMode ? 'Object action' : 'Model rotation',
              ),
            ),
            if (actionLabel != null)
              OutlinedButton.icon(
                onPressed: () {
                  turn.stop();
                  if (hasContextAction(widget.word.id)) {
                    actionBounds ??= List.unmodifiable([
                      for (final phase in [0.0, .25, .5, .75, 1.0])
                        ...contextActionFaces(widget.word.id, phase),
                    ]);
                  }
                  setState(() => actionMode = !actionMode);
                  turn.value = 0;
                  if (!reduced) turn.forward();
                },
                icon: const Icon(Icons.touch_app_rounded),
                label: Text(actionMode ? 'Turn model' : actionLabel),
              ),
            if (!reduced)
              OutlinedButton.icon(
                onPressed: () => turn.forward(from: 0),
                icon: const Icon(Icons.replay_rounded),
                label: Text(actionMode ? 'Replay action' : 'Replay rotation'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to the world'),
            ),
          ],
        ),
      ),
    );
  }
}
