import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/models.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/widgets/px_sheet.dart';
import 'package:pupliex/worlds/kitchen_screen.dart';
import 'package:pupliex/screens/word_card.dart';
import 'kitchen_world_test.dart' show WorldVoice;

void main(){
  testWidgets('Native explorer restores page selection and zoom without scoring', (t)async{
    SharedPreferences.setMockInitialValues({});
    final store=await ProgressStore.load();
    store.updateSettings(haptics:false,autoSpeak:false);
    final voice=WorldVoice(store);
    const a=Word(id:'t028_09',label:'9',text:'refrigerator',kind:'word',page:0,topicId:'t028');
    const b=Word(id:'t028_010',label:'10',text:'freezer',kind:'word',page:1,topicId:'t028');
    final topic=Topic(id:'t028',unitId:'housing',title:'Kitchen',emoji:'',pages:const [
      TopicPage(image:'p001.webp',w:100,h:100,book:1),
      TopicPage(image:'p002.webp',w:100,h:100,book:2)
    ],words:[a,b]);
    t.view.physicalSize=const Size(412,915);
    t.view.devicePixelRatio=1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MultiProvider(providers:[
      ChangeNotifierProvider<ProgressStore>.value(value:store),
      Provider<Speaker>.value(value:voice),
    ],child:MaterialApp(theme:pupilexTheme(Brightness.dark),
      builder:(context,child)=>MediaQuery(data:MediaQuery.of(context).copyWith(disableAnimations:true),child:child!),
      home:MeshWorldScreen(topic:topic,initialWord:a,revealOnSelect:true),
    )));
    await t.pumpAndSettle();
    expect(find.byType(PxSheet),findsOneWidget);
    final sheet=t.widget<DraggableScrollableSheet>(find.byType(DraggableScrollableSheet));
    expect(sheet.minChildSize,.18);expect(sheet.initialChildSize,.42);expect(sheet.maxChildSize,.9);
    final viewer=find.byType(InteractiveViewer);
    final initial=t.widget<InteractiveViewer>(viewer).transformationController!.value.getMaxScaleOnAxis();
    expect(initial,closeTo(2.2,.01));
    Future<void> page(int n)async{
      await t.tap(find.byTooltip('Vocabulary page'));
      await t.pumpAndSettle();
      await t.tap(find.text('Vocabulary page $n'));
      await t.pumpAndSettle();
    }
    await page(2);
    expect(t.widget<InteractiveViewer>(viewer).transformationController!.value.getMaxScaleOnAxis(),1);
    await page(1);
    expect(t.widget<InteractiveViewer>(viewer).transformationController!.value.getMaxScaleOnAxis(),closeTo(2.2,.01));
    sheet.controller!.jumpTo(.9);
    await t.pumpAndSettle();
    expect(find.byType(WordCard),findsOneWidget);
    expect(t.widget<WordCard>(find.byType(WordCard)).word.id,a.id);
    expect(store.xp,0);
    expect(t.takeException(),isNull);
    await t.pumpWidget(const SizedBox());await t.pump();
    await store.flush();store.dispose();
  });
}
