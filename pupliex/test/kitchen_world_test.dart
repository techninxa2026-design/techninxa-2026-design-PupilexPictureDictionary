import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/screens/memory_match_screen.dart';
import 'package:pupliex/widgets/picture_crop.dart';
import 'phase3_engine_test.dart' show makeRepo;
export 'support/world_voice.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Production tree contains no legacy vocabulary renderer', () {
    expect(Directory('lib/worlds').existsSync(), isFalse);
    expect(Directory('lib/illustrations').existsSync(), isFalse);
  });
  test('Legacy coordinate approvals never enable picture scoring or scene grading', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = makeRepo();
    final store = await ProgressStore.load();
    final word = repo.allWords.first;
    final ids = repo.allWords.map((w) => w.id).toSet();
    final builder = SessionBuilder(repo, store, approvedPictures: ids);
    expect(builder.visual(word), isFalse);
    expect(builder.make(QType.pictureQuiz, word), isNull);
    expect(builder.make(QType.wordToPicture, word), isNull);
    expect(builder.make(QType.sceneHunt, word), isNull);
    expect(builder.sceneHit(word, .2, .2), isFalse);
    expect(memoryDeck(repo.allWords, ids), isEmpty);
    expect(builder.make(QType.listenPick, word), isNotNull);
    expect(store.xp, 0);
    store.dispose();
  });
  testWidgets('Unavailable picture explicitly reports not ready, with no substitute', (t) async {
    final repo = makeRepo();
    final word = repo.allWords.first;
    final states = <bool>[];
    await t.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: SizedBox(
      width: 200, child: PictureCrop(topic: repo.topicOfWord(word), word: word, onReady: states.add),
    )))));
    await t.pump();
    expect(find.text('Picture unavailable'), findsOneWidget);
    expect(states, contains(false));
    expect(states, isNot(contains(true)));
    expect(t.takeException(), isNull);
  });
}
