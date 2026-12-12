import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/illustrations/vector_art.dart';
import 'package:pupliex/worlds/mesh_object.dart';
import 'package:pupliex/worlds/world_registry.dart';

/// Explicit local release gate. Unlike fixture CI, missing private data is a
/// failure, not a skip. Run only in the owner's authorized local checkout:
/// flutter test quality_tests/full_corpus_acceptance_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Complete authorized corpus and original 3D coverage', () async {
    expect(
      File('assets/data/pupilex.json').existsSync(),
      isTrue,
      reason:
          'Install the authorized local corpus; do not commit it to GitHub.',
    );
    final repo = await Repository.load();
    expect(repo.units.length, 12);
    expect(repo.topics.length, 128);
    expect(repo.wordCount, 2786);
    final approvals = await PictureApprovals.load(repo);
    final missingTopics = <String>[],
        missingModels = <String>[],
        missingApproved = <String>[];
    for (final topic in repo.learnableTopics) {
      if (!supports3DTopic(topic)) missingTopics.add(topic.id);
      for (final word in topic.words) {
        if (!hasMeshObject(word) || objectFaces(word).isEmpty) {
          missingModels.add(word.id);
        } else if (vectorQuizEligible(word) &&
            !approvals.ids.contains(word.id)) {
          missingApproved.add(word.id);
        }
      }
    }
    // ID-only output: no copyrighted word lists or source images in test logs.
    // Geometry presence and distinctness do not replace semantic visual review.
    expect(
      [
        missingTopics,
        missingModels,
        missingApproved,
      ].every((ids) => ids.isEmpty),
      isTrue,
      reason:
          'Missing study topics (${missingTopics.length}): ${missingTopics.join(', ')}\n'
          'Missing vocabulary models (${missingModels.length}): ${missingModels.join(', ')}\n'
          'Missing eligible visual models (${missingApproved.length}): ${missingApproved.join(', ')}',
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
