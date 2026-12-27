import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../transition/generated_word_images.dart';
import 'translation_panel.dart';

/// An in-memory study list. Draft pictures and translations never determine
/// correctness, create progress records or unlock course activities.
class PictureStudy extends StatefulWidget {
  const PictureStudy({
    super.key,
    required this.words,
    required this.images,
    required this.heading,
    required this.voice,
  });

  final List<Word> words;
  final GeneratedWordImages images;
  final String heading;
  final Speaker voice;

  @override
  State<PictureStudy> createState() => _PictureStudyState();
}

class _PictureStudyState extends State<PictureStudy> {
  late final deck = widget.words.toList();
  int position = 0;
  bool revealed = false;

  void advance({bool repeat = false, bool restart = false}) {
    unawaited(widget.voice.stop());
    setState(() {
      revealed = false;
      if (restart) {
        deck.removeRange(widget.words.length, deck.length);
        position = 0;
      } else {
        if (repeat && position < widget.words.length) deck.add(deck[position]);
        position++;
      }
    });
  }

  @override
  void dispose() {
    unawaited(widget.voice.stop());
    super.dispose();
  }

  Future<void> speak(Word word, bool slow) async {
    final here = position;
    await widget.voice.say(word.speech, slow: slow);
    if (!mounted || here != position || widget.voice.available) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).voiceUnavailable)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final word = position < deck.length ? deck[position] : null;
    final review = position >= widget.words.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.pictureStudy,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              // Start each new picture at the top, including on short screens.
              key: ValueKey('study-scroll:$position'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.heading, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: word == null ? 1 : position / deck.length,
                    minHeight: 7,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 16),
                  if (word == null) ...[
                    Icon(
                      Icons.collections_bookmark_outlined,
                      size: 72,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        l.studyComplete,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(l.previewLanguageNote, textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      key: const ValueKey('study-close'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: Text(l.studyReturn),
                    ),
                    TextButton.icon(
                      key: const ValueKey('study-again'),
                      onPressed: () => advance(restart: true),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l.studyRestart),
                    ),
                  ] else ...[
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        l.studyPosition(position + 1, deck.length),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox.square(
                        dimension: (MediaQuery.sizeOf(context).height * .32)
                            .clamp(135.0, 300.0)
                            .toDouble(),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: colors.outlineVariant),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: GeneratedWordImage(
                              key: ValueKey('study-picture:$position'),
                              catalog: widget.images,
                              word: word,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (revealed)
                      Semantics(
                        liveRegion: true,
                        header: true,
                        child: Text(
                          word.display,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall,
                        ),
                      )
                    else
                      Text(
                        l.studyPrompt,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      children: [
                        TextButton.icon(
                          key: const ValueKey('study-listen'),
                          onPressed: () => speak(word, false),
                          label: Text(l.listen),
                          icon: const Icon(Icons.volume_up_outlined),
                        ),
                        TextButton.icon(
                          onPressed: () => speak(word, true),
                          label: Text(l.slow),
                          icon: const Icon(Icons.slow_motion_video_outlined),
                        ),
                      ],
                    ),
                    if (!revealed) ...[
                      FilledButton.icon(
                        key: const ValueKey('study-reveal'),
                        onPressed: () => setState(() => revealed = true),
                        label: Text(l.showAnswer),
                        icon: const Icon(Icons.visibility_outlined),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.previewLanguageNote,
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      TranslationPanel(
                        wordId: word.id,
                        glossary: widget.images.glossary!,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const ValueKey('study-next'),
                        onPressed: () => advance(),
                        icon: Icon(
                          position + 1 == deck.length
                              ? Icons.done_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                        label: Text(
                          position + 1 == deck.length
                              ? l.studyFinish
                              : l.studyNext,
                        ),
                      ),
                      if (!review)
                        OutlinedButton.icon(
                          key: const ValueKey('study-repeat'),
                          onPressed: () => advance(repeat: true),
                          label: Text(l.studyRepeat),
                          icon: const Icon(Icons.replay_rounded),
                        ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
