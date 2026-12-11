import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'data_test.dart' show fixture;

class OnboardingTestVoice extends Speaker {
  OnboardingTestVoice(super.store);
  @override Future<void> stop() async {}
}

void main(){
  testWidgets('First launch onboarding then library and theme', (tester)async{
    SharedPreferences.setMockInitialValues({});
    final store=await ProgressStore.load(),repo=Repository.fromJson(fixture());
    await tester.pumpWidget(Pupilex(repo:repo,progress:store,speaker:OnboardingTestVoice(store)));
    expect(find.text('pupilex'),findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('See it. Hear it. Own it.'),findsOneWidget);
    await tester.tap(find.text('Continue'));await tester.pumpAndSettle();
    expect(find.text('Make it yours'),findsOneWidget);
    await tester.enterText(find.byType(TextField),'Student');
    await tester.tap(find.text('Continue'));await tester.pumpAndSettle();
    expect(find.text('Set your daily goal'),findsOneWidget);
    await tester.tap(find.text('Start learning'));await tester.pumpAndSettle();
    expect(find.text('Hi, Student'),findsOneWidget);
    expect(store.dailyGoal,60);
    expect(store.onboarded,isTrue);
    await store.flush();
    await tester.tap(find.byKey(const ValueKey('nav:Library')));
    await tester.pumpAndSettle();
    expect(find.text('Demo'),findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav:Progress')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip,'dark'));
    await tester.tap(find.widgetWithText(ChoiceChip,'dark'));
    await tester.pumpAndSettle();
    expect(store.themeMode,ThemeMode.dark);
    await store.flush();
    await tester.pumpWidget(const SizedBox());
    store.dispose();
  });
}
