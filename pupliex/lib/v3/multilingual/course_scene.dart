import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../pilot/pilot_catalog.dart';

/// Grade normalized coordinates only against an independently verified scene.
/// The exact regions take priority over tolerance. Shared boundaries and
/// ambiguous near hits cannot earn or lose credit. A 7% radius around the
/// actual polygon, not its bounding box, supports slightly inaccurate taps.
Outcome gradeScenePoint(PilotScene scene, String senseId, Offset point) {
  if (scene.referenceOnly ||
      !point.dx.isFinite ||
      !point.dy.isFinite ||
      point.dx < 0 ||
      point.dx > 1 ||
      point.dy < 0 ||
      point.dy > 1 ||
      !scene.regions.any((region) => region.senseId == senseId)) {
    return Outcome.ungraded;
  }
  Outcome gradeMatches(List<SceneRegion> candidates) {
    if (candidates.length > 1) return Outcome.ungraded;
    return candidates.length == 1 && candidates.single.senseId == senseId
        ? Outcome.correct
        : Outcome.incorrect;
  }

  final exact = scene.regions
      .where((region) => region.contains(point))
      .toList();
  if (exact.isNotEmpty) return gradeMatches(exact);
  final nearby = scene.regions.where((region) {
    final vertices = region.polygon;
    for (var i = 0; i < vertices.length; i++) {
      final start = vertices[i], end = vertices[(i + 1) % vertices.length];
      final side = end - start, delta = point - start;
      final lengthSquared = side.distanceSquared;
      if (lengthSquared == 0) continue;
      final t = ((delta.dx * side.dx + delta.dy * side.dy) / lengthSquared)
          .clamp(0.0, 1.0);
      if ((point - (start + side * t)).distance <= .07) return true;
    }
    return false;
  }).toList();
  return gradeMatches(nearby);
}

/// Exact scene variant resolved from an independently approved, verified
/// signed course dependency, never from the private preview corpus.
final class CourseSceneAsset {
  final PilotScene scene;
  final String path, sha256;
  final int bytes, width, height;
  const CourseSceneAsset(
    this.scene,
    this.path,
    this.sha256,
    this.bytes,
    this.width,
    this.height,
  );
}

final class CourseScenePrompt {
  final CourseSceneAsset asset;
  final Lexeme target;
  const CourseScenePrompt(this.asset, this.target);
}
