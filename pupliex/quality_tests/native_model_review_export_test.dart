import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/repository.dart';
import 'package:pupliex/worlds/native_model_review.dart';
void main(){TestWidgetsFlutterBinding.ensureInitialized();
 test('Export an UNAPPROVED native review inventory from the authorized local dataset',()async{
 expect(File('assets/data/pupilex.json').existsSync(),isTrue,reason:'Install authorized local vocabulary first.');
 final repo=await Repository.load();
 expect(repo.wordCount,2786);
 final rows=[for(final w in repo.allWords){'id':w.id,'topic':w.topicId,'text':w.text,'fingerprint':nativeReviewFingerprint(w),'reviewed':false}];
 final file=File('build/native_model_review_draft.json');file.parent.createSync(recursive:true);
 await file.writeAsString(const JsonEncoder.withIndent('  ').convert({'version':1,'draft':true,'entries':rows}));
 expect(rows.length,2786);
 },timeout:const Timeout(Duration(minutes:5)));
}
