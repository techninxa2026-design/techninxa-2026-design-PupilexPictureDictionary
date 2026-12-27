import '../l10n/generated/app_localizations.dart';
import '../v3/preview/private_glossary.dart';
import '../l10n/ui_text.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/pip_mascot.dart';
import '../widgets/picture_crop.dart';
import '../widgets/px_sheet.dart';
import '../widgets/px_button.dart';
import 'topic_screen.dart';
import 'word_card.dart';

class SearchScreen extends StatefulWidget {
  final bool initialSaved, initialWeak, fromLibrary;
  final String initialQuery;
  const SearchScreen({
    super.key,
    this.initialSaved = false,
    this.initialWeak = false,
    this.fromLibrary = false,
    this.initialQuery = '',
  });
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final field = TextEditingController(text: widget.initialQuery);
  late String query = widget.initialQuery;
  late bool saved = widget.initialSaved;
  late bool weak = widget.initialWeak;
  bool detailOpen = false;
  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  Future<void> _details(Word w) async {
    if (detailOpen) return;
    detailOpen = true;
    try {
      FocusManager.instance.primaryFocus?.unfocus();
      final repo = context.read<Repository>(),
          p = context.read<ProgressStore>(),
          speaker = context.read<Speaker>();
      p.markSeen(w);
      final open = await PxSheet.show<bool>(
        context,
        initialSize: .9,
        builder: (sheet, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(
            PxTokens.s20,
            PxTokens.s8,
            PxTokens.s20,
            PxTokens.s24,
          ),
          children: [
            Center(
              child: WordThumb(topic: repo.topicOfWord(w), word: w, size: 110),
            ),
            Text(
              repo.topicOfWord(w).title,
              style: PxText.label,
              textAlign: TextAlign.center,
            ),
            WordCard(
              word: w,
              onSpeak: () => unawaited(speaker.say(w.speech)),
              onSlow: () => unawaited(speaker.say(w.speech, slow: true)),
            ),
            const SizedBox(height: PxTokens.s12),
            PxButton(
              label: uiText(context, 'Explore in topic'),
              variant: PxButtonVariant.tonal,
              onTap: () => Navigator.pop(sheet, true),
            ),
          ],
        ),
      );
      if (mounted && open == true) {
        openTopic(context, repo.topicOfWord(w), word: w);
      }
    } finally {
      detailOpen = false;
    }
  }

  Widget _searchHero(Widget field) => widget.fromLibrary
      ? Hero(
          tag: 'library-search-pill',
          child: Material(type: MaterialType.transparency, child: field),
        )
      : field;
  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repository>(),
        p = context.watch<ProgressStore>(),
        b = Theme.of(context).brightness;
    final large = MediaQuery.textScalerOf(context).scale(16) > 24;
    final availableHeight =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).vertical -
        MediaQuery.viewPaddingOf(context).vertical;
    // Keep the field visible when a keyboard or rotation shortens the page.
    final compact = availableHeight < (large ? 560 : 360);
    final q = normalizedText(query),
        surface = PxTokens.surface(b),
        ink = PxTokens.ink(b);
    final glossary = context.read<PrivateGlossary?>();
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final candidates = saved
        ? p.starredWords(repo)
        : weak
        ? p.weakWords(repo, limit: repo.wordCount)
        : repo.allWords;
    final results = q.isEmpty && !saved && !weak
        ? <Word>[]
        : glossary?.search(candidates, query) ??
              candidates
                  .where((w) => normalizedText(w.text).contains(q))
                  .toList();
    return Scaffold(
      backgroundColor: surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: PxTokens.column),
            child: Column(
              children: [
                ColoredBox(
                  color: PxTokens.indigo,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!compact)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            PxTokens.s8,
                            PxTokens.s8,
                            PxTokens.s20,
                            PxTokens.s12,
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: uiText(context, 'Back'),
                                onPressed: () => Navigator.maybePop(context),
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  uiText(
                                    context,
                                    saved
                                        ? 'Saved vocabulary'
                                        : weak
                                        ? 'Weak vocabulary'
                                        : 'Search dictionary',
                                  ),
                                  style: (large ? PxText.titleM : PxText.titleL)
                                      .copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      Padding(
                        key: const ValueKey('search-field-container'),
                        padding: EdgeInsets.fromLTRB(
                          PxTokens.s20,
                          compact ? PxTokens.s8 : 0,
                          PxTokens.s20,
                          PxTokens.s12,
                        ),
                        child: _searchHero(
                          TextField(
                            controller: field,
                            onChanged: (v) => setState(() => query = v),
                            textInputAction: TextInputAction.search,
                            style: PxText.bodyM.copyWith(
                              color: PxTokens.inkLight,
                            ),
                            decoration: InputDecoration(
                              hintText: glossary == null
                                  ? uiText(context, 'Search vocabulary')
                                  : l?.glossarySearch ??
                                        'English, বাংলা, Español',
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              hintStyle: PxText.bodyM.copyWith(
                                color: PxTokens.secondaryLight,
                              ),
                              fillColor: Colors.white,
                              filled: true,
                              prefixIcon: compact
                                  ? IconButton(
                                      tooltip: uiText(context, 'Back'),
                                      onPressed: () =>
                                          Navigator.maybePop(context),
                                      icon: const Icon(
                                        Icons.arrow_back_rounded,
                                        color: PxTokens.indigo,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.search_rounded,
                                      color: PxTokens.indigo,
                                    ),
                              suffixIcon: query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: uiText(context, 'Clear search'),
                                      onPressed: () {
                                        field.clear();
                                        setState(() => query = '');
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        color: PxTokens.inkLight,
                                      ),
                                    ),
                              border: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.circular(
                                  PxTokens.lg,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.circular(
                                  PxTokens.lg,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: const BorderSide(
                                  color: PxTokens.mint,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(
                                  PxTokens.lg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        height: large ? 8 : 24,
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(32),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: PxTokens.s20,
                              ),
                              child: Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: PxTokens.s8,
                                children: [
                                  Text(
                                    q.isEmpty && !saved && !weak
                                        ? uiText(context, 'Find a word')
                                        : l?.glossaryResults(results.length) ??
                                              '${results.length} matches',
                                    style: PxText.titleM.copyWith(color: ink),
                                  ),
                                  FilterChip(
                                    label: const UiText('Saved'),
                                    selected: saved,
                                    onSelected: (v) => setState(() {
                                      saved = v;
                                      if (v) weak = false;
                                    }),
                                    avatar: const Icon(
                                      Icons.star_border_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.initialWeak || weak)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: PxTokens.s20,
                                  ),
                                  child: FilterChip(
                                    label: const UiText('Weak words'),
                                    selected: weak,
                                    onSelected: (v) => setState(() {
                                      weak = v;
                                      if (v) saved = false;
                                    }),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (results.isEmpty)
                        SliverPadding(
                          padding: const EdgeInsets.all(PxTokens.s24),
                          sliver: SliverList.list(
                            children: [
                              const Center(
                                child: PipMascot(
                                  size: 100,
                                  mood: PipMood.think,
                                  animate: false,
                                ),
                              ),
                              Text(
                                q.isEmpty && !saved && !weak
                                    ? uiText(
                                        context,
                                        'What would you like to learn?',
                                      )
                                    : uiText(context, 'No matching words'),
                                style: PxText.titleL.copyWith(color: ink),
                                textAlign: TextAlign.center,
                              ),
                              Text(
                                q.isEmpty && !saved && !weak
                                    ? (glossary != null && l != null
                                          ? l.glossaryTip
                                          : uiText(
                                              context,
                                              'Type a word to search the dictionary.',
                                            ))
                                    : uiText(
                                        context,
                                        'Try another spelling or search term.',
                                      ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            PxTokens.s20,
                            PxTokens.s8,
                            PxTokens.s20,
                            PxTokens.s24,
                          ),
                          sliver: SliverList.separated(
                            key: const ValueKey('search-results'),
                            itemCount: results.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, i) {
                              final w = results[i],
                                  t = repo.topicOfWord(w),
                                  title = w.display;
                              final meaning = glossary?.meaning(w.id);
                              final start = q.isEmpty
                                  ? -1
                                  : title.toLowerCase().indexOf(q);
                              final end = start < 0
                                  ? 0
                                  : (start + q.length)
                                        .clamp(0, title.length)
                                        .toInt();
                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                leading: WordThumb(topic: t, word: w, size: 56),
                                title: start < 0
                                    ? Text(title, style: PxText.titleM)
                                    : Text.rich(
                                        TextSpan(
                                          style: PxText.titleM.copyWith(
                                            color: ink,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: title.substring(0, start),
                                            ),
                                            TextSpan(
                                              text: title.substring(start, end),
                                              style: const TextStyle(
                                                backgroundColor: PxTokens.sun,
                                                color: PxTokens.inkLight,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            TextSpan(
                                              text: title.substring(end),
                                            ),
                                          ],
                                        ),
                                      ),
                                subtitle: Text(
                                  meaning == null
                                      ? t.title
                                      : '${t.title}\n${meaning.bn} · ${meaning.es}',
                                  maxLines: large ? null : 4,
                                  overflow: large
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                                  style: PxText.label.copyWith(
                                    color: PxTokens.secondary(b),
                                  ),
                                ),
                                onTap: () => unawaited(_details(w)),
                                trailing: IconButton(
                                  tooltip: p.isStarred(w.id)
                                      ? l?.glossaryUnsave(title) ??
                                            'Remove saved word: $title'
                                      : l?.glossarySaved(title) ??
                                            'Save word: $title',
                                  icon: Icon(
                                    p.isStarred(w.id)
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                  ),
                                  onPressed: () => p.toggleStar(w),
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
