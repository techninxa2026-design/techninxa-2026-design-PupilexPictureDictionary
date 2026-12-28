import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import '../../theme/app_theme.dart';
import '../../widgets/interface_language_picker.dart';
import '../pilot/pilot_catalog.dart';
import '../pilot/pilot_preview.dart';
import 'sample_data.dart';
import 'sample_lessons.dart';
import 'study_file.dart';

class StudyLoading extends StatelessWidget {
  const StudyLoading({super.key, required this.language});
  final String language;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: pupilexLocalizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: Locale(language),
    theme: pupilexTheme(Brightness.light),
    darkTheme: pupilexTheme(Brightness.dark),
    home: Builder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_stories_rounded,
                    size: 62,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pupilex',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 18),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context).studyLoading,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// First launch of an unconfigured developer checkout only.
class StudyStart extends StatefulWidget {
  const StudyStart({
    super.key,
    required this.language,
    required this.open,
    required this.directory,
    this.invalidInstallation = false,
    this.pick,
  });
  final String language;
  final bool invalidInstallation;
  final Future<void> Function(StudyContent) open;
  final Future<Directory> Function() directory;
  final Future<PlatformFile?> Function()? pick;
  @override
  State<StudyStart> createState() => _StudyStartState();
}

class _StudyStartState extends State<StudyStart> {
  late bool failed = widget.invalidInstallation;
  bool busy = false, cancelling = false;
  double? ratio;
  late final pictures = _pictures();
  Future<List<Uint8List>> _pictures() async {
    final lessons = (await loadSamples()).first.lessons;
    return Future.wait([
      for (final i in [0, 3, 4]) lessons[i].cards.first.image(ImageRole.thumb),
    ]);
  }

  Future<PlatformFile?> _pick() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      withData: false,
      withReadStream: true,
      type: FileType.any,
    );
    return result?.files.single;
  }

  Future<void> install() async {
    if (!kDebugMode || busy) return;
    setState(() {
      busy = true;
      failed = false;
      ratio = null;
      cancelling = false;
    });
    try {
      final file = await (widget.pick ?? _pick)();
      if (file == null || !mounted || cancelling) return;
      final stream =
          file.readStream ??
          (file.path == null ? null : File(file.path!).openRead());
      if (stream == null) throw const FormatException('No stream');
      final store = StudyStore(await widget.directory());
      final result = await store.install(
        stream,
        size: file.size,
        cancelled: () => !mounted || cancelling,
        onBytes: (bytes) {
          final next = bytes / file.size;
          if (mounted &&
              (ratio == null || next >= 1 || next - ratio! >= .015)) {
            setState(() => ratio = next);
          }
        },
      );
      if (mounted) await widget.open(result);
    } on StudyCancelled {
      // The previous dictionary is untouched.
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (_) => UiLocaleController(widget.language),
    child: Consumer<UiLocaleController>(
      builder: (context, locale, _) => MaterialApp(
        title: 'Pupilex',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: pupilexLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale.locale,
        theme: pupilexTheme(Brightness.light),
        darkTheme: pupilexTheme(Brightness.dark),
        home: Builder(
          builder: (context) {
            final l = AppLocalizations.of(context);
            final t = Theme.of(context);
            final c = t.colorScheme;
            return Scaffold(
              appBar: AppBar(
                title: const Text('Pupilex'),
                actions: const [InterfaceLanguagePicker()],
              ),
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.primaryContainer,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                FutureBuilder<List<Uint8List>>(
                                  future: pictures,
                                  builder: (_, snap) {
                                    if (!snap.hasData) {
                                      return const SizedBox(
                                        height: 72,
                                        child: Icon(
                                          Icons.collections_bookmark_outlined,
                                          size: 44,
                                        ),
                                      );
                                    }
                                    return ExcludeSemantics(
                                      child: Wrap(
                                        spacing: 10,
                                        runSpacing: 6,
                                        children: [
                                          for (final image in snap.data!)
                                            Container(
                                              width: 66,
                                              height: 66,
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Image.memory(image),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 18),
                                Text(
                                  l.starterTitle,
                                  style: t.textTheme.headlineMedium?.copyWith(
                                    color: c.onPrimaryContainer,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l.starterCaption,
                                  style: t.textTheme.bodyLarge?.copyWith(
                                    color: c.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const SampleLessonsButton(),
                                const SizedBox(height: 6),
                                TextButton.icon(
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          const PilotPreviewScreen(),
                                    ),
                                  ),
                                  icon: const Icon(Icons.landscape_outlined),
                                  label: Text(l.starterScenes),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(l.fullDictionary, style: t.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(l.studyFileHint, style: t.textTheme.bodyMedium),
                        const SizedBox(height: 16),
                        if (busy) ...[
                          LinearProgressIndicator(
                            value: ratio == 1 ? null : ratio,
                          ),
                          const SizedBox(height: 10),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              ratio == 1 ? l.studyVerifying : l.studyLoading,
                            ),
                          ),
                          TextButton(
                            onPressed: cancelling
                                ? null
                                : () => setState(() => cancelling = true),
                            child: Text(
                              MaterialLocalizations.of(context)
                                  .cancelButtonLabel,
                            ),
                          ),
                        ] else
                          OutlinedButton.icon(
                            key: const ValueKey('import-study'),
                            onPressed: install,
                            icon: const Icon(Icons.file_open_outlined),
                            label: Text(l.importStudy),
                          ),
                        if (failed)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                l.studyInvalid,
                                style: TextStyle(color: c.error),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          l.previewLanguageNote,
                          style: t.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
