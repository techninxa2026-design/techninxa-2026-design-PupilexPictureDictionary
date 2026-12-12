import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/transition/reviewed_startup.dart';

/// Owner-only acceptance: no private corpus, approval or signing key in Git.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every corrected stable vocabulary ID and page has a reviewed 2D binding', () async {
    expect(File('assets/data/pupilex.json').existsSync(), isTrue,
      reason: 'Install the corrected authorized local corpus first.');
    final repo = await Repository.load();
    expect(repo.wordCount, 3347);
    expect(repo.units.length, 12);
    expect(repo.topics.length, 128);
    expect(repo.topics.fold<int>(0,(n,t)=>n+t.pages.length),168);
    final dir=Platform.environment['PUPILEX_REVIEWED_2D_DIR'];
    final id=Platform.environment['PUPILEX_CONTENT_KEY_ID'];
    final key=Platform.environment['PUPILEX_CONTENT_PUBLIC_KEY'];
    expect(dir,isNotNull,reason:'Install independently approved signed 2D content.');
    expect(id,isNotNull,reason:'Supply independently trusted content key ID.');
    expect(key,isNotNull,reason:'Supply independently trusted public key.');
    final reviewed=await loadReviewed2D(repository:repo,directory:Directory(dir!),
      trustedKeys:reviewedBuildTrust(id!,key!),appVersion:'0.1.0');
    expect(reviewed.bindings.missingCoverage(repo),isEmpty);
    expect(reviewed.bindings.words.length,3347);
    expect(reviewed.bindings.pages.length,168);
    expect(repo.allWords.every((w)=>reviewed.wordImage(w.id)!=null),isTrue);
  },timeout:const Timeout(Duration(minutes:15)));
}
