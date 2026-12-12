import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/theme/tokens.dart';
import 'package:pupliex/widgets/px_button.dart';
import 'package:pupliex/widgets/px_progress.dart';
import 'package:pupliex/widgets/px_sheet.dart';

Widget host(Widget child, {Brightness brightness=Brightness.light,
  bool reduced=false, double scale=1}) => MaterialApp(
  theme:pupilexTheme(brightness),
  builder:(context,body)=>MediaQuery(
    data:MediaQuery.of(context).copyWith(
      disableAnimations:reduced,textScaler:TextScaler.linear(scale)),
    child:body!,
  ),
  home:Scaffold(body:Center(child:child)),
);

void main(){
  testWidgets('progress bumps on combo increase only, and not in reduced motion',(t)async{
    Future<void> mount(int combo,{bool reduced=false})=>t.pumpWidget(host(
      SizedBox(width:200,child:PxProgressBar(value:.5,combo:combo)),
      reduced:reduced,
    ));
    double scaleY()=>t.widget<Transform>(find.descendant(
      of:find.byType(PxProgressBar),matching:find.byType(Transform),
    ).first).transform.storage[5];
    await mount(0);
    await t.pumpAndSettle();
    expect(scaleY(),1);
    await mount(1);
    await t.pump(const Duration(milliseconds:100));
    expect(scaleY(),greaterThan(1));
    await t.pumpAndSettle();
    expect(scaleY(),1);
    await mount(0);
    await t.pump(const Duration(milliseconds:100));
    expect(scaleY(),1);
    await mount(3,reduced:true);
    await t.pump(const Duration(milliseconds:100));
    expect(scaleY(),1);
  });

  for(final brightness in Brightness.values){
    for(final size in [const Size(360,640),const Size(412,915)]){
      testWidgets('keycaps fit at 200 percent: ${brightness.name} ${size.width}',(t)async{
        t.view.physicalSize=size;
        t.view.devicePixelRatio=1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        var calls=0;
        await t.pumpWidget(host(Padding(
          padding:const EdgeInsets.all(PxTokens.s20),
          child:Column(mainAxisSize:MainAxisSize.min,children:[
            PxButton(label:'Continue learning vocabulary',icon:Icons.play_arrow_rounded,onTap:()=>calls++),
            const PxButton(label:'Unavailable'),
          ]),
        ),brightness:brightness,reduced:true,scale:2));
        await t.pumpAndSettle();
        for(final e in find.byType(PxButton).evaluate()){
          final bounds=t.getSize(find.byWidget(e.widget));
          expect(bounds.width,greaterThanOrEqualTo(PxTokens.target));
          expect(bounds.height,greaterThanOrEqualTo(PxTokens.target));
        }
        await t.tap(find.text('Continue learning vocabulary'));
        await t.pumpAndSettle();
        await t.tap(find.text('Unavailable'));
        await t.pumpAndSettle();
        expect(calls,1);
        expect(t.takeException(),isNull);
      });
    }
  }

  testWidgets('toast replacement, timeout and dismissal remain safe',(t)async{
    await t.pumpWidget(host(Builder(builder:(context)=>Column(
      mainAxisSize:MainAxisSize.min,children:[
        TextButton(onPressed:()=>PxToast.show(context,'First'),child:const Text('Show first')),
        TextButton(onPressed:()=>PxToast.show(context,'Second'),child:const Text('Show second')),
      ],
    )),reduced:true));
    await t.tap(find.text('Show first'));
    await t.pump(const Duration(milliseconds:80));
    expect(find.text('First'),findsOneWidget);
    await t.tap(find.text('Show second'));
    await t.pump(const Duration(milliseconds:80));
    expect(find.text('First'),findsNothing);
    expect(find.text('Second'),findsOneWidget);
    await t.pump(const Duration(seconds:2));
    await t.pump();
    expect(find.text('Second'),findsNothing);
    await t.tap(find.text('Show first'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Dismiss notification'));
    await t.pumpAndSettle();
    expect(find.text('First'),findsNothing);
    expect(t.takeException(),isNull);
  });
}
