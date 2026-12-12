import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/screens/speak_screen.dart';
import 'package:pupliex/v3/multilingual/course_recognition.dart';

class FakeRecognition implements SpeechRecognition {
  final selected=<String>[];
  List<String> available=['en_US','bn_BD','es_ES'];
  bool enabled=true, finish=true;
  void Function(String,bool)? callback;
  @override
  Future<bool> initialize(void Function(String) error) async=>enabled;
  @override
  Future<List<String>> locales() async=>available;
  @override
  Future<void> listen(String locale,{required void Function(double) onLevel,required void Function(String,bool) onResult}) async {
    selected.add(locale);callback=onResult;
    onResult('partial',false);
    if(finish) onResult(locale.startsWith('bn')?'আপেল':'manzana',true);
  }
  @override
  Future<void> cancel() async {}
}
void main(){
  test('recognition chooses Bengali and Spanish; missing locales and permission denial do not grade',() async {
    final fake=FakeRecognition(), r=CourseRecognition(fake);
    expect(await r.recognize('bn'), 'আপেল');
    expect(await r.recognize('es'), 'manzana');
    expect(await r.recognize('ar'),isNull);
    fake.enabled=false;
    expect(await r.recognize('en'),isNull);
    expect(fake.selected,['bn_BD','es_ES']);
  });
  test('partial, cancelled and late results never grade',() async {
    final fake=FakeRecognition()..finish=false;
    final r=CourseRecognition(fake,timeout:const Duration(milliseconds:50));
    expect(await r.recognize('bn'),isNull);
    final future=r.recognize('bn');
    await Future<void>.delayed(Duration.zero);
    await r.cancel();
    fake.callback?.call('আপেল',true);
    expect(await future,isNull);
  });
}
