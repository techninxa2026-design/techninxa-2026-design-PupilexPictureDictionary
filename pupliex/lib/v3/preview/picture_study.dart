import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import '../transition/generated_word_images.dart';
import 'private_glossary.dart';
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
    this.fixedDirection,
    this.onPosition,
    this.hasNextSet = false,
    this.returnToSets = false,
  });

  final List<Word> words;
  final GeneratedWordImages images;
  final String heading;
  final Speaker voice;
  final StudyDirection? fixedDirection;
  // Only the next vocabulary ID is eligible for a reading bookmark.
  final ValueChanged<Word?>? onPosition;
  final bool hasNextSet;
  final bool returnToSets;

  @override
  State<PictureStudy> createState() => _PictureStudyState();
}

enum StudyDirection {
  picture('en', null),
  englishBengali('en', 'bn'),
  bengaliEnglish('bn', 'en'),
  englishSpanish('en', 'es');

  const StudyDirection(this.source, this.target);
  final String source;
  final String? target;

  String title(AppLocalizations l) => target == null
      ? l.studyPicturesFirst
      : l.studyLanguagePair(uiLanguageName(source), uiLanguageName(target!));
}

class _PictureStudyState extends State<PictureStudy> {
  late final deck = widget.words.toList();
  int position = 0;
  bool revealed = false;
  final attempt = TextEditingController();
  late StudyDirection direction = canTranslate
      ? widget.fixedDirection ?? StudyDirection.picture
      : StudyDirection.picture;
  int audioRequest = 0;
  late final canTranslate = widget.words.every(
    (word) => widget.images.glossary?.meaning(word.id) != null,
  );

  void clearPrompt() {
    audioRequest++;
    unawaited(widget.voice.stop());
    FocusScope.of(context).unfocus();
    attempt.clear();
    revealed = false;
  }

  void choose(StudyDirection next) {
    if (direction == next) return;
    setState(() {
      clearPrompt();
      direction = next;
    });
  }

  void reveal() {
    audioRequest++;
    unawaited(widget.voice.stop());
    FocusScope.of(context).unfocus();
    setState(() => revealed = true);
  }

  String term(Word word, DraftMeaning? meanings, String language) =>
      switch (language) {
        'bn' => meanings!.bn,
        'es' => meanings!.es,
        _ => word.display,
      };

  void advance({bool repeat = false, bool restart = false}) {
    clearPrompt();
    setState(() {
      if (restart) {
        deck.removeRange(widget.words.length, deck.length);
        position = 0;
      } else {
        if (repeat && position < widget.words.length) deck.add(deck[position]);
        position++;
      }
    });
    if (position < widget.words.length) {
      widget.onPosition?.call(deck[position]);
    } else if (position == deck.length) {
      widget.onPosition?.call(null);
    }
  }

  @override
  void dispose() {
    unawaited(widget.voice.stop());
    attempt.dispose();
    super.dispose();
  }

  Future<void> speak(Word word, bool slow) async {
    final ticket = ++audioRequest;
    final language = revealed ? direction.target ?? 'en' : direction.source;
    final bool played;
    if (language == 'en') {
      await widget.voice.say(word.speech, slow: slow);
      played = widget.voice.available;
    } else {
      played = await widget.voice.sayTranslation(
        term(word, widget.images.glossary!.meaning(word.id), language),
        language,
        slow: slow,
      );
    }
    if (!mounted || ticket != audioRequest || played) return;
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
    final pair = word == null ? null : widget.images.glossary!.meaning(word.id);
    final target = direction.target;
    final voiceLanguage = uiLanguageName(
      revealed ? target ?? 'en' : direction.source,
    );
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
                  if (word != null &&
                      canTranslate &&
                      widget.fixedDirection == null) ...[
                    const SizedBox(height: 8),
                    PopupMenuButton<StudyDirection>(
                      key: const ValueKey('study-direction'),
                      tooltip: l.studyChooseDirection,
                      initialValue: direction,
                      onSelected: choose,
                      itemBuilder: (_) => [
                        for (final option in StudyDirection.values)
                          PopupMenuItem(
                            key: ValueKey('study-mode:${option.name}'),
                            value: option,
                            child: Text(option.title(l)),
                          ),
                      ],
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 14,
                        ),
                        decoration: BoxDecoration(
                          color: colors.secondaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.translate_rounded,
                              color: colors.onSecondaryContainer,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                direction.title(l),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: colors.onSecondaryContainer,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.expand_more_rounded,
                              color: colors.onSecondaryContainer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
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
                    if (widget.hasNextSet) ...[
                      FilledButton.icon(
                        key: const ValueKey('study-next-set'),
                        onPressed: () => Navigator.of(context).pop(true),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(l.studyNextSet),
                      ),
                      const SizedBox(height: 8),
                    ],
                    FilledButton.tonalIcon(
                      key: const ValueKey('study-close'),
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: Text(
                        widget.returnToSets ? l.studyBack : l.studyReturn,
                      ),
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
                    if (target != null) ...[
                      Text(
                        term(word, pair, direction.source),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      if (!revealed)
                        TextField(
                          key: const ValueKey('study-attempt'),
                          controller: attempt,
                          autocorrect: false,
                          enableSuggestions: false,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => reveal(),
                          decoration: InputDecoration(
                            labelText: l.studyTryAnswer,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            hintText: uiLanguageName(target),
                            border: const OutlineInputBorder(),
                          ),
                        )
                      else ...[
                        if (attempt.text.trim().isNotEmpty) ...[
                          Text(
                            l.studyYourAnswer,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelMedium,
                          ),
                          Text(
                            attempt.text.trim(),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                        ],
                        Semantics(
                          liveRegion: true,
                          header: true,
                          child: Text(
                            term(word, pair, target),
                            key: const ValueKey('study-target'),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ] else if (revealed)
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
                          label: Text(
                            target == null
                                ? l.listen
                                : '${l.listen} · $voiceLanguage',
                          ),
                          icon: const Icon(Icons.volume_up_outlined),
                        ),
                        TextButton.icon(
                          key: const ValueKey('study-slow'),
                          onPressed: () => speak(word, true),
                          label: Text(l.slow),
                          icon: const Icon(Icons.slow_motion_video_outlined),
                        ),
                      ],
                    ),
                    if (!revealed) ...[
                      FilledButton.icon(
                        key: const ValueKey('study-reveal'),
                        onPressed: reveal,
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
                      if (target == null)
                        TranslationPanel(
                          wordId: word.id,
                          glossary: widget.images.glossary!,
                        )
                      else
                        Text(
                          l.previewLanguageNote,
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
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
