import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import '../../l10n/ui_text.dart';
import '../../widgets/interface_language_picker.dart';
import '../multilingual/course_speech.dart';
import '../multilingual/tts_locale_voice.dart';
import '../pilot/pilot_catalog.dart';
import 'sample_data.dart';

class SampleLessonsButton extends StatelessWidget {
  const SampleLessonsButton({super.key});
  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    return FilledButton.icon(
      key: const ValueKey('explore-sample-lessons'),
      icon: const Icon(Icons.auto_stories_outlined),
      label: const UiText('Explore sample lessons'),
      onPressed: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const SampleLibrary())),
    );
  }
}

class SampleLibrary extends StatefulWidget {
  const SampleLibrary({super.key});
  @override
  State<SampleLibrary> createState() => _SampleLibraryState();
}

class _SampleLibraryState extends State<SampleLibrary> {
  late Future<List<SampleDirection>> samples = loadSamples();
  int direction = 0;
  String query = '';
  final search = TextEditingController();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const UiText('Lessons'),
      actions: const [InterfaceLanguagePicker()],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: FutureBuilder<List<SampleDirection>>(
            future: samples,
            builder: (context, result) {
              if (result.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final directions = result.data;
              final l = AppLocalizations.of(context);
              if (directions == null) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const UiText('This preview could not be loaded.'),
                    TextButton(
                      onPressed: () => setState(() => samples = loadSamples()),
                      child: Text(l.retry),
                    ),
                  ],
                );
              }
              final current = directions[direction];
              final searching = query.trim().isNotEmpty;
              final items = [
                for (final lesson in current.lessons)
                  if (!searching)
                    (lesson: lesson, index: 0)
                  else
                    for (var i = 0; i < lesson.cards.length; i++)
                      if (lesson.cards[i].matches(query, current))
                        (lesson: lesson, index: i),
              ];
              return ListView.builder(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                itemCount: items.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l.previewLanguageNote,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<int>(
                          key: const ValueKey('sample-direction'),
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l.courseDirection,
                          ),
                          initialValue: direction,
                          items: [
                            for (final (i, pair) in directions.indexed)
                              DropdownMenuItem(
                                value: i,
                                child: Text(
                                  '${uiLanguageName(pair.from)} → ${uiLanguageName(pair.to)}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) {
                            if (v != null) {
                              search.clear();
                              setState(() {
                                direction = v;
                                query = '';
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: search,
                          autocorrect: false,
                          onChanged: (text) => setState(() => query = text),
                          decoration: InputDecoration(
                            labelText: l.searchWords,
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: MaterialLocalizations.of(context)
                                        .deleteButtonTooltip,
                                    onPressed: () {
                                      search.clear();
                                      setState(() => query = '');
                                    },
                                    icon: const Icon(Icons.clear),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (items.isEmpty) Text(l.courseNoMatches),
                      ],
                    );
                  }
                  final item = items[index - 1];
                  final card = item.lesson.cards[item.index];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey(
                        'sample:${current.from}-${current.to}:${card.id}',
                      ),
                      onTap: () {
                        FocusScope.of(context).unfocus();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SampleStudy(
                              direction: current,
                              lesson: item.lesson,
                              start: item.index,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            _Picture(card, key: ObjectKey(card), small: true),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    searching
                                        ? card.text[current.from]!.word
                                        : uiText(context, item.lesson.title),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  Text(
                                    searching
                                        ? card.text[current.to]!.word
                                        : uiArgs(context, '{a} words', [
                                            item.lesson.cards.length,
                                          ]),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _Picture extends StatefulWidget {
  final SampleCard card;
  final bool small;
  const _Picture(this.card, {super.key, this.small = false});
  @override
  State<_Picture> createState() => _PictureState();
}

class _PictureState extends State<_Picture> {
  late final bytes = widget.card.image(
    widget.small ? ImageRole.thumb : ImageRole.low,
  );
  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.small ? 60 : null,
    height: widget.small ? 60 : 184,
    child: FutureBuilder<Uint8List>(
      future: bytes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        final data = snapshot.data;
        Widget error() => Icon(
          Icons.broken_image_outlined,
          semanticLabel: uiText(context, 'Picture unavailable'),
        );
        if (data == null) return error();
        return Image.memory(
          data,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (_, e, stack) => error(),
        );
      },
    ),
  );
}

/// Read-only self-study. It holds no course engine or progress writer.
class SampleStudy extends StatefulWidget {
  final SampleDirection direction;
  final SampleLesson lesson;
  final int start;
  final CourseSpeech? speech;
  const SampleStudy({
    super.key,
    required this.direction,
    required this.lesson,
    this.start = 0,
    this.speech,
  });
  @override
  State<SampleStudy> createState() => _SampleStudyState();
}

class _SampleStudyState extends State<SampleStudy> with WidgetsBindingObserver {
  late int index = widget.start;
  bool revealed = false;
  int generation = 0;
  CourseSpeech? speech;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void silence() {
    generation++;
    unawaited(speech?.stop());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) silence();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    silence();
    super.dispose();
  }

  Future<void> speak(String text, String locale, {bool slow = false}) async {
    final ticket = ++generation;
    final player = speech ??=
        widget.speech ??
        CourseSpeech(TtsLocaleVoice(context.read<ProgressStore?>()));
    final ok = await player.say(text, locale, slow: slow);
    if (!mounted || ticket != generation || ok) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).voiceUnavailable)),
      );
  }

  void move(int next) {
    silence();
    setState(() {
      index = next;
      revealed = false;
    });
  }

  Widget phrase(SampleCard card, String locale) {
    final l = AppLocalizations.of(context), text = card.text[locale]!;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              uiLanguageName(locale),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(text.word, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(text.example, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 6),
            Wrap(
              children: [
                IconButton(
                  key: ValueKey('sample-listen:$locale'),
                  tooltip: l.listen,
                  icon: const Icon(Icons.volume_up_rounded),
                  onPressed: () => speak(text.word, locale),
                ),
                IconButton(
                  tooltip: l.slow,
                  icon: const Icon(Icons.slow_motion_video_rounded),
                  onPressed: () => speak(text.word, locale, slow: true),
                ),
                TextButton.icon(
                  label: const UiText('Listen to example'),
                  icon: const Icon(Icons.record_voice_over_outlined),
                  onPressed: () => speak(text.example, locale),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.lesson.cards, card = cards[index];
    final last = index + 1 == cards.length;
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: UiText(widget.lesson.title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              key: ValueKey(index),
              padding: const EdgeInsets.all(16),
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    uiArgs(context, 'Word {a} of {b}', [
                      index + 1,
                      cards.length,
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: (index + 1) / cards.length),
                const SizedBox(height: 8),
                _Picture(card, key: ObjectKey(card)),
                phrase(card, widget.direction.from),
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const ValueKey('sample-reveal'),
                  onPressed: () {
                    silence();
                    setState(() => revealed = !revealed);
                  },
                  child: Text(revealed ? l.previewHide : l.previewReveal),
                ),
                if (revealed)
                  Semantics(
                    liveRegion: true,
                    child: phrase(card, widget.direction.to),
                  ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    IconButton(
                      tooltip: uiText(context, 'Previous word'),
                      onPressed: index == 0 ? null : () => move(index - 1),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    FilledButton.icon(
                      key: const ValueKey('sample-next'),
                      onPressed: () =>
                          last ? Navigator.pop(context) : move(index + 1),
                      label: UiText(last ? 'Done' : 'Next word'),
                      icon: Icon(
                        last ? Icons.done : Icons.arrow_forward_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(l.previewLanguageNote),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
