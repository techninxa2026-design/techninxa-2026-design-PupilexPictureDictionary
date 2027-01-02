import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/language_rules.dart';
import 'v3_phase_d_test.dart' show approvedFixture;

void main() {
  test('full-scale independent synthetic search preserves order and grading', () {
    final raw=approvedFixture();
    final concepts=records(raw,'concepts');
    final senses=records(raw,'senses');
    final lexemes=records(raw,'lexemes');
    final lessons=records(raw,'lessons');
    for(var i=0;i<3345;i++) {
      final id='synthetic-$i', n=i.toString().padLeft(4,'0');
      concepts.add({'conceptId':id,'categoryId':'test',
        'semanticType':'noun','difficulty':1,'rightsId':'fixture-rights',
        'legacyWordIds': <String>[]});
      senses.add({'senseId':id,'conceptId':id,'meaning':'Synthetic fixture $n',
        'rightsId':'fixture-rights','reviewStatus':'approved','legacyWordIds': <String>[]});
      for(final locale in ['en','bn','es']) {
        lexemes.add({'lexemeId':'$id-$locale','senseId':id,'locale':locale,
          'headword':switch(locale){'en'=>'item $n','bn'=>'শব্দ $n',_=>'árbol $n'},
          'acceptedVariants': <String>[],'examples': <String>[],
          'partOfSpeech':'noun','rightsId':'fixture-rights','reviewStatus':'approved'});
      }
    }
    for(final lesson in lessons) {
      lesson['orderedSenseIds']=[...stringList(lesson['orderedSenseIds'],'ids'),
        for(var i=0;i<3345;i++) 'synthetic-$i'];
    }
    raw['concepts']=concepts;raw['senses']=senses;raw['lexemes']=lexemes;raw['lessons']=lessons;
    final engine=MultilingualEngine.fromCatalog(Catalog.parse(raw),
      verifiedActivePacks:{'fixture-pack@1.0.0'});
    expect(engine.words('en-es'),hasLength(3347));
    expect(engine.words('en-bn'),hasLength(3347));
    expect(engine.words('bn-en'),hasLength(3347));
    for(final courseId in engine.courses.keys) {
      for(final query in ['', 'item 00', 'árbol', 'arbol', 'শব্দ 000', 'bank', 'not-present']) {
        final slow=engine.words(courseId).where((w)=>[w.source,w.target].any((l){
          final q=searchKey(query,l.locale);
          return [l.headword,...l.variants,if(l.plural!=null)l.plural!,
            if(l.transliteration!=null)l.transliteration!].any((v)=>searchKey(v,l.locale).contains(q));
        })).map((w)=>w.senseId).toList();
        for(final offset in [0,50,100,3300]) {
          expect(engine.search(courseId,query,limit:51,offset:offset).map((w)=>w.senseId),
            slow.skip(offset).take(51));
        }
      }
    }
    expect(engine.word('en-es','synthetic-3344').target.headword,'árbol 3344');
    expect(engine.grade('en-es','synthetic-3344','arbol 3344'),Outcome.incorrect);
    expect(engine.grade('en-es','synthetic-3344','árbol 3344'),Outcome.correct);
  });
}
