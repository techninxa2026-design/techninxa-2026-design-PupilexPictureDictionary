import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/v3/data/catalog.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_daily_word.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';

import 'v3_phase_d_test.dart' show approvedDirectFixture;
import 'v3_phase_d_speech_test.dart' show FakeVoice;

void main() {
  final engine = MultilingualEngine.fromCatalog(
    Catalog.parse(approvedDirectFixture()),
    verifiedActivePacks: {'fixture-pack@1.0.0'},
  );
  const course = 'en-bn';
  final morning = DateTime(2026, 1, 3, 8),
      evening = DateTime(2026, 1, 3, 22),
      nextDay = DateTime(2026, 1, 4, 8);

  test(
    'Reviewed daily word follows the local day and exact approved course order',
    () {
      final today = dailyReviewedWord(engine, course, morning)!;
      expect(
        dailyReviewedWord(engine, course, evening)!.senseId,
        today.senseId,
      );
      expect(
        dailyReviewedWord(engine, course, nextDay)!.senseId,
        isNot(today.senseId),
      );
      expect(today.target.locale, 'bn');
      expect(dailyReviewedWord(engine, 'en-es', morning)!.target.locale, 'es');
      expect(dailyReviewedWord(engine, 'unknown', morning), isNull);
    },
  );

  testWidgets(
    'Daily word card pronounces only its actual target locale and opens exact word',
    (t) async {
      final voice = FakeVoice();
      String? opened;
      final word = dailyReviewedWord(engine, course, morning)!;
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CourseDailyWordCard(
              engine: engine,
              courseId: course,
              now: morning,
              speechService: CourseSpeech(voice),
              onOpenWord: (_, w) async {
                opened = w.senseId;
              },
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text(word.target.headword), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('reviewed-daily-word-speaker')));
      await t.pumpAndSettle();
      expect(voice.calls, contains('locale:bn-BD'));
      expect(voice.calls, contains('say:${word.target.headword}:false'));
      await t.tap(find.byKey(const ValueKey('reviewed-daily-word-open')));
      await t.pumpAndSettle();
      expect(opened, word.senseId);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
