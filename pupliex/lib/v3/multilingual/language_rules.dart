import 'package:characters/characters.dart';
import 'package:unorm_dart/unorm_dart.dart' as unicode;

import '../data/models.dart';

/// Search and grading deliberately preserve accents, vowel marks, joiners and
/// script distinctions. Only canonical equivalents, case and whitespace fold.
String answerKey(String text) =>
    unicode.nfc(unicode.nfc(text).trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase());

List<String> graphemeTiles(String text) =>
    List.unmodifiable(unicode.nfc(text).characters);

bool acceptsLexeme(Lexeme lexeme, String answer) {
  if (lexeme.reviewStatus != 'approved') return false;
  final key = answerKey(answer);
  return key.isNotEmpty &&
      [lexeme.headword, ...lexeme.variants].any((v) => answerKey(v) == key);
}

/// Accent-insensitive Latin search is a discovery aid only, never a grade.
/// Keep ñ distinct from n and preserve Bengali signs and conjuncts.
String searchKey(String text, String locale) {
  final key = answerKey(text);
  final language = localeTag(locale).split('-').first;
  if (!{'en','es'}.contains(language)) return key;
  return unicode.nfc(unicode.nfd(key).replaceAll(RegExp(r'[\u0300\u0301\u0308]'), ''));
}

String? matchingVoiceLocale(String requested, Iterable<String> available) {
  String key(String x) => x.replaceAll('_','-').toLowerCase();
  final desired = key(localeTag(requested));
  final language = desired.split('-').first;
  final candidates = available.where((x) => key(x).split('-').first == language).toList()..sort();
  for(final x in candidates) {
    if(key(x)==desired) return x;
  }
  return candidates.isEmpty ? null : candidates.first;
}

bool localeIsRtl(String locale) {
  final parts=localeTag(locale).split('-');
  if(parts.contains('Latn')) return false;
  if(parts.any((x)=>{'Arab','Hebr','Thaa','Nkoo','Adlm','Rohg','Syrc','Samr','Mand'}.contains(x))) return true;
  return {'ar','fa','he','ur','ps','sd','dv','yi','ug'}.contains(parts.first);
}
