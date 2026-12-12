import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/multilingual/language_rules.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'v3_phase_a_test.dart' show fixtureCatalog;

void main() {
  test('Spanish accents normalize canonically but are never dropped for scoring',(){
    expect(answerKey('  ÁRBOL  '),answerKey('árbol'));
    expect(answerKey('si'),isNot(answerKey('sí')));
    expect(searchKey('Árbol','es'),'arbol');
    expect(searchKey('año','es'),isNot(searchKey('ano','es')));
  });
  test('Bengali signs are retained and input uses grapheme boundaries',(){
    expect(answerKey('কাল'),isNot(answerKey('কল')));
    expect(graphemeTiles('কা'),hasLength(1));
    expect(graphemeTiles('á'),['á']);
    expect(searchKey('কাল','bn'),isNot(searchKey('কল','bn')));
  });
  test('Voice selection never silently switches languages; direction respects script',(){
    expect(matchingVoiceLocale('bn-BD',['en_US','bn_IN','bn_BD']),'bn_BD');
    expect(matchingVoiceLocale('es-MX',['es_ES','en_US']),'es_ES');
    expect(matchingVoiceLocale('bn',['en_US']),isNull);
    expect(localeIsRtl('ar'),isTrue);
    expect(localeIsRtl('az-Arab'),isTrue);
    expect(localeIsRtl('ar-Latn'),isFalse);
    expect(localeIsRtl('bn'),isFalse);
  });
  test('Pending or unverified courses never become advertised learning courses',(){
    final c=Catalog.parse(fixtureCatalog());
    expect(MultilingualEngine.fromCatalog(c,verifiedActivePacks:{'fixture-pack@1.0.0'}).courses,isEmpty);
  });
  test('Synthetic approved catalog preserves source/target direction and homographs',(){
    final raw=fixtureCatalog();
    for(final key in ['rights','senses','lexemes','courses']) {
      for(final row in records(raw,key)) {
        row['reviewStatus']='approved';
        if(key=='rights') {
          row['commercialUse']=true;row['redistribution']=true;
          row['reviewerId']='synthetic-test-only';row['reviewedAt']=1;
        }
        if(key=='lexemes') {
          final s=row['senseId']=='bank-finance';
          row['headword']=switch(row['locale']) {
            'en'=>'bank','bn'=>s?'ব্যাংক':'তীর','es'=>s?'banco':'orilla',_=>throw StateError('locale'),
          };
        }
      }
    }
    final c=Catalog.parse(raw);
    expect(MultilingualEngine.fromCatalog(c,verifiedActivePacks:{}).courses,isEmpty);
    final e=MultilingualEngine.fromCatalog(c,verifiedActivePacks:{'fixture-pack@1.0.0'});
    expect(e.courses,hasLength(3));
    expect(e.search('en-bn','bank'),hasLength(2));
    expect(e.search('en-bn','banco'),isEmpty);
    expect(e.grade('en-bn','bank-finance','ব্যাংক'),Outcome.correct);
    expect(e.grade('en-bn','bank-finance','bank'),Outcome.incorrect);
    expect(e.grade('bn-en','bank-finance','bank'),Outcome.correct);
    expect(e.grade('en-es','bank-river','orilla'),Outcome.correct);
    expect(e.grade('en-es','bank-river','banco'),Outcome.incorrect);
  });
}
