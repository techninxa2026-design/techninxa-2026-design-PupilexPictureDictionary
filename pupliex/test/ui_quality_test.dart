import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/core/theme.dart';
import 'package:pupliex/core/ui_feedback.dart';
import 'package:pupliex/widgets/cover_art.dart';
import 'package:pupliex/core/models.dart';

double contrast(Color a,Color b){
  final x=a.computeLuminance(),y=b.computeLuminance();
  return x>y?(x+.05)/(y+.05):(y+.05)/(x+.05);
}
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  for(final b in Brightness.values){
    test('Primary, surface and readable secondary colors meet AA: $b',(){
      final t=buildTheme(b),c=t.colorScheme;
      expect(contrast(c.primary,c.onPrimary),greaterThanOrEqualTo(4.5));
      expect(contrast(c.primary,c.surface),greaterThanOrEqualTo(4.5));
      expect(t.navigationBarTheme.indicatorColor,c.primary);
      expect(contrast(c.primaryContainer,c.onPrimaryContainer),greaterThanOrEqualTo(4.5));
      expect(contrast(c.surface,c.onSurface),greaterThanOrEqualTo(4.5));
      expect(contrast(c.surface,c.onSurfaceVariant),greaterThanOrEqualTo(4.5));
      expect(contrast(t.scaffoldBackgroundColor,c.onSurface),greaterThanOrEqualTo(4.5));
      expect(contrast(t.scaffoldBackgroundColor,c.onSurfaceVariant),greaterThanOrEqualTo(4.5));
    });
  }
  testWidgets('Every dictionary category has an original cover',(t)async{
    expect(categoryCoverIds.length,12);
    for(final id in [...categoryCoverIds,'daily','review','listen','spelling']){
      await t.pumpWidget(MaterialApp(home:Scaffold(body:Center(child:SizedBox(width:180,height:100,child:CategoryCover(category:id))))));
      expect(find.byKey(ValueKey('category-cover:$id')),findsOneWidget);
      expect(t.takeException(),isNull);
    }
  });
  testWidgets('Unillustrated topics show contextual cover without altering vocabulary',(t)async{
    final topic=Topic(id:'t999',unitId:'health',title:'Example',emoji:'',
      pages:const [TopicPage(image:'p999.webp',w:100,h:100,book:1)],words:const []);
    await t.pumpWidget(MaterialApp(home:Scaffold(body:TopicCover(topic:topic))));
    expect(find.byKey(const ValueKey('category-cover:health')),findsOneWidget);
    expect(topic.words,isEmpty);
  });
  test('Sound preference persists without changing learning progress',()async{
    SharedPreferences.setMockInitialValues({});
    final p=await ProgressStore.load();
    p.addXp(20);p.updateSettings(soundEffects:false);await p.flush();p.dispose();
    final restored=await ProgressStore.load();
    expect(restored.soundEffects,isFalse);expect(restored.xp,20);restored.dispose();
  });
  test('Sound cues use native channel only when enabled',()async{
    final calls=<String>[];
    final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(UiFeedback.channel,(call)async{
      expect(call.method,'play');calls.add(call.arguments as String);return true;
    });
    try{
      await UiFeedback.play(UiCue.tap,enabled:false);
      expect(calls,isEmpty);
      for(final cue in UiCue.values){await UiFeedback.play(cue,enabled:true);}
      expect(calls,['tap','correct','retry']);
    }finally{messenger.setMockMethodCallHandler(UiFeedback.channel,null);}
  });
}
