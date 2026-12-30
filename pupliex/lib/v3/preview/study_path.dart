import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/audio.dart';
import '../../core/models.dart';
import '../../core/progress_store.dart';
import '../../core/repository.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../theme/px_text.dart';
import '../../theme/tokens.dart';
import '../transition/generated_word_images.dart';
import '../transition/reviewed_bindings.dart';
import 'picture_study.dart';

/// Topic boundaries and the source order are stable even when art changes.
typedef StudySet = ({Topic topic, int start, List<Word> words});

List<StudySet> dictionarySets(Repository repo) => [
  for (final topic in repo.topics)
    for (var i = 0; i < topic.words.length; i += 10)
      (
        topic: topic,
        start: i,
        words: topic.words.skip(i).take(10).toList(growable: false),
      ),
];

class StudyPathButton extends StatefulWidget {
  const StudyPathButton({super.key});
  @override
  State<StudyPathButton> createState() => _StudyPathButtonState();
}

class _StudyPathButtonState extends State<StudyPathButton> {
  bool opening = false;

  Future<void> open(GeneratedWordImages images, {bool resume = false}) async {
    if (opening) return;
    setState(() => opening = true);
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => StudyPath(images: images, resumeOnOpen: resume),
        ),
      );
    } finally {
      // Reading bookmarks are separate from scored progress. Refresh this
      // Home shortcut after the learner returns from the library.
      if (mounted) setState(() => opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = context.watch<GeneratedWordImages?>();
    if (images?.glossary == null ||
        context.watch<Reviewed2DTransition?>() != null) {
      return const SizedBox.shrink();
    }
    final progress = context.watch<ProgressStore>();
    final mode = StudyDirection.values
        .where((candidate) => candidate.name == progress.readingDirection)
        .firstOrNull;
    final mark = mode == null ? null : progress.readingPosition(mode.name);
    final canResume =
        mark != null && context.read<Repository>().word(mark) != null;
    final l = AppLocalizations.of(context);
    final b = Theme.of(context).brightness;
    final count = NumberFormat.decimalPattern(l.localeName)
        .format(images!.count);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: PxTokens.surface(b),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: PxTokens.outline(b)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('study-library'),
              onTap: opening ? null : () => unawaited(open(images)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 21,
                      backgroundColor: Color(0xffffedc3),
                      child: Icon(
                        Icons.auto_stories_rounded,
                        color: Color(0xff985300),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.fullDictionary,
                            style: PxText.titleM.copyWith(
                              fontSize: 16,
                              color: PxTokens.ink(b),
                            ),
                          ),
                          Text(
                            l.format8(count),
                            style: PxText.label.copyWith(
                              color: PxTokens.secondary(b),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: PxTokens.accent(b),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (canResume && mode != null) ...[
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              key: const ValueKey('home:reading-resume'),
              onPressed: opening
                  ? null
                  : () => unawaited(open(images, resume: true)),
              icon: const Icon(Icons.bookmark_rounded),
              label: Text('${l.studyResume} · ${mode.title(l)}'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Reading practice only. Each direction remembers a single word ID. The
/// direction and reading position are independent of interface language.
class StudyPath extends StatefulWidget {
  const StudyPath({super.key, required this.images, this.resumeOnOpen = false});
  final GeneratedWordImages images;
  final bool resumeOnOpen;
  @override
  State<StudyPath> createState() => _StudyPathState();
}

class _StudyPathState extends State<StudyPath> {
  late final repo = context.read<Repository>();
  late final store = context.read<ProgressStore>();
  late final sets = dictionarySets(repo);
  final filter = TextEditingController();
  late StudyDirection direction = StudyDirection.values.firstWhere(
    (mode) => mode.name == (widget.resumeOnOpen ? store.readingDirection : store.studyCourse),
    orElse: () => StudyDirection.englishBengali,
  );
  String query = '';
  bool savedOnly = false;
  bool opening = false;

  @override
  void initState() {
    super.initState();
    if (widget.resumeOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
        final bookmark = store.readingPosition(direction.name);
        if (bookmark == null) return;
        final marked = sets.indexWhere(
          (deck) => deck.words.any((word) => word.id == bookmark),
        );
        if (marked >= 0) unawaited(open(sets, marked, from: bookmark));
      });
    }
  }

  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  Future<void> remember(StudyDirection mode, String? id) async {
    final ok = await store.bookmarkReading(mode.name, id);
    if (!mounted) return;
    setState(() {});
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).studyBookmarkError),
        ),
      );
    }
  }

  Future<void> open(List<StudySet> sequence, int index, {String? from}) async {
    if (opening) return;
    opening = true;
    final mode = direction;
    final l = AppLocalizations.of(context);
    final voice = context.read<Speaker>();
    final full = identical(sequence, sets);
    FocusScope.of(context).unfocus();
    try {
      for (var i = index; i < sequence.length && mounted; i++) {
        final deck = sequence[i];
        final first = i == index && from != null
            ? deck.words.indexWhere((w) => w.id == from)
            : 0;
        final words = deck.words.sublist(first < 0 ? 0 : first);
        final nextId = i + 1 < sequence.length
            ? sequence[i + 1].words.first.id
            : null;
        if (full) unawaited(remember(mode, words.first.id));
        final another = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => PictureStudy(
              words: words,
              images: widget.images,
              voice: voice,
              heading: '${deck.topic.title} · ${mode.title(l)}',
              fixedDirection: mode,
              hasNextSet: nextId != null,
              returnToSets: true,
              onPosition: full
                  ? (word) => unawaited(remember(mode, word?.id ?? nextId))
                  : null,
            ),
          ),
        );
        if (another != true) break;
      }
    } finally {
      opening = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressStore>();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final glossary = widget.images.glossary!;
    final bookmark = progress.readingPosition(direction.name);
    final marked = bookmark == null
        ? -1
        : sets.indexWhere((d) => d.words.any((w) => w.id == bookmark));
    final saved = progress.starredWords(repo);
    final q = normalizedText(query);
    final match = q.isEmpty
        ? null
        : glossary.search(repo.allWords, q).map((w) => w.id).toSet();
    final filtered = savedOnly || match != null;
    final items = filtered
        ? sets
              .map((s) {
                final showAll =
                    match == null || normalizedText(s.topic.title).contains(q);
                return (
                  topic: s.topic,
                  start: s.start,
                  words: s.words
                      .where(
                        (w) =>
                            (!savedOnly || progress.isStarred(w.id)) &&
                            (showAll || match.contains(w.id)),
                      )
                      .toList(),
                );
              })
              .where((s) => s.words.isNotEmpty)
              .toList()
        : sets;
    final total = items.fold<int>(0, (sum, d) => sum + d.words.length);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.studyPath, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              itemCount: items.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l.previewLanguageNote,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l.studyChooseDirection,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final mode in StudyDirection.values)
                            ChoiceChip(
                              key: ValueKey('path:${mode.name}'),
                              selected: direction == mode,
                              label: Text(mode.title(l)),
                              onSelected: (_) =>
                                  setState(() => direction = mode),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (!filtered && marked >= 0) ...[
                        FilledButton.icon(
                          key: const ValueKey('study-resume'),
                          onPressed: () => open(sets, marked, from: bookmark),
                          icon: const Icon(Icons.bookmark_rounded),
                          label: Text(
                            '${l.studyResume} · ${sets[marked].topic.title}',
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: filter,
                        key: const ValueKey('study-filter'),
                        onChanged: (value) => setState(() => query = value),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l.studyFilter,
                          hintMaxLines: 2,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  tooltip: MaterialLocalizations.of(context)
                                      .clearButtonTooltip,
                                  onPressed: () => setState(() {
                                    filter.clear();
                                    query = '';
                                  }),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        children: [
                          Text(
                            l.format8(total.toString()),
                            style: theme.textTheme.titleMedium,
                          ),
                          FilterChip(
                            key: const ValueKey('study-saved-only'),
                            avatar: const Icon(Icons.star_rounded, size: 18),
                            label: Text(l.format16(saved.length.toString())),
                            selected: savedOnly,
                            onSelected: (v) => setState(() => savedOnly = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l.studyEmpty,
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  );
                }
                final item = items[i - 1];
                final isCurrent = !filtered && marked == i - 1;
                String sample(Word w) => direction.source == 'bn'
                    ? glossary.meaning(w.id)!.bn
                    : w.display;
                final examples = item.words.take(3).map(sample).join(' · ');
                final span = filtered
                    ? l.format8(item.words.length.toString())
                    : '${item.start + 1}–${item.start + item.words.length}';
                return Card(
                  color: isCurrent
                      ? c.secondaryContainer
                      : c.surfaceContainerLow,
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    key: ValueKey('study-deck:${item.words.first.id}'),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 14,
                    ),
                    leading: isCurrent
                        ? Icon(Icons.bookmark, color: c.onSecondaryContainer)
                        : null,
                    title: Text(
                      '${item.topic.title} · $span',
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      examples,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.play_arrow_rounded),
                    onTap: () => open(items, i - 1),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
