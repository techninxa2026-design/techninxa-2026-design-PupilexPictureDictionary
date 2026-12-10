import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/widgets/motion.dart';

void main(){
 testWidgets('Arrival preserves child state across inactive tabs',(t)async{
   final active=ValueNotifier<bool>(true);addTearDown(active.dispose);
   await t.pumpWidget(MaterialApp(home:Scaffold(body:ValueListenableBuilder<bool>(
     valueListenable:active,builder:(context,value,_)=>TickerMode(enabled:value,
       child:PageArrival(active:value,child:const TextField(key:ValueKey('input'))))))));
   await t.pumpAndSettle();
   await t.enterText(find.byKey(const ValueKey('input')),'kept');
   active.value=false;await t.pump();active.value=true;await t.pumpAndSettle();
   expect(find.text('kept'),findsOneWidget);
   expect(t.takeException(),isNull);
 });
 testWidgets('Progress animates to target and settles',(t)async{
   final v=ValueNotifier<double>(.2);addTearDown(v.dispose);
   await t.pumpWidget(MaterialApp(home:Scaffold(body:ValueListenableBuilder<double>(
     valueListenable:v,builder:(context,value,_)=>MotionProgress(value:value)))));
   await t.pumpAndSettle();
   expect(t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,.2);
   v.value=.8;await t.pump();await t.pump(const Duration(milliseconds:120));
   final middle=t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value!;
   expect(middle,greaterThan(.2));expect(middle,lessThan(.8));
   await t.pumpAndSettle();
   expect(t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,.8);
 });
 testWidgets('Reduced motion has immediate progress and finite art',(t)async{
   await t.pumpWidget(MaterialApp(home:MediaQuery(data:const MediaQueryData(disableAnimations:true),
     child:Scaffold(body:Column(children:[const MotionProgress(value:.7),
       const SizedBox(height:80,child:ArtReveal(child:Text('art')))])))));
   expect(t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value,.7);
   await t.pumpAndSettle();
   expect(find.text('art'),findsOneWidget);expect(t.takeException(),isNull);
 });
}
