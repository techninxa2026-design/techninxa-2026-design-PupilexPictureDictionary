import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pupliex/v3/data/models.dart' show DataViolation;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/l10n/ui_locale.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/v3/multilingual/course_speech.dart';
import 'package:pupliex/v3/pilot/pilot_catalog.dart';
import 'package:pupliex/v3/preview/sample_data.dart';
import 'package:pupliex/v3/preview/sample_lessons.dart';

import 'v3_phase_d_speech_test.dart' show FakeVoice;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'All 30 sample lessons have 100 distinct ungraded pictures per direction',
    () async {
      final samples = await loadSamples();
      expect(samples.map((s) => '${s.from}-${s.to}').toSet(), {
        'en-bn',
        'en-es',
        'bn-en',
      });
      for (final course in samples) {
        expect(course.lessons, hasLength(10));
        final cards = course.lessons.expand((l) => l.cards);
        expect(cards.map((c) => c.id).toSet(), hasLength(100));
        expect(cards.every((c) => c.picture.capabilities.isEmpty), isTrue);
      }
      for (final card in samples.first.lessons.expand((l) => l.cards)) {
        expect(await card.image(ImageRole.low), isNotEmpty);
        expect(await card.image(ImageRole.thumb), isNotEmpty);
        for (final language in ['en', 'bn', 'es']) {
          expect(card.text[language]!.example, isNotEmpty);
        }
      }
      final apple = samples.first.lessons.first.cards.first;
      expect(apple.matches('আপেল', samples.first), isTrue);
      expect(apple.matches('manzana', samples.first), isFalse);
      expect(apple.matches('MANZANA', samples[1]), isTrue);
    },
  );

  testWidgets(
    'Clean debug install opens localized study samples without a profile or signed import',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      await t.pumpWidget(const ResourceSetup(initialLocale: 'bn'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('explore-sample-lessons')));
      await t.pump();
      for (
        var i = 0;
        i < 50 && find.byType(TextField).evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 80));
      }
      await t.pumpAndSettle();
      expect(find.text('খাবার ও ফল'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'আপেল');
      await t.pumpAndSettle();
      expect(find.text('apple'), findsOneWidget);
      await t.tap(find.text('apple'));
      await t.pumpAndSettle();
      expect(find.text('I eat an apple at breakfast.'), findsOneWidget);
      expect(find.text('আপেল'), findsNothing);
      await t.tap(find.byKey(const ValueKey('sample-reveal')));
      await t.pumpAndSettle();
      expect(find.text('আপেল'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    },
  );

  testWidgets(
    'Revealing and changing a word selects the correct voice and clears the old translation',
    (t) async {
      final courses = (await t.runAsync(() => loadSamples()))!;
      final voice = FakeVoice();
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: pupilexLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('es'),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: SampleStudy(
            direction: courses[1],
            lesson: courses[1].lessons.first,
            speech: CourseSpeech(voice),
          ),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(String key) async {
        final target = find.byKey(ValueKey(key));
        await t.scrollUntilVisible(target, 160);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap('sample-listen:en');
      await tap('sample-reveal');
      await tap('sample-listen:es');
      expect(
        voice.calls,
        containsAllInOrder([
          'locale:en-US',
          'say:apple:false',
          'locale:es-ES',
          'say:manzana:false',
        ]),
      );
      await tap('sample-next');
      expect(find.text('banana'), findsOneWidget);
      expect(find.text('manzana'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  test('Month deck rejects stale order, duplicate names and grading', () async {
    final data = await loadMonths();
    expect(data, hasLength(12));
    expect(data.first['bn'], 'জানুয়ারি');
    expect(data.last['es'], 'diciembre');
    final source = await rootBundle.loadString(
      'content/v3_pilot/month_sequence_review_candidates.json',
    );
    Map<String, dynamic> original() =>
        jsonDecode(source) as Map<String, dynamic>;
    final outOfOrder = original();
    outOfOrder['records'][2]['ordinal'] = 4;
    final duplicate = original();
    duplicate['records'][4]['lexemes']['es'] = 'enero';
    final graded = original();
    graded['gradedCapabilities'] = ['image'];
    for (final invalid in [
      outOfOrder,
      duplicate,
      graded,
      {...original(), 'pictureOnlyGrading': true},
    ]) {
      expect(() => parseMonths(invalid), throwsA(isA<DataViolation>()));
    }
  });
  testWidgets(
    'Months wrap from December to January with optional listening and verbatim self-check',
    (t) async {
      final courses = (await t.runAsync(() => loadSamples()))!;
      final voice = FakeVoice();
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: pupilexLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('bn'),
          home: MonthStudy(
            direction: courses.first,
            speech: CourseSpeech(voice),
          ),
        ),
      );
      for (
        var i = 0;
        i < 50 && find.byType(TextField).evaluate().isEmpty;
        i++
      ) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 80));
      }
      await t.pumpAndSettle();
      expect(find.text('December'), findsOneWidget);
      expect(find.text('জানুয়ারি'), findsNothing);
      Future<void> tap(String key) async {
        final target = find.byKey(ValueKey(key));
        await t.scrollUntilVisible(
          target,
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap('month-listen');
      expect(
        voice.calls,
        containsAllInOrder(['locale:bn-BD', 'say:জানুয়ারি:false']),
      );
      await t.enterText(find.byType(TextField), 'my guess');
      await tap('month-reveal');
      expect(find.text('জানুয়ারি'), findsOneWidget);
      expect(find.text('my guess'), findsOneWidget);
      await tap('month-next');
      expect(find.text('January'), findsOneWidget);
      expect(find.text('my guess'), findsNothing);
      expect(find.text('ফেব্রুয়ারি'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
