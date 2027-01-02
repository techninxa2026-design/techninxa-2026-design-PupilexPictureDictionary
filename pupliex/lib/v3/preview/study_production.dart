import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_locale.dart';
import '../multilingual/language_rules.dart';
import '../transition/generated_word_images.dart';
import 'picture_study.dart';
import 'private_glossary.dart';

const _directions = [
  StudyDirection.englishBengali,
  StudyDirection.bengaliEnglish,
  StudyDirection.englishSpanish,
];

typedef StudyProductionPrompt = ({
  Word word,
  String source,
  String target,
  List<String> tiles,
});

/// Draft meanings support a self-check only. No answer or result enters a
/// graded course, XP, mastery, or SRS. Unresolved glossary rows stay in reading.
abstract final class StudyProductionCatalog {
  /// Group exceptionally long phrases without splitting a grapheme or
  /// dropping a space. Short terms retain one grapheme per tile.
  static List<String> tileGroups(List<String> graphemes) {
    if (graphemes.length <= 40) return graphemes;
    final width = (graphemes.length / 40).ceil();
    return List.unmodifiable([
      for (var i = 0; i < graphemes.length; i += width)
        graphemes.sublist(i, min(i + width, graphemes.length)).join(),
    ]);
  }

  static List<StudyProductionPrompt> build(
    Iterable<Word> pool,
    PrivateGlossary glossary,
    StudyDirection direction, {
    required bool tiles,
  }) {
    if (!_directions.contains(direction)) {
      throw ArgumentError('Production requires a language pair');
    }
    final found = <String>{};
    final prompts = <StudyProductionPrompt>[];
    String term(Word word, DraftMeaning meaning, String language) =>
        switch (language) {
          'bn' => meaning.bn,
          'es' => meaning.es,
          _ => word.text,
        };
    for (final word in pool) {
      if (!found.add(word.id)) continue;
      final meaning = glossary.meaning(word.id);
      if (meaning == null) continue;
      final source = term(word, meaning, direction.source).trim();
      final targetTiles = graphemeTiles(
        term(word, meaning, direction.target!).trim(),
      );
      if (source.isEmpty || targetTiles.isEmpty) {
        continue;
      }
      prompts.add((
        word: word,
        source: source,
        target: targetTiles.join(),
        tiles: tiles ? tileGroups(targetTiles) : targetTiles,
      ));
    }
    return List.unmodifiable(prompts);
  }

  static List<StudyProductionPrompt> round(
    List<StudyProductionPrompt> eligible,
    Random random, {
    int limit = 8,
  }) {
    final shuffled = eligible.toList()..shuffle(random);
    return List.unmodifiable(shuffled.take(limit));
  }
}

class StudyProduction extends StatefulWidget {
  const StudyProduction({
    super.key,
    required this.images,
    required this.pool,
    required this.tiles,
    this.initialDirection,
    this.onPracticed,
    this.fallback = false,
  });

  final GeneratedWordImages images;
  final List<Word> pool;
  final bool tiles;
  final String? initialDirection;
  final void Function(StudyDirection, String)? onPracticed;
  final bool fallback;

  @override
  State<StudyProduction> createState() => _StudyProductionState();
}

class _StudyProductionState extends State<StudyProduction> {
  final random = Random();
  final input = TextEditingController();
  late StudyDirection direction = _directions.firstWhere(
    (mode) => mode.name == widget.initialDirection,
    orElse: () => StudyDirection.englishBengali,
  );
  List<StudyProductionPrompt> prompts = [];
  List<int> tileOrder = [];
  final selected = <int>[];
  int index = 0;
  bool revealed = false, hint = false;
  StudyProductionPrompt? get prompt =>
      index < prompts.length ? prompts[index] : null;
  String get attempt =>
      widget.tiles ? selected.map((i) => prompt!.tiles[i]).join() : input.text;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _resetPrompt() {
    input.clear();
    selected.clear();
    hint = false;
    revealed = false;
    final length = prompt?.tiles.length ?? 0;
    tileOrder = List.generate(length, (i) => i)..shuffle(random);
    // Avoid giving away the sequence when a different ordering is possible.
    if (length > 1 &&
        tileOrder.map((i) => prompt!.tiles[i]).join() == prompt!.target) {
      final other = tileOrder.indexWhere(
        (i) => prompt!.tiles[i] != prompt!.tiles[tileOrder.first],
      );
      if (other > 0) {
        final first = tileOrder.first;
        tileOrder[0] = tileOrder[other];
        tileOrder[other] = first;
      }
    }
  }

  void _newRound() {
    prompts = StudyProductionCatalog.round(
      StudyProductionCatalog.build(
        widget.pool,
        widget.images.glossary!,
        direction,
        tiles: widget.tiles,
      ),
      random,
      limit: widget.fallback ? 10 : 8,
    );
    index = 0;
    _resetPrompt();
  }

  void _reveal() {
    if (revealed || prompt == null || !input.value.composing.isCollapsed) {
      return;
    }
    FocusScope.of(context).unfocus();
    if (attempt.trim().isNotEmpty) {
      widget.onPracticed?.call(direction, prompt!.word.id);
    }
    setState(() => revealed = true);
  }

  void _advance() {
    FocusScope.of(context).unfocus();
    setState(() {
      index++;
      _resetPrompt();
    });
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = prompt;
    return Scaffold(
      appBar: AppBar(title: Text(widget.tiles ? l.ui183 : l.ui184)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              key: ValueKey('production-scroll:${direction.name}:$index'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.fallback)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        l.textStudyFallbackNote,
                        key: const ValueKey('study-fallback-note'),
                      ),
                    ),
                  Text(l.previewLanguageNote, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 12),
                  Text(
                    l.studyChooseDirection,
                    style: theme.textTheme.titleMedium,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final mode in _directions)
                        ChoiceChip(
                          key: ValueKey('production-direction:${mode.name}'),
                          selected: direction == mode,
                          label: Text(mode.title(l)),
                          onSelected: (_) {
                            if (mode == direction) return;
                            FocusScope.of(context).unfocus();
                            setState(() {
                              direction = mode;
                              _newRound();
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (prompts.isEmpty)
                    Text(l.ui126, textAlign: TextAlign.center)
                  else if (p == null) ...[
                    Text(
                      l.practiceComplete,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    FilledButton(
                      onPressed: () => setState(_newRound),
                      child: Text(l.studyRestart),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l.studyFinish),
                    ),
                  ] else ...[
                    Text(l.guidedPosition(index + 1, prompts.length)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (index + (revealed ? 1 : 0)) / prompts.length,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.tiles ? l.ui283 : l.guidedProduction,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      uiLanguageName(direction.source),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      p.source,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox.square(
                        dimension: 104,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: GeneratedWordImage(
                              catalog: widget.images,
                              word: p.word,
                              cacheWidth: 320,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      uiLanguageName(direction.target!),
                      textAlign: TextAlign.center,
                    ),
                    if (!revealed) ...[
                      if (widget.tiles) ...[
                        Semantics(
                          liveRegion: true,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            constraints: const BoxConstraints(minHeight: 52),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: theme.colorScheme.outline,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              attempt.isEmpty ? l.studyYourAnswer : attempt,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final i in tileOrder)
                              OutlinedButton(
                                key: ValueKey('production-tile:$i'),
                                onPressed: selected.contains(i)
                                    ? null
                                    : () => setState(() => selected.add(i)),
                                child: Text(
                                  p.tiles[i].trim().isEmpty
                                      ? l.productionSpace
                                      : p.tiles[i].replaceAll(' ', '␣'),
                                ),
                              ),
                          ],
                        ),
                        Wrap(
                          alignment: WrapAlignment.center,
                          children: [
                            TextButton.icon(
                              key: const ValueKey('production-undo'),
                              onPressed: selected.isEmpty
                                  ? null
                                  : () => setState(selected.removeLast),
                              icon: const Icon(Icons.undo),
                              label: Text(l.productionUndo),
                            ),
                            TextButton(
                              key: const ValueKey('production-clear'),
                              onPressed: selected.isEmpty
                                  ? null
                                  : () => setState(selected.clear),
                              child: Text(l.ui65),
                            ),
                          ],
                        ),
                      ] else
                        TextField(
                          key: const ValueKey('production-input'),
                          controller: input,
                          hintLocales: [Locale(direction.target!)],
                          autocorrect: false,
                          enableSuggestions: false,
                          textCapitalization: TextCapitalization.none,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _reveal(),
                          maxLines: null,
                          decoration: InputDecoration(
                            labelText: l.studyYourAnswer,
                            hintText: uiLanguageName(direction.target!),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      TextButton(
                        key: const ValueKey('production-hint'),
                        onPressed: hint
                            ? null
                            : () => setState(() => hint = true),
                        child: Text(l.productionHint),
                      ),
                      if (hint)
                        Text(
                          p.tiles.first.replaceAll(' ', '␣'),
                          key: const ValueKey('production-hint-text'),
                          textAlign: TextAlign.center,
                        ),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: input,
                        builder: (_, value, _) => FilledButton(
                          key: const ValueKey('production-reveal'),
                          onPressed: value.composing.isCollapsed
                              ? _reveal
                              : null,
                          child: Text(l.productionCompare),
                        ),
                      ),
                      TextButton(onPressed: _advance, child: Text(l.ui67)),
                    ] else ...[
                      Card(
                        key: const ValueKey('production-comparison'),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              if (attempt.trim().isNotEmpty) ...[
                                Text(l.studyYourAnswer),
                                Text(attempt, textAlign: TextAlign.center),
                                const Divider(),
                              ],
                              Text(l.practiceCompare),
                              Text(
                                p.target,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      FilledButton(
                        key: const ValueKey('production-next'),
                        onPressed: _advance,
                        child: Text(l.ui117),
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
