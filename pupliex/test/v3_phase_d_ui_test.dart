import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/l10n/ui_locale.dart';
import 'package:pupliex/l10n/ui_text.dart';
import 'package:pupliex/widgets/px_button.dart';

void main() {
  test('Interface language persists independently from course selection',() async {
    SharedPreferences.setMockInitialValues({'pupilex.v3.selectedCourse':'en-bn'});
    final controller=UiLocaleController();
    addTearDown(controller.dispose);
    expect(await controller.choose('bn'),isTrue);
    expect(await UiLocaleController.load(),'bn');
    expect(await controller.choose('es'),isTrue);
    expect(await UiLocaleController.load(),'es');
    expect(await controller.choose('unknown'),isFalse);
    final prefs=await SharedPreferences.getInstance();
    expect(prefs.getString('pupilex.v3.selectedCourse'),'en-bn');
    expect(controller.locale.languageCode,'es');
  });
  testWidgets('Localized copy updates on the existing route without changing learning text',(t) async {
    SharedPreferences.setMockInitialValues({});
    final controller=UiLocaleController();
    addTearDown(controller.dispose);
    await t.pumpWidget(ChangeNotifierProvider.value(value:controller,
      child:Consumer<UiLocaleController>(builder:(context,locale,_)=>MaterialApp(
        locale:locale.locale,
        supportedLocales:AppLocalizations.supportedLocales,
        localizationsDelegates:pupilexLocalizationDelegates,
        home:const Scaffold(body:Column(children:[
          UiText('Discover words.'),
          PxButton(label:'Continue'),
          Text('apple'),
        ])),
      ))));
    await t.pumpAndSettle();
    expect(find.text('Discover words.'),findsOneWidget);
    expect(await controller.choose('bn'),isTrue);
    await t.pumpAndSettle();
    expect(find.text('শব্দ আবিষ্কার করুন।'),findsOneWidget);
    expect(MaterialLocalizations.of(t.element(find.byType(Scaffold))).backButtonTooltip, isNot('Back'));
    expect(find.text('চালিয়ে যান'),findsOneWidget);
    expect(find.text('apple'),findsOneWidget);
    expect(await controller.choose('es'),isTrue);
    await t.pumpAndSettle();
    expect(find.text('Descubre palabras.'),findsOneWidget);
    expect(find.text('Continuar'),findsOneWidget);
    expect(find.text('apple'),findsOneWidget);
    expect(t.takeException(),isNull);
  });
}
