import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/l10n/generated/app_localizations.dart';
import 'package:pupliex/theme/app_theme.dart';
import 'package:pupliex/v3/multilingual/course_engine.dart';
import 'package:pupliex/v3/multilingual/course_scene.dart';
import 'package:pupliex/v3/multilingual/reviewed_course_home.dart';
import 'package:pupliex/v3/pilot/pilot_catalog.dart';

import 'v3_course_visual_question_test.dart' show visualFixture;

void main() {
  MultilingualEngine engine() {
    final catalog = visualFixture();
    final reference = PilotScene.fromJson({
      'sceneId': 'test-gallery',
      'assetId': 'test-media',
      'imageRevision': 1,
      'pageIndex': 0,
      'referenceOnly': true,
      'hotspots': <dynamic>[],
    });
    return MultilingualEngine.fromCatalog(
      catalog,
      verifiedActivePacks: {'fixture-pack@1.0.0'},
      verifiedStudyScenes: {
        'en-bn': [
          CourseSceneAsset(reference, 'test-only.webp', 'test', 1, 12, 8),
        ],
      },
    );
  }

  String name(String t) => switch (t) {
    'en' => 'English',
    'bn' => 'বাংলা',
    'es' => 'Español',
    _ => t,
  };
  testWidgets(
    'Reviewed home restores preferred course and offers real approved page route only',
    (t) async {
      SharedPreferences.setMockInitialValues({
        'pupilex-reviewed-direction': 'en-es',
      });
      String? opened,
          browsed,
          practiced,
          settings,
          daily,
          dailyRound,
          lessons,
          review,
          resume;
      await t.pumpWidget(
        MaterialApp(
          theme: pupilexTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                ReviewedCourseHome(
                  engine: engine(),
                  languageName: name,
                  onWords: (c) async {
                    opened = c.id;
                  },
                  onBrowse: (c) async {
                    browsed = c.id;
                  },
                  onGuided: (c) async {
                    practiced = c.id;
                  },
                  onProgress: (_) async {},
                  onLoadReview: (_) async => (
                    dueSkills: 3,
                    dueWords: 2,
                    blockedDue: 1,
                    resumable: true,
                  ),
                  onReview: (c) async {
                    review = c.id;
                  },
                  onResume: (c) async {
                    resume = c.id;
                  },
                  onLessons: (c) async {
                    lessons = c.id;
                  },
                  onSettings: (c) async {
                    settings = c.id;
                  },
                  onDailyWord: (c, w) async {
                    daily = c.id;
                  },
                  onDailyChallenge: (c, date) async {
                    dailyRound = c.id;
                  },
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('reviewed-home-selected:en-es')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('reviewed-home-browse')), findsNothing);
      await t.tap(find.byKey(const ValueKey('reviewed-home-words')));
      await t.pumpAndSettle();
      expect(opened, 'en-es');
      final practice = find.byKey(const ValueKey('reviewed-home-practice'));
      await t.ensureVisible(practice);
      await t.pumpAndSettle();
      expect(practice.hitTestable(), findsOneWidget);
      await t.tap(practice);
      await t.pumpAndSettle();
      expect(practiced, 'en-es');
      final lessonButton = find.byKey(const ValueKey('reviewed-home-lessons'));
      await t.ensureVisible(lessonButton);
      await t.pumpAndSettle();
      await t.tap(lessonButton);
      await t.pumpAndSettle();
      expect(lessons, 'en-es');
      final reviewButton = find.byKey(const ValueKey('reviewed-home-review'));
      await t.scrollUntilVisible(
        reviewButton,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(reviewButton);
      await t.pumpAndSettle();
      await t.tap(reviewButton);
      await t.pumpAndSettle();
      expect(review, 'en-es');
      final resumeButton = find.byKey(const ValueKey('reviewed-home-resume'));
      await t.ensureVisible(resumeButton);
      await t.pumpAndSettle();
      await t.tap(resumeButton);
      await t.pumpAndSettle();
      expect(resume, 'en-es');

      final gear = find.byKey(const ValueKey('reviewed-home-settings'));
      await t.ensureVisible(gear);
      await t.pumpAndSettle();
      expect(gear.hitTestable(), findsOneWidget);
      await t.tap(gear);
      await t.pumpAndSettle();
      expect(settings, 'en-es');
      final dailyWord = find.byKey(const ValueKey('reviewed-daily-word-open'));
      await t.scrollUntilVisible(
        dailyWord,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(dailyWord);
      await t.pumpAndSettle();
      await t.tap(dailyWord);
      await t.pumpAndSettle();
      expect(daily, 'en-es');
      final challenge = find.byKey(
        const ValueKey('reviewed-home-daily-challenge'),
      );
      await t.scrollUntilVisible(
        challenge,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await t.ensureVisible(challenge);
      await t.pumpAndSettle();
      await t.tap(challenge);
      await t.pumpAndSettle();
      expect(dailyRound, 'en-es');
      final bn = find.byKey(const ValueKey('reviewed-home-course:en-bn'));
      await t.ensureVisible(bn);
      await t.pumpAndSettle();
      expect(bn.hitTestable(), findsOneWidget);
      await t.tap(bn);
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('reviewed-home-selected:en-bn')),
        findsOneWidget,
      );
      final browse = find.byKey(const ValueKey('reviewed-home-browse'));
      await t.ensureVisible(browse);
      await t.pumpAndSettle();
      expect(browse.hitTestable(), findsOneWidget);
      await t.tap(browse);
      await t.pumpAndSettle();
      expect(browsed, 'en-bn');
      expect(
        (await SharedPreferences.getInstance()).getString(
          'pupilex-reviewed-direction',
        ),
        'en-bn',
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets(
    'Reviewed home scrolls without overflow at 360px dark 200% text',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = const Size(360, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          theme: pupilexTheme(Brightness.dark),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: ListView(
              children: [
                ReviewedCourseHome(
                  engine: engine(),
                  languageName: name,
                  onWords: (_) async {},
                  onBrowse: (_) async {},
                  onGuided: (_) async {},
                  onProgress: (_) async {},
                ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final last = find.byKey(const ValueKey('reviewed-home-course:bn-en'));
      await t.scrollUntilVisible(
        last,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(last, findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
