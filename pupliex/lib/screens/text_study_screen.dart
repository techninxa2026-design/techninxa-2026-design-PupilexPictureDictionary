import 'package:material_ui/material_ui.dart';

import '../core/models.dart';
import '../l10n/generated/app_localizations.dart';

/// A missing cue must never create a graded question. This text-only
/// spelling/re-reading route intentionally has no access to ProgressStore.
class TextStudyScreen extends StatefulWidget {
  const TextStudyScreen({super.key, required this.words});
  final List<Word> words;
  @override
  State<TextStudyScreen> createState() => _TextStudyScreenState();
}

class _TextStudyScreenState extends State<TextStudyScreen> {
  final input = TextEditingController();
  int index = 0;
  bool hidden = false, revealed = false;

  void _advance({bool restart = false}) {
    FocusScope.of(context).unfocus();
    setState(() {
      index = restart ? 0 : index + 1;
      hidden = false;
      revealed = false;
      input.clear();
    });
  }

  void _reveal() {
    if (!input.value.composing.isCollapsed) return;
    FocusScope.of(context).unfocus();
    setState(() => revealed = true);
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), theme = Theme.of(context);
    final word = index < widget.words.length ? widget.words[index] : null;
    return Scaffold(
      appBar: AppBar(title: Text(l.textStudyTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              key: ValueKey('text-study-scroll:$index'),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.textStudyFallbackNote,
                    key: const ValueKey('text-study-fallback'),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  if (word == null) ...[
                    Text(
                      l.practiceComplete,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    FilledButton(
                      onPressed: () => _advance(restart: true),
                      child: Text(l.studyRestart),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l.studyFinish),
                    ),
                  ] else ...[
                    Text(l.guidedPosition(index + 1, widget.words.length)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: index / widget.words.length),
                    const SizedBox(height: 16),
                    Text(l.textStudyPrompt, textAlign: TextAlign.center),
                    if (!hidden || revealed)
                      Card(
                        key: const ValueKey('text-study-reference'),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            word.display,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                      ),
                    if (!hidden)
                      FilledButton(
                        key: const ValueKey('text-study-hide'),
                        onPressed: () => setState(() => hidden = true),
                        child: Text(l.textStudyHide),
                      )
                    else if (!revealed) ...[
                      TextField(
                        key: const ValueKey('text-study-input'),
                        controller: input,
                        hintLocales: const [Locale('en')],
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _reveal(),
                        decoration: InputDecoration(
                          labelText: l.studyTryAnswer,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: input,
                        builder: (_, value, _) => FilledButton(
                          key: const ValueKey('text-study-reveal'),
                          onPressed: value.composing.isCollapsed
                              ? _reveal
                              : null,
                          child: Text(l.productionCompare),
                        ),
                      ),
                    ] else if (input.text.trim().isNotEmpty) ...[
                      Text(l.studyYourAnswer, textAlign: TextAlign.center),
                      Text(
                        input.text,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton.tonal(
                      key: const ValueKey('text-study-next'),
                      onPressed: () => _advance(),
                      child: Text(l.ui117),
                    ),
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
