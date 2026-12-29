import 'dart:convert';

typedef Json = Map<String, dynamic>;

final class DataViolation implements Exception {
  final String message;
  const DataViolation(this.message);
  @override
  String toString() => 'V3 data: $message';
}

void requireData(bool condition, String message) {
  if (!condition) {
    throw DataViolation(message);
  }
}

String requiredText(Object? value, String field) {
  requireData(value is String && value.trim().isNotEmpty, 'Invalid $field');
  return value as String;
}

String stableId(Object? value) {
  final id = requiredText(value, 'ID');
  requireData(
    id.length <= 160 && !id.contains(RegExp(r'[\x00-\x1f]')),
    'Invalid ID',
  );
  return id;
}

String localeTag(Object? value) {
  final tag = requiredText(value, 'locale');
  requireData(
    RegExp(r'^[a-z]{2,8}(?:-[A-Za-z0-9]{1,8})*$').hasMatch(tag),
    'Invalid locale $tag',
  );
  return tag;
}

List<String> stringList(Object? value, String field) {
  requireData(value is List, 'Invalid $field');
  final result = (value as List).map((v) => requiredText(v, field)).toList();
  requireData(result.toSet().length == result.length, 'Duplicate $field');
  return List.unmodifiable(result);
}

int nonnegative(Object? value, String field) {
  requireData(value is int && value >= 0, 'Invalid $field');
  return value as int;
}

Json jsonMap(Object? value) {
  requireData(value is Map<String, dynamic>, 'Expected JSON object');
  return value as Json;
}

List<Json> records(Json root, String key) {
  final value = root[key];
  requireData(value is List, 'Missing $key array');
  return (value as List).map(jsonMap).toList();
}

String canonicalJson(Object? value) {
  Object? ordered(Object? x) {
    if (x is Map<String, dynamic>) {
      final keys = x.keys.toList()..sort();
      return <String, Object?>{for (final key in keys) key: ordered(x[key])};
    }
    if (x is List) {
      return x.map(ordered).toList();
    }
    requireData(
      x == null || x is String || x is int || x is bool,
      'Non-canonical value',
    );
    return x;
  }

  return jsonEncode(ordered(value));
}

enum Skill {
  legacyComposite,
  recognition,
  listening,
  production,
  speech,
  scene,
}

enum Outcome { correct, incorrect, ungraded }

final class Concept {
  final String id, categoryId, semanticType, rightsId;
  final int difficulty;
  final List<String> legacyIds;
  Concept.fromJson(Json j)
    : id = stableId(j['conceptId']),
      categoryId = stableId(j['categoryId']),
      semanticType = requiredText(j['semanticType'], 'semanticType'),
      rightsId = stableId(j['rightsId']),
      difficulty = nonnegative(j['difficulty'], 'difficulty'),
      legacyIds = stringList(j['legacyWordIds'], 'legacyWordIds') {
    requireData(
      {
        'noun',
        'action',
        'abstract',
        'phrase',
        'reference',
      }.contains(semanticType),
      'Unknown semantic type',
    );
    requireData(difficulty >= 1 && difficulty <= 5, 'Invalid difficulty');
  }
}

final class Sense {
  final String id, conceptId, meaning, rightsId, reviewStatus;
  final List<String> legacyIds;
  Sense.fromJson(Json j)
    : id = stableId(j['senseId']),
      conceptId = stableId(j['conceptId']),
      meaning = requiredText(j['meaning'], 'meaning'),
      rightsId = stableId(j['rightsId']),
      reviewStatus = requiredText(j['reviewStatus'], 'reviewStatus'),
      legacyIds = stringList(j['legacyWordIds'], 'legacyWordIds') {
    requireData(
      {'pending', 'approved', 'rejected'}.contains(reviewStatus),
      'Invalid sense review',
    );
  }
}

final class Lexeme {
  final String id,
      senseId,
      locale,
      headword,
      partOfSpeech,
      rightsId,
      reviewStatus;
  final List<String> variants, examples;
  final String? gender, plural, ipa, transliteration;
  Lexeme.fromJson(Json j)
    : id = stableId(j['lexemeId']),
      senseId = stableId(j['senseId']),
      locale = localeTag(j['locale']),
      headword = requiredText(j['headword'], 'headword'),
      partOfSpeech = requiredText(j['partOfSpeech'], 'partOfSpeech'),
      rightsId = stableId(j['rightsId']),
      reviewStatus = requiredText(j['reviewStatus'], 'reviewStatus'),
      variants = stringList(j['acceptedVariants'], 'acceptedVariants'),
      examples = stringList(j['examples'], 'examples'),
      gender = j['gender'] as String?,
      plural = j['plural'] as String?,
      ipa = j['ipa'] as String?,
      transliteration = j['transliteration'] as String? {
    requireData(
      {'pending', 'approved', 'rejected'}.contains(reviewStatus),
      'Invalid lexeme review',
    );
  }
}

final class Course {
  final String id, sourceLocale, targetLocale, reviewStatus;
  final List<String> lessonIds, capabilities;
  final List<Json> packVersions;
  Course.fromJson(Json j)
    : id = stableId(j['courseId']),
      sourceLocale = localeTag(j['sourceLocale']),
      targetLocale = localeTag(j['targetLocale']),
      reviewStatus = requiredText(j['reviewStatus'], 'reviewStatus'),
      lessonIds = stringList(j['lessonIds'], 'lessonIds'),
      capabilities = stringList(j['capabilities'], 'capabilities'),
      packVersions = List.unmodifiable(records(j, 'packVersions')) {
    requireData(
      sourceLocale != targetLocale && id != 'legacy-en',
      'Reserved or invalid course',
    );
    requireData(
      {'pending', 'approved', 'rejected'}.contains(reviewStatus),
      'Invalid course review',
    );
    requireData(packVersions.isNotEmpty, 'Course requires versioned packs');
  }
}

final class LearningEvent {
  final String id, profileId, courseId, senseId, sessionId;
  final Skill skill;
  final Outcome outcome;
  final bool firstAttempt;
  final int timestamp, earnedXp;
  final String? response, cueKind;
  LearningEvent({
    required this.id,
    required this.profileId,
    required this.courseId,
    required this.senseId,
    required this.sessionId,
    required this.skill,
    required this.outcome,
    required this.firstAttempt,
    required this.timestamp,
    required this.earnedXp,
    this.response,
    this.cueKind,
  }) {
    for (final v in [id, profileId, courseId, senseId, sessionId]) {
      stableId(v);
    }
    nonnegative(timestamp, 'timestamp');
    nonnegative(earnedXp, 'earnedXp');
    requireData(
      cueKind == null || (cueKind == 'picture' && skill == Skill.recognition),
      'Invalid reviewed cue classification',
    );
    requireData(
      skill != Skill.legacyComposite && courseId != 'legacy-en',
      'Legacy course is import only',
    );
    requireData(
      (firstAttempt && outcome == Outcome.correct) || earnedXp == 0,
      'Invalid reward',
    );
  }
  Json toJson() => {
    'eventId': id,
    'profileId': profileId,
    'courseId': courseId,
    'senseId': senseId,
    'sessionId': sessionId,
    'skill': skill.name,
    'correctness': outcome.name,
    'firstAttempt': firstAttempt,
    'timestamp': timestamp,
    'earnedXp': earnedXp,
    'response': response,
    if (cueKind != null) 'cueKind': cueKind,
  };
}
