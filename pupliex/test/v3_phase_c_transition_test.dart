import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/transition/reviewed_bindings.dart';

Json binding(String id, String sense) => {
  'wordId': id,
  'senseId': sense,
  'assetId': 'asset-$sense',
  'masterSha256': List.filled(64, 'a').join(),
  'reviewStatus': 'approved',
  'reviewerId': 'synthetic-test-reviewer',
  'reviewedAt': 1,
  'imageRevision': 1,
};

Json page(String topic, int index) => {
  'topicId': topic,
  'sceneId': 'scene-$index',
  'page': index,
  'imageRevision': 1,
  'reviewerId': 'synthetic-test-reviewer',
  'reviewStatus': 'approved',
  'reviewedAt': 1,
  'wordSenses': <String, dynamic>{},
};

Json plan(List<Json> words, List<Json> pages) => {
  'schemaVersion': 1,
  'words': words,
  'pages': pages,
};

Repository fixture() => Repository.fromJson({
  'units': [
    {'id':'unit','title':'Fixture','emoji':'x','color':'087C9D','topics':['topic']},
  ],
  'topics': [
    {'id':'topic','unit':'unit','title':'Fixture','emoji':'x',
     'pages':[{'image':'p1.webp','w':100,'h':100,'book':1},{'image':'p2.webp','w':100,'h':100,'book':2}],
     'words':[
       {'id':'bank-river-old','label':'1','text':'bank','kind':'word','page':0},
       {'id':'bank-money-old','label':'2','text':'bank','kind':'word','page':1},
     ]},
  ],
});

void main() {
  test('homographs require explicit separate stable IDs; partial coverage fails', () {
    final repo = fixture();
    final incomplete = TransitionBindings.parse(plan(
      [binding('bank-money-old','financial-bank')], [page('topic',0)]));
    expect(incomplete.missingCoverage(repo), ['word:bank-river-old','page:topic:1']);
    final complete = TransitionBindings.parse(plan([
      binding('bank-money-old','financial-bank'),
      binding('bank-river-old','river-bank'),
    ], [page('topic',0),page('topic',1)]));
    expect(complete.missingCoverage(repo), isEmpty);
    expect(complete.words['bank-money-old']!.senseId, isNot(complete.words['bank-river-old']!.senseId));
    expect(complete.words.containsKey('bank'), isFalse);
  });
  test('duplicate, pending, and stale metadata cannot masquerade as reviewed mappings', () {
    final row = binding('bank-money-old','financial-bank');
    expect(() => TransitionBindings.parse(plan([row,row],[])), throwsA(isA<DataViolation>()));
    expect(() => TransitionBindings.parse(plan([], [page('topic',0),page('topic',0)])), throwsA(isA<DataViolation>()));
    expect(() => TransitionBindings.parse(plan([{...row,'reviewStatus':'pending'}],[])), throwsA(isA<DataViolation>()));
    expect(() => TransitionBindings.parse(plan([{...row,'imageRevision':0}],[])), throwsA(isA<DataViolation>()));
    expect(() => TransitionBindings.parse(plan([{...row,'masterSha256':'fake'}],[])), throwsA(isA<DataViolation>()));
  });
}
