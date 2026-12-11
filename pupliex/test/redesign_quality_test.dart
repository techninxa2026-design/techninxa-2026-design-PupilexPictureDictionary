import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/worlds/kitchen_screen.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/screens/home_screen.dart';
import 'package:pupliex/screens/progress_screen.dart';
import 'package:pupliex/screens/result_screen.dart';
import 'package:pupliex/screens/topic_screen.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/theme/tokens.dart';
import 'phase3_engine_test.dart' show makeRepo;

class _SilentSpeaker extends Speaker {
  _SilentSpeaker(super.store);
  @override Future<void> say(String text,{bool slow=false}) async { available=false; }
  @override Future<void> stop() async {}
}

void main() {
  const sizes=[Size(360,640),Size(412,915),Size(600,900),Size(640,360)];
  for(final size in sizes) {
    for(final brightness in Brightness.values) {
      testWidgets('quality: ${size.width}x${size.height} ${brightness.name} 200% reduced motion', (t) async {
        t.view.physicalSize=size;
        t.view.devicePixelRatio=1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({});
        final store=await ProgressStore.load();
        store.completeOnboarding(name:'A vocabulary explorer',avatar:'🦊',goal:60);
        store.updateSettings(autoSpeak:false,haptics:false);
        await store.flush();
        final repo=makeRepo();
        final speaker=_SilentSpeaker(store);
        Future<void> mount(Widget page) async {
          await t.pumpWidget(MultiProvider(providers:[
            Provider<Repository>.value(value:repo),
            ChangeNotifierProvider<ProgressStore>.value(value:store),
            Provider<Speaker>.value(value:speaker),
            Provider<PictureApprovals>.value(value:const PictureApprovals.empty()),
          ],child:MaterialApp(theme:pupilexTheme(brightness),
            builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(
              textScaler:TextScaler.linear(2),disableAnimations:true),child:child!),
            home:page)));
          await t.pump();
          expect(t.takeException(),isNull);
        }
        await mount(Scaffold(body:HomeScreen(onLibrary:(){})));
        expect(find.text('Discover words.'),findsOneWidget);
        await mount(Scaffold(body:ProgressScreen(asOf:DateTime(2026,12,11))));
        expect(find.text('Your learning journey'),findsOneWidget);
        await mount(TopicScreen(topic:repo.topicOfWord(repo.word('w0')!),meshOnly:true));
        expect(find.byType(TopicScreen),findsOneWidget);
        final fruit=Topic(id:'t037',unitId:'food',title:'Fruit',emoji:'',
          pages:const [],words:[
            Word(id:'t037_04',label:'',text:'apple',kind:'word',page:0,topicId:'t037'),
            Word(id:'t037_06',label:'',text:'pear',kind:'word',page:0,topicId:'t037'),
          ]);
        await mount(MeshWorldScreen(topic:fruit));
        expect(find.byTooltip('Expand vocabulary panel'),findsOneWidget);
        await mount(ResultScreen(summary:SessionSummary(planned:10,attempted:10,
          correct:9,skipped:0,recovered:1,xp:105,elapsedSeconds:60,
          levelBefore:1,levelAfter:2,levelFraction:.02),onAgain:(){},onDone:(){}));
        await t.scrollUntilVisible(find.text('Done'),160);
        expect(t.takeException(),isNull);
        expect(find.text('Done'),findsOneWidget);
        await t.pumpWidget(const SizedBox());
        await t.pump();
        await store.flush();
        store.dispose();
      });
    }
  }
  test('design palette text contrast in both themes',(){
    for(final b in Brightness.values){
      expect(PxTokens.contrast(PxTokens.ink(b),PxTokens.background(b)),greaterThanOrEqualTo(4.5));
      expect(PxTokens.contrast(PxTokens.secondary(b),PxTokens.surface(b)),greaterThanOrEqualTo(4.5));
      for(final good in [true,false]){
        expect(PxTokens.contrast(PxTokens.ink(b),PxTokens.feedback(b,good)),greaterThanOrEqualTo(4.5));
      }
    }
  });
}
