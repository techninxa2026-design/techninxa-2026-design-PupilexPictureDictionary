import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/quiz.dart';
import 'package:pupliex/screens/question_views.dart';
import 'package:pupliex/screens/result_screen.dart';
import 'package:pupliex/theme/app_theme.dart';

import 'phase5_session_test.dart' show TestSpeaker;
import 'support/reviewed_fixture.dart';

void main() {
  testWidgets('Wrong 2D scene tap is scored once without XP in the view', (t) async {
    SharedPreferences.setMockInitialValues({});
    final store = await ProgressStore.load();
    final fixture = (await t.runAsync(makeReviewedFixture))!;
    final repo = fixture.repository;
    final engine = SessionBuilder(repo,store,reviewed2D:fixture.transition,audioAvailable:false);
    final q = engine.make(QType.sceneHunt,repo.word('w0')!)!;
    final answers = <bool>[];
    await t.pumpWidget(Provider<Speaker>.value(
      value:TestSpeaker(store),
      child:MaterialApp(theme:pupilexTheme(Brightness.dark),home:Scaffold(body:SingleChildScrollView(
        child:buildQuestionView(q,answers.add,builder:engine,onUnavailable:()=>fail('unexpected skip'),attemptKey:1),
      ))),
    ));
    final surface=find.byKey(const ValueKey('reviewed-scene-target'));
    final scene=fixture.transition.pageScene('t',0)!;
    final other=scene.regions.firstWhere((r)=>r.senseId!='v3-apple');
    for(var i=0;i<100&&answers.isEmpty;i++) {
      await t.runAsync(()=>Future<void>.delayed(const Duration(milliseconds:20)));
      await t.pump(const Duration(milliseconds:20));
      await t.ensureVisible(surface);
      final rect=t.getRect(surface);
      await t.tapAt(rect.topLeft+Offset(other.bounds.center.dx*rect.width,other.bounds.center.dy*rect.height));
      await t.pump();
    }
    expect(answers,[false]);
    expect(find.byKey(const ValueKey('scene:wrong-tap')),findsOneWidget);
    expect(find.byKey(const ValueKey('scene:correct-ring')),findsOneWidget);
    expect(store.xp,0);
    expect(t.takeException(),isNull);
    await t.pumpWidget(const SizedBox());
    await store.flush();
    store.dispose();
    await t.runAsync(fixture.dispose);
  });
  testWidgets(
    'Reduced-motion result shows exact XP, stars, badge and level without mutating rewards',
    (t) async {
      final summary = SessionSummary(
        planned: 10,
        attempted: 10,
        correct: 9,
        skipped: 0,
        recovered: 1,
        xp: 105,
        elapsedSeconds: 45,
        bestCombo: 4,
        levelBefore: 1,
        levelAfter: 2,
        levelFraction: .1,
        badges: [badgeDefs.first],
      );
      await t.pumpWidget(
        MaterialApp(
          theme: pupilexTheme(Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: ResultScreen(summary: summary, onAgain: () {}, onDone: () {}),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('+105 XP'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
      await t.scrollUntilVisible(
        find.text('First Steps'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('First Steps'), findsOneWidget);
      expect(summary.xp, 105);
      expect(t.takeException(), isNull);
    },
  );
}
