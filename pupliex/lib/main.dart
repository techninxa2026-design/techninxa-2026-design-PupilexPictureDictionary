import 'v3/transition/generated_word_images.dart';
import 'l10n/ui_text.dart';
import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show kDebugMode, LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;

import 'v3/preview/edition.dart';
import 'v3/preview/study_file.dart';
import 'v3/preview/study_start.dart';

import 'v3/pilot/pilot_preview.dart';
import 'v3/preview/sample_lessons.dart';
import 'v3/preview/private_glossary.dart';
import 'l10n/generated/app_localizations.dart';
import 'l10n/ui_locale.dart';

import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';

import 'core/repository.dart';
import 'v3/data/foundation.dart';
import 'v3/multilingual/course_screen.dart';
import 'v3/transition/reviewed_bindings.dart';
import 'v3/transition/reviewed_startup.dart';
import 'theme/app_theme.dart';
import 'theme/tokens.dart';
import 'core/progress_store.dart';
import 'core/audio.dart';
import 'screens/app_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/topic_screen.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Noto Color Emoji'],
      await rootBundle.loadString('assets/ui_emoji/OFL-NotoEmoji.txt'),
    );
  });
  const courseOnly = bool.fromEnvironment('PUPILEX_COURSE_ONLY');
  const courseKeyId = String.fromEnvironment('PUPILEX_COURSE_KEY_ID');
  const courseKey = String.fromEnvironment('PUPILEX_COURSE_PUBLIC_KEY');
  Future<bool> startCourseOnly() async {
    try {
      // Never permit an untrusted course-only launch as a way around validation.
      reviewedBuildTrust(courseKeyId, courseKey);
      final progress = await ProgressStore.load();
      final speaker = Speaker(progress);
      final locale = await UiLocaleController.load().catchError((_) => 'en');
      runApp(CourseOnlyRoot(progress: progress, speaker: speaker, initialUiLocale: locale));
      unawaited(speaker.init());
      return true;
    } catch (_) {
      return false;
    }
  }
  if (courseOnly || const String.fromEnvironment('PUPILEX_BUNDLED_COURSE_INDEX_SHA256').isNotEmpty) {
    if (await startCourseOnly()) return;
    final locale = await UiLocaleController.load().catchError((_) => 'en');
    runApp(ResourceSetup(initialLocale: locale));
    return;
  }
  try {
    // Only unconfigured debug builds may open unsigned development content.
    // Configured builds always follow their existing trust and setup paths.
    if (kDebugMode &&
        !bundledStudy &&
        courseKey.isEmpty &&
        courseKeyId.isEmpty &&
        !const bool.fromEnvironment('PUPILEX_REQUIRE_REVIEWED_2D') &&
        const String.fromEnvironment('PUPILEX_CONTENT_KEY_ID').isEmpty &&
        const String.fromEnvironment('PUPILEX_CONTENT_PUBLIC_KEY').isEmpty) {
      final assets = await AssetManifest.loadFromAssetBundle(rootBundle);
      if (const bool.fromEnvironment('PUPILEX_DEVICE_TEST') ||
          !assets.listAssets().contains('assets/data/pupilex.json')) {
        await _launchDevelopment();
        return;
      }
    }
    // Independent local reads can run together; keep resource validation before mounting.
    final (repo, progress) = await (
      Repository.load(),
      ProgressStore.load(),
    ).wait;
    const require2D = bool.fromEnvironment('PUPILEX_REQUIRE_REVIEWED_2D');
    const keyId = String.fromEnvironment('PUPILEX_CONTENT_KEY_ID');
    const publicKey = String.fromEnvironment('PUPILEX_CONTENT_PUBLIC_KEY');
    final useReviewed2D = require2D || keyId.isNotEmpty || publicKey.isNotEmpty;
    Reviewed2DTransition? reviewed;
    if (useReviewed2D) {
      final support = await getApplicationSupportDirectory();
      reviewed = await loadReviewed2D(
        repository: repo,
        directory: Directory(
          '${support.path}${Platform.pathSeparator}reviewed_2d',
        ),
        trustedKeys: reviewedBuildTrust(keyId, publicKey),
        appVersion: const String.fromEnvironment(
          'PUPILEX_APP_VERSION', defaultValue: '0.1.0',
        ),
      );
    }
    final speaker = Speaker(progress);
    final approvals = reviewed == null
        ? await PictureApprovals.load(repo)
        : const PictureApprovals.empty();
    runApp(
      Pupilex(
        repo: repo,
        progress: progress,
        speaker: speaker,
        approvals: approvals,
        reviewed2D: reviewed,
        generatedImages: await GeneratedWordImages.load(repo),
        initialUiLocale: await UiLocaleController.load(),
      ),
    );
    // The audio adapter serializes initialization and playback. Do not block
    // the first frame on a slow or missing platform voice.
    unawaited(speaker.init());
  } catch (_) {
    // A missing legacy resource must not prevent authorized independent
    // signed course installation. No legacy picture or lesson is inferred.
    if (courseKeyId.isNotEmpty && courseKey.isNotEmpty && await startCourseOnly()) return;
    final locale = await UiLocaleController.load().catchError((_) => 'en');
    runApp(ResourceSetup(initialLocale: locale));
  }
}

Future<void> _launchDevelopment() async {
  Future<Directory> directory() async {
    final support = await getApplicationSupportDirectory();
    return Directory('${support.path}/study-data');
  }

  Future<void> launch(StudyContent data) async {
    final progress = await ProgressStore.load();
    final speaker = Speaker(progress);
    final locale = await UiLocaleController.load().catchError((_) => 'en');
    runApp(Pupilex(
      repo: data.repo,
      progress: progress,
      speaker: speaker,
      generatedImages: data.images,
      initialUiLocale: locale,
    ));
    unawaited(speaker.init());
  }

  final locale = await UiLocaleController.load().catchError((_) => 'en');
  var invalid = false;
  try {
    final existing = await StudyStore(await directory()).installed(
      onReading: () => runApp(StudyLoading(language: locale)),
    );
    if (existing != null) {
      await launch(existing);
      return;
    }
  } catch (_) {
    invalid = true;
  }
  runApp(StudyStart(
    language: locale,
    open: launch,
    directory: directory,
    invalidInstallation: invalid,
  ));
}

/// Signed courses are usable without a legacy vocabulary file. The regular
/// dictionary path remains unchanged when its authorized resources exist.
class CourseOnlyRoot extends StatefulWidget {
  final ProgressStore progress;
  final Speaker speaker;
  final String initialUiLocale;
  const CourseOnlyRoot({
    super.key, required this.progress, required this.speaker,
    this.initialUiLocale = 'en',
  });
  @override
  State<CourseOnlyRoot> createState() => _CourseOnlyRootState();
}

class _CourseOnlyRootState extends State<CourseOnlyRoot> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(widget.progress.flush());
      unawaited(widget.speaker.stop());
    }
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(widget.speaker.stop());
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<UiLocaleController>(create: (_) => UiLocaleController(widget.initialUiLocale)),
      Provider<V3Foundation>(create: (_) => V3Foundation(),
        dispose: (_, foundation) => unawaited(foundation.close())),
      ChangeNotifierProvider<ProgressStore>.value(value: widget.progress),
      Provider<Speaker>.value(value: widget.speaker),
    ],
    child: Selector<ProgressStore, ThemeMode>(
      selector: (_, p) => p.themeMode,
      builder: (context, theme, _) => MaterialApp(
        title: 'Pupilex – Picture Dictionary',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: pupilexLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: context.watch<UiLocaleController>().locale,
        theme: pupilexTheme(Brightness.light),
        darkTheme: pupilexTheme(Brightness.dark),
        themeMode: theme,
        home: const LanguageCoursesScreen(),
      ),
    ),
  );
}

class ResourceSetup extends StatelessWidget {
  final String initialLocale;
  const ResourceSetup({super.key, this.initialLocale = 'en'});
  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return _app(initialLocale);
    return ChangeNotifierProvider(
      create: (_) => UiLocaleController(initialLocale),
      child: Consumer<UiLocaleController>(
        builder: (context, locale, _) => _app(locale.locale.languageCode),
      ),
    );
  }

  Widget _app(String language) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Pupilex',
    locale: Locale(language),
    localizationsDelegates: pupilexLocalizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: pupilexTheme(Brightness.light),
    darkTheme: pupilexTheme(Brightness.dark),
    home: Builder(builder: (context) => Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.folder_open_rounded,
                  size: 64,
                  color: PxTokens.indigo,
                ),
                const SizedBox(height: 16),
                UiText(
                  'Set up your picture dictionary',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (kDebugMode && const String.fromEnvironment('PUPILEX_BUNDLED_COURSE_INDEX_SHA256').isEmpty) ...[
                  const SizedBox(height: 20),
                  const SampleLessonsButton(),
                  const SizedBox(height: 8),
                  Builder(
                    builder: (context) => OutlinedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const PilotPreviewScreen(),
                        ),
                      ),
                      child: const UiText('Review local 2D pilot'),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const UiText(
                  'The authorized local vocabulary dataset or required reviewed image pack could not be loaded. Verify the installed content and restart.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    )),
  );
}

class Pupilex extends StatefulWidget {
  final Repository repo;
  final ProgressStore progress;
  final Speaker speaker;
  final PictureApprovals approvals;
  final Reviewed2DTransition? reviewed2D;
  final GeneratedWordImages? generatedImages;
  final String initialUiLocale;
  const Pupilex({
    super.key,
    required this.repo,
    required this.progress,
    required this.speaker,
    this.approvals = const PictureApprovals.empty(),
    this.reviewed2D,
    this.generatedImages,
    this.initialUiLocale='en',
  });
  @override
  State<Pupilex> createState() => _PupilexState();
}

class _PupilexState extends State<Pupilex> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    final reviewed = widget.reviewed2D;
    if (reviewed != null && reviewed.sourceIdentity != corpusIdentity(widget.repo)) {
      throw StateError('Reviewed 2D content does not match the current vocabulary revision');
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(widget.progress.flush());
      unawaited(widget.speaker.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(widget.speaker.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider<UiLocaleController>(create: (_)=>UiLocaleController(widget.initialUiLocale)),
      Provider<V3Foundation>(
        create: (_) => V3Foundation(),
        dispose: (_, foundation) => unawaited(foundation.close()),
      ),
      Provider<Repository>.value(value: widget.repo),
      Provider<Reviewed2DTransition?>.value(value: widget.reviewed2D),
      Provider<GeneratedWordImages?>.value(value:widget.generatedImages),
      Provider<PrivateGlossary?>.value(
        value: widget.reviewed2D == null ? widget.generatedImages?.glossary : null,
      ),
      ChangeNotifierProvider<ProgressStore>.value(value: widget.progress),
      Provider<Speaker>.value(value: widget.speaker),
      Provider<PictureApprovals>.value(value: widget.approvals),
    ],
    child: Selector<ProgressStore, ({ThemeMode theme, bool onboarded})>(
      selector: (_, p) => (theme: p.themeMode, onboarded: p.onboarded),
      builder: (context, p, _) => MaterialApp(
        title: 'Pupilex – Picture Dictionary',
        localizationsDelegates: pupilexLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: context.watch<UiLocaleController>().locale,
        debugShowCheckedModeBanner: false,
        theme: pupilexTheme(Brightness.light),
        darkTheme: pupilexTheme(Brightness.dark),
        themeMode: p.theme,
        home: SplashGate(
          child: p.onboarded ? const AppShell() : const OnboardingScreen(),
        ),
      ),
    ),
  );
}


