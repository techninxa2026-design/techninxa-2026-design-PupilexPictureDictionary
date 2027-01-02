import '../v3/preview/study_coverage.dart';
import '../l10n/ui_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../theme/tokens.dart';
import '../widgets/motion.dart';
import '../widgets/cover_art.dart';
import '../theme/px_text.dart';
import '../widgets/px_progress.dart';
import '../widgets/px_tile.dart';
import 'topic_screen.dart';
import 'unit_screen.dart';
import 'settings_screen.dart';
import 'search_screen.dart';
export 'unit_screen.dart' show UnitScreen, TopicTile;

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final search = TextEditingController();
  String query = '';
  bool savedOnly = false;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repository>(),
        p = context.watch<ProgressStore>(),
        q = normalizedText(query);
    final b = Theme.of(context).brightness,
        ink = PxTokens.ink(b),
        surface = PxTokens.surface(b);
    final matchingUnits = q.isEmpty
        ? repo.units
        : repo.units.where((u) => normalizedText(u.title).contains(q)).toList();
    final matchingTopics = q.isEmpty
        ? <Topic>[]
        : repo.topics
              .where((t) => normalizedText(t.title).contains(q))
              .toList();
    final matchingWords = savedOnly
        ? p
              .starredWords(repo)
              .where((w) => q.isEmpty || normalizedText(w.text).contains(q))
              .toList()
        : q.isEmpty
        ? <Word>[]
        : repo.search(q, limit: repo.wordCount);
    final empty =
        (savedOnly && matchingWords.isEmpty) ||
        (!savedOnly &&
            matchingUnits.isEmpty &&
            matchingTopics.isEmpty &&
            matchingWords.isEmpty);
    final large = MediaQuery.textScalerOf(context).scale(15) > 23;
    return ColoredBox(
      color: surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PxTokens.column),
          child: CustomScrollView(
            key: const PageStorageKey('library'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: PxTokens.indigoGradient,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          PxTokens.s20,
                          PxTokens.s16,
                          PxTokens.s20,
                          18,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: UiText(
                                    'Picture library',
                                    style: PxText.display.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Settings',
                                  icon: const Icon(
                                    Icons.settings_outlined,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => const SettingsScreen(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: PxTokens.s4),
                            Text(
                              uiArgs(context,'{a} worlds · {b} words',[repo.units.length,repo.allWords.length]),
                              style: PxText.bodyM.copyWith(color: Colors.white),
                            ),
                            const SizedBox(height: PxTokens.s16),
                            const SizedBox(height: PxTokens.s8),
                            Hero(
                              tag: 'library-search-pill',
                              child: Material(
                                color: Colors.white.withValues(alpha: .14),
                                borderRadius: BorderRadius.circular(
                                  PxTokens.pill,
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                    PxTokens.pill,
                                  ),
                                  onTap: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => SearchScreen(
                                          initialQuery: query,
                                          initialSaved: savedOnly,
                                          fromLibrary: true,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: PxTokens.s16,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.manage_search_rounded,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: PxTokens.s8),
                                        Expanded(
                                          child: UiText(
                                            'Advanced search',
                                            style: PxText.bodyM.copyWith(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 26,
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
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _PinnedSearch(
                  height: large ? 84 : 68,
                  child: TextField(
                              controller: search,
                              onChanged: (v) => setState(() => query = v),
                              style: PxText.bodyM.copyWith(
                                color: PxTokens.inkLight,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                hintText: 'Search words, topics or units',
                                hintStyle: PxText.bodyM.copyWith(
                                  color: PxTokens.secondaryLight,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: PxTokens.indigo,
                                ),
                                suffixIcon: query.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear search',
                                        onPressed: () {
                                          search.clear();
                                          setState(() => query = '');
                                        },
                                        icon: const Icon(
                                          Icons.close,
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
              if (q.isEmpty && !savedOnly && repo.topicOrNull(p.lastTopicId) != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: Material(
                      borderRadius: BorderRadius.circular(PxTokens.md),
                      color: PxTokens.surface(Theme.of(context).brightness),
                      child: ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PxTokens.md)),
                      leading: const Icon(Icons.history),
                      title: const UiText('Continue exploring'),
                      subtitle: Text(repo.topicOrNull(p.lastTopicId)!.title),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(context, MaterialPageRoute<void>(
                        builder: (_) => TopicScreen(topic: repo.topicOrNull(p.lastTopicId)!))),
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    PxTokens.s20,
                    0,
                    PxTokens.s20,
                    PxTokens.s16,
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      PxChip(
                        label: 'All vocabulary',
                        selected: !savedOnly,
                        onSelected: (_) => setState(() => savedOnly = false),
                      ),
                      PxChip(
                        label: 'Saved words',
                        icon: Icons.star_border_rounded,
                        selected: savedOnly,
                        onSelected: (_) => setState(() => savedOnly = true),
                      ),
                    ],
                  ),
                ),
              ),
              if (!savedOnly && matchingUnits.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s20,
                      0,
                      PxTokens.s20,
                      PxTokens.s12,
                    ),
                    child: Text(
                      q.isEmpty ? 'Explore by topic' : 'Units',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    PxTokens.s20,
                    0,
                    PxTokens.s20,
                    PxTokens.s16,
                  ),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _LibraryEntrance(
                        index: i,
                        child: UnitTile(unit: matchingUnits[i]),
                      ),
                      childCount: matchingUnits.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: large ? 1 : (MediaQuery.sizeOf(context).width >= 900 ? 3 : 2),
                      mainAxisExtent: large ? 320 : 240,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                  ),
                ),
              ],
              if (!savedOnly && matchingTopics.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s20,
                      PxTokens.s12,
                      PxTokens.s20,
                      PxTokens.s8,
                    ),
                    child: UiText(
                      'Topics',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: PxTokens.s20),
                  sliver: SliverList.separated(
                    itemBuilder: (context, i) =>
                        TopicTile(topic: matchingTopics[i]),
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemCount: matchingTopics.length,
                  ),
                ),
              ],
              if (matchingWords.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s20,
                      PxTokens.s12,
                      PxTokens.s20,
                      PxTokens.s8,
                    ),
                    child: Text(
                      savedOnly ? 'Saved collection' : 'Vocabulary matches',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: PxTokens.s20),
                  sliver: SliverList.separated(
                    itemBuilder: (context, i) {
                      final w = matchingWords[i], t = repo.topicOfWord(w);
                      return VocabularyRow(
                        word: w,
                        topic: t,
                        showTopic: true,
                        onOpen: () => openTopic(context, t, word: w),
                      );
                    },
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemCount: matchingWords.length,
                  ),
                ),
              ],
              if (empty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(PxTokens.s24),
                    child: Column(
                      children: [
                        Icon(
                          savedOnly
                              ? Icons.star_border_rounded
                              : Icons.search_off_rounded,
                          size: 48,
                          color: PxTokens.secondary(b),
                        ),
                        const SizedBox(height: PxTokens.s12),
                        Text(
                          savedOnly ? 'No saved matches' : 'No matches',
                          style: PxText.titleL.copyWith(color: ink),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          savedOnly
                              ? 'Save words in the library or change your search.'
                              : 'Try a different word or topic.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: PxTokens.s24)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinnedSearch extends SliverPersistentHeaderDelegate {
  final double height;
  final Widget child;
  const _PinnedSearch({required this.height, required this.child});
  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Material(
        elevation: overlapsContent ? 2 : 0,
        color: PxTokens.background(Theme.of(context).brightness),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Center(child: child),
        ),
      );
  @override
  bool shouldRebuild(covariant _PinnedSearch oldDelegate) =>
      oldDelegate.height != height || oldDelegate.child != child;
}

/// Open editorial layout: a single illustrated color surface per unit, with
/// the title and actual learning progress outside the artwork.
class UnitTile extends StatelessWidget {
  final Unit unit;
  const UnitTile({super.key, required this.unit});
  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repository>(), p = context.watch<ProgressStore>();
    final topics = repo.topicsOf(unit),
        completed = topics
            .where(
              (t) =>
                  t.words.isNotEmpty &&
                  p.topicStats(t).mastered == t.words.length,
            )
            .length;
    final history = watchStudyHistory(context);
    final coverage = history == null
        ? null : StudyCoverage(history, topics.expand((t) => t.words));
    final fraction = coverage?.fraction ?? p.unitFraction(repo, unit),
        b = Theme.of(context).brightness;
    final light = Color.lerp(unit.color, Colors.white, .78)!;
    return Semantics(
      button: true,
      label: coverage == null
          ? '${unit.title}, $completed of ${topics.length} topics mastered'
          : '${unit.title}, ${coverage.label(context)}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => UnitScreen(unit: unit)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        light,
                        Color.lerp(unit.color, Colors.white, .43)!,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(PxTokens.lg),
                  ),
                  child: Stack(
                    children: [
                      if (topics.isNotEmpty)
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(PxTokens.lg),
                            child: TopicCover(topic: topics.first),
                          ),
                        )
                      else
                        Center(child: Text(unit.emoji,
                          style: const TextStyle(fontSize: 54),
                          textScaler: TextScaler.noScaling)),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: PxRing(
                            value: fraction,
                            size: 42,
                            color: PxTokens.indigo,
                            child: Text(
                              '${(fraction * 100).round()}%',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: PxTokens.inkLight,
                              ),
                              textScaler: TextScaler.noScaling,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: PxTokens.s8),
              Text(
                unit.title,
                style: PxText.titleM.copyWith(color: PxTokens.ink(b)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                coverage?.label(context) ?? uiArgs(context,'{a} of {b} topics mastered',[completed,topics.length]),
                style: PxText.label.copyWith(color: PxTokens.secondary(b)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IllustratedUnitCard extends StatelessWidget {
  final Unit unit;
  const IllustratedUnitCard({super.key, required this.unit});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(15) > 23 ? 260 : 200,
    child: UnitTile(unit: unit),
  );
}

class _LibraryEntrance extends StatelessWidget {
  final int index;
  final Widget child;
  const _LibraryEntrance({required this.index, required this.child});
  @override
  Widget build(BuildContext context) =>
      StaggeredArrival(index: index, child: child);
}
