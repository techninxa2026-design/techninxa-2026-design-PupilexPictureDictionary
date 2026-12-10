import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/learning.dart';
void main(){
 testWidgets('Home and practice destinations', (tester) async {
  SharedPreferences.setMockInitialValues({});
  final s=Learning(await SharedPreferences.getInstance())..load();
  await tester.pumpWidget(Pupilex(s));
  expect(find.text('Pupilex'),findsOneWidget);
  expect(find.text('Start learning'),findsOneWidget);
  await tester.tap(find.text('Practice'));
  await tester.pumpAndSettle();
  expect(find.text('Train your memory'),findsOneWidget);
  expect(find.text('Flashcards'),findsOneWidget);
 });
}
