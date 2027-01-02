import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/practice_hub_screen.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/theme/app_theme.dart';

void main() {
  testWidgets('Practice review count does not truncate above 1000 due words', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var now = DateTime(2026, 12, 12, 9);
    final store = await ProgressStore.load(clock: () => now);
    store.updateSettings(haptics: false, soundEffects: false);
    final repo = Repository.fromJson({
      'units': [
        {
          'id': 'u',
          'title': 'Fixture',
          'emoji': '',
          'color': 'abcdef',
          'topics': ['t'],
        },
      ],
      'topics': [
        {
          'id': 't',
          'unit': 'u',
          'title': 'Fixture',
          'emoji': '',
          'pages': [
            {'image': 'p001.webp', 'w': 100, 'h': 100, 'book': 1},
          ],
          'words': [
            for (var i = 0; i < 1001; i++)
              {
                'id': 'w$i',
                'label': '$i',
                'text': 'Fixture $i',
                'kind': 'word',
                'page': 0,
              },
          ],
        },
      ],
    });
    for (final word in repo.allWords) {
      store.recordAnswer(word, false);
    }
    now = now.add(const Duration(minutes: 11));
    expect(store.dueWords(repo).length, 1000);
    expect(store.dueWords(repo, limit: repo.wordCount).length, 1001);
    await t.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ProgressStore>.value(value: store),
          Provider<Repository>.value(value: repo),
          Provider<Speaker>.value(value: Speaker(store)),
          Provider<PictureApprovals>.value(
            value: const PictureApprovals.empty(),
          ),
        ],
        child: MaterialApp(
          theme: pupilexTheme(Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(body: PracticeHubScreen()),
        ),
      ),
    );
    await t.pumpAndSettle();
    final label = find.text('1001 words due today');
    if (label.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        label,
        180,
        scrollable: find.byType(Scrollable).first,
      );
    }
    expect(label, findsOneWidget);
    expect(store.xp, 0);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump();
    await store.flush();
    store.dispose();
  });
}
