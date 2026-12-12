import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';
import 'package:pupliex/worlds/city_meshes.dart';

/// Owner-side coverage-only gate, distinct from semantic and picture approval.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All 2786 authorized local vocabulary IDs resolve to nonempty finite 3D study models', () async {
    expect(
      File('assets/data/pupilex.json').existsSync(),
      isTrue,
      reason: 'Install the authorized local corpus first; never commit the private corpus.',
    );
    final repo = await Repository.load();
    expect(repo.wordCount, 2786);
    expect(repo.topics.length, 128);
    final missing = <String>[], invalid = <String>[], seen = <String>{};
    for (final topic in repo.learnableTopics) {
      expect(supports3DTopic(topic), isTrue, reason: topic.id);
      for (final w in topic.words) {
        expect(seen.add(w.id), isTrue, reason: w.id);
        if (!hasMeshObject(w)) {
          missing.add(w.id);
          continue;
        }
        final faces = objectFaces(w);
        if (faces.isEmpty ||
            faces.any(
              (p) => p.vertices.any(
                (v) => !v.x.isFinite || !v.y.isFinite || !v.z.isFinite,
              ),
            )) {
          invalid.add(w.id);
        }
      }
    }
    expect(seen.length, 2786);
    expect(missing, isEmpty, reason: 'Unmapped IDs: ${missing.join(", ")}');
    expect(
      invalid,
      isEmpty,
      reason: 'Invalid geometry IDs: ${invalid.join(", ")}',
    );
    // Provisional source readings are tracked separately from geometry.
    expect(provisionalSourceIds.every(seen.contains), isTrue);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
