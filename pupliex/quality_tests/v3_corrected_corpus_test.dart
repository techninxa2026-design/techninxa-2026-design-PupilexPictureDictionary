import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/transition/reviewed_bindings.dart';

/// Owner-only structural check, distinct from image/rights acceptance.
/// The corrected private corpus is never uploaded into fixture CI.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Corrected local vocabulary loads with complete stable identity scope', () async {
    expect(File('assets/data/pupilex.json').existsSync(), isTrue,
      reason:'Install the corrected owner-local JSON first.');
    final repo = await Repository.load();
    expect(repo.units.length, 12);
    expect(repo.topics.length, 128);
    expect(repo.wordCount, 3347);
    expect(repo.allWords.map((w)=>w.id).toSet().length, 3347);
    expect(repo.topics.fold<int>(0,(n,t)=>n+t.pages.length), 168);
    expect(corpusIdentity(repo), matches(RegExp(r'^[a-f0-9]{64}$')));
    final missing = TransitionBindings.parse({
      'schemaVersion':1,'words':<Map<String,dynamic>>[],'pages':<Map<String,dynamic>>[],
    }).missingCoverage(repo);
    expect(missing.length, 3347+168);
    // The corrected corpus has text entries in a former reference-only topic.
    expect(repo.topic('t093').words.length, 19);
    expect(repo.topic('t086').words, isEmpty);
    for (final w in repo.allWords) {
      expect('('.allMatches(w.text).length, ')'.allMatches(w.text).length, reason:w.id);
    }
    // No claim about rights, actual device behavior or image approval.
  });
}
