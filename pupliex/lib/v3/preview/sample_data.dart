import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../multilingual/language_rules.dart';
import '../pilot/pilot_catalog.dart';
import 'edition.dart';

/// Samples cannot create a Course, validate answers or write learning events.
typedef SampleText = ({String word, String example});
typedef SampleLesson = ({String title, List<SampleCard> cards});
typedef SampleDirection = ({
  String from,
  String to,
  List<SampleLesson> lessons,
});

final class SampleCard {
  final String id;
  final Map<String, SampleText> text;
  final PilotAsset picture;
  final AssetBundle _bundle;
  SampleCard._(this.id, this.text, this.picture, this._bundle);

  Future<Uint8List> image(ImageRole role) async {
    requireData(studyPreviewAllowed, 'Development samples only');
    final variant = picture.variants[role]!;
    final data = await _bundle.load(
      'content/v3_pilot/compiled/${variant.path}',
    );
    final bytes = Uint8List.sublistView(data);
    requireData(
      bytes.length == variant.byteCount &&
          sha256.convert(bytes).toString() == variant.hash,
      'Sample picture revision changed',
    );
    return bytes;
  }

  bool matches(String query, SampleDirection direction) {
    for (final locale in [direction.from, direction.to]) {
      final key = searchKey(query, locale);
      if (key.isNotEmpty &&
          searchKey(text[locale]!.word, locale).contains(key)) {
        return true;
      }
    }
    return false;
  }
}

Future<List<SampleDirection>> loadSamples({AssetBundle? bundle}) async {
  requireData(studyPreviewAllowed, 'Development samples only');
  final source = bundle ?? rootBundle;
  Future<Json> file(String name, [String? hash]) async {
    final bytes = Uint8List.sublistView(
      await source.load('content/v3_pilot/$name.json'),
    );
    requireData(
      bytes.length <= 2 * 1024 * 1024 &&
          (hash == null || sha256.convert(bytes).toString() == hash),
      'Stale lesson input',
    );
    final json = jsonMap(jsonDecode(utf8.decode(bytes)));
    requireData(json['schemaVersion'] == 1, 'Unsupported draft version');
    return json;
  }

  final curriculum = await file('course_review_candidates');
  requireData(
    curriculum['kind'] == 'editorial-course-proposals-only' &&
        curriculum['reviewStatus'] == 'pending' &&
        curriculum['releaseReady'] == false,
    'Expected ungraded drafts',
  );
  final lexemes = await file(
    'lexeme_review_candidates',
    requiredText(curriculum['lexemeRevision'], 'words'),
  );
  final media = await file(
    'compiled/manifest',
    requiredText(curriculum['mediaRevision'], 'media'),
  );
  requireData(
    lexemes['reviewStatus'] == 'pending' &&
        media['status'] == 'candidate-review-only',
    'Expected unreviewed samples',
  );
  final pictures = <String, PilotAsset>{};
  for (final row in records(media, 'media')) {
    if (row['type'] == 'scene') continue;
    final pic = PilotAsset.fromJson(row);
    requireData(
      !pic.visualApproved &&
          !pic.gradedApproved &&
          !pic.rightsApproved &&
          !pictures.containsKey(pic.senseId),
      'Invalid sample picture',
    );
    pictures[pic.senseId!] = pic;
  }
  final cards = <String, SampleCard>{};
  for (final row in records(lexemes, 'records')) {
    final id = stableId(row['senseId']);
    final picture = pictures.remove(id);
    requireData(picture != null, 'Missing or repeated sample picture');
    final texts = <String, SampleText>{};
    for (final entry in records(row, 'lexemes')) {
      final locale = localeTag(entry['locale']);
      requireData(
        {'en', 'bn', 'es'}.contains(locale) &&
            !texts.containsKey(locale) &&
            entry['reviewStatus'] == 'pending',
        'Invalid sample language',
      );
      texts[locale] = (
        word: requiredText(entry['headword'], 'word'),
        example: stringList(entry['examples'], 'examples').single,
      );
    }
    requireData(texts.length == 3, 'Missing translation');
    cards[id] = SampleCard._(id, Map.unmodifiable(texts), picture!, source);
  }
  requireData(pictures.isEmpty && cards.length == 100, 'Incomplete pilot');
  final pairs = {'en-bn', 'en-es', 'bn-en'};
  final result = <SampleDirection>[];
  for (final row in records(curriculum, 'courses')) {
    final from = localeTag(row['sourceLocale']),
        to = localeTag(row['targetLocale']);
    requireData(
      pairs.remove('$from-$to') &&
          row['courseId'] == '$from-$to' &&
          row['reviewStatus'] == 'pending' &&
          row['signedPack'] == null &&
          row['releaseEligible'] == false,
      'Invalid sample direction',
    );
    final lessons = <SampleLesson>[];
    final remaining = cards.keys.toSet();
    for (final lesson in records(row, 'lessons')) {
      final ids = stringList(lesson['senseIds'], 'lesson cards');
      requireData(
        ids.length == 10 &&
            ids.every(remaining.remove) &&
            lesson['position'] == lessons.length + 1 &&
            lesson['reviewStatus'] == 'pending' &&
            stringList(lesson['gradedCapabilities'], 'capabilities').isEmpty,
        'Invalid sample lesson',
      );
      lessons.add((
        title: requiredText(lesson['titleDraft'], 'lesson title'),
        cards: List<SampleCard>.unmodifiable(ids.map((id) => cards[id]!)),
      ));
    }
    requireData(remaining.isEmpty, 'Incomplete sample lessons');
    result.add((
      from: from,
      to: to,
      lessons: List<SampleLesson>.unmodifiable(lessons),
    ));
  }
  requireData(pairs.isEmpty, 'Incomplete sample directions');
  return List.unmodifiable(result);
}

/// Independent Gregorian study deck. Never part of the signed-pack parser.
typedef MonthName = Map<String, String>;

Future<List<MonthName>> loadMonths({AssetBundle? bundle}) async {
  requireData(studyPreviewAllowed, 'Development samples only');
  final data = await (bundle ?? rootBundle).load(
    'content/v3_pilot/month_sequence_review_candidates.json',
  );
  requireData(data.lengthInBytes < 65536, 'Month deck too large');
  return parseMonths(
    jsonMap(jsonDecode(utf8.decode(Uint8List.sublistView(data)))),
  );
}

@visibleForTesting
List<MonthName> parseMonths(Json data) {
  requireData(
    data['schemaVersion'] == 1 &&
        data['calendar'] == 'Gregorian' &&
        data['status'] == 'editorial-candidates-only' &&
        data['reviewStatus'] == 'pending-native-editorial-and-rights-review' &&
        data['releaseEligible'] == false &&
        data['pictureOnlyGrading'] == false &&
        data['partOfPilotCurriculum'] == false &&
        stringList(data['gradedCapabilities'], 'capabilities').isEmpty,
    'Expected independent ungraded months',
  );
  final result = <MonthName>[];
  for (final row in records(data, 'records')) {
    final position = result.length + 1;
    requireData(
      row['ordinal'] == position &&
          row['id'] ==
              'calendar-month-${position.toString().padLeft(2, '0')}' &&
          row['reviewStatus'] == 'pending' &&
          stringList(row['gradedCapabilities'], 'capabilities').isEmpty,
      'Unexpected calendar order',
    );
    final names = jsonMap(row['lexemes']);
    requireData(names.length == 3, 'Invalid language set');
    final entry = {
      for (final code in const ['en', 'bn', 'es'])
        code: requiredText(names[code], code),
    };
    requireData(
      !result.any(
        (prior) => entry.keys.any((code) => prior[code] == entry[code]),
      ),
      'Duplicate month',
    );
    result.add(Map.unmodifiable(entry));
  }
  requireData(result.length == 12, 'Incomplete Gregorian deck');
  return List.unmodifiable(result);
}
