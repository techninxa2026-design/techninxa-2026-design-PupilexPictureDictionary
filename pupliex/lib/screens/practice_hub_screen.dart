import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/px_sheet.dart';
import '../widgets/px_tile.dart';
import '../widgets/motion.dart';
import '../widgets/pip_mascot.dart';
import '../core/models.dart';

import 'package:provider/provider.dart';
import '../v3/transition/reviewed_bindings.dart';


import '../core/repository.dart';
import '../core/progress_store.dart';
import '../widgets/cover_art.dart';
import '../worlds/mesh_object.dart';
import '../worlds/world_registry.dart';
import 'memory_match_screen.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'topic_screen.dart';
import 'settings_screen.dart';
import 'search_screen.dart';

class PracticeHubScreen extends StatefulWidget {
  const PracticeHubScreen({super.key});
  @override
  State<PracticeHubScreen> createState() => _PracticeHubScreenState();
}

class _PracticeHubScreenState extends State<PracticeHubScreen> {
  bool opening = false;
  Future<void> _open(PracticeKind kind) async {
    if (opening) return;
    setState(() => opening = true);
    try {
      final repo = context.read<Repository>();
      if (kind == PracticeKind.daily || kind == PracticeKind.review) {
        await launchPractice(context, kind);
        return;
      }
      final topics = repo.learnableTopics,
          store = context.read<ProgressStore>();
      final mine = repo.allWords
          .where(
            (w) =>
                (store.progressOf(w.id)?.seen ?? 0) > 0 ||
                store.isStarred(w.id),
          )
          .toList();
      final starred = store.starredWords(repo),
          weak = store.weakWords(repo, limit: repo.wordCount);
      final selection = await PxSheet.show<String>(
        context,
        initialSize: .9,
        builder: (sheet, scroll) => CustomScrollView(
          controller: scroll,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                PxTokens.s20,
                PxTokens.s20,
                PxTokens.s20,
                0,
              ),
              sliver: SliverList.list(
                children: [
                  Text(kind.title, style: PxText.titleL),
                  const SizedBox(height: PxTokens.s8),
                  ListTile(
                    leading: const Icon(Icons.auto_awesome_rounded),
                    title: const Text('My words (smart mix)'),
                    subtitle: Text('${mine.length} explored or saved words'),
                    enabled: mine.isNotEmpty,
                    onTap: mine.isEmpty
                        ? null
                        : () => Navigator.pop(sheet, '@mine'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.star_rounded),
                    title: const Text('Starred'),
                    subtitle: Text('${starred.length} saved words'),
                    enabled: starred.isNotEmpty,
                    onTap: starred.isEmpty
                        ? null
                        : () => Navigator.pop(sheet, '@starred'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.refresh_rounded),
                    title: const Text('Weak words'),
                    subtitle: Text('${weak.length} words to revisit'),
                    enabled: weak.isNotEmpty,
                    onTap: weak.isEmpty
                        ? null
                        : () => Navigator.pop(sheet, '@weak'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.public),
                    title: const Text('All topics'),
                    onTap: () => Navigator.pop(sheet, '*'),
                  ),
                  const Divider(),
                  const Text('Pick a topic', style: PxText.titleM),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                PxTokens.s20,
                0,
                PxTokens.s20,
                PxTokens.s20,
              ),
              sliver: SliverList.builder(
                itemCount: topics.length,
                itemBuilder: (context, index) {
                  final t = topics[index];
                  return ListTile(
                    leading: SizedBox(
                      width: 64,
                      height: 48,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(PxTokens.sm),
                        child: TopicCover(topic: t),
                      ),
                    ),
                    title: Text(t.title),
                    subtitle: Text('${t.words.length} words'),
                    onTap: () => Navigator.pop(sheet, t.id),
                  );
                },
              ),
            ),
          ],
        ),
      );
      if (!mounted || selection == null) return;
      final List<Word>? pool = switch (selection) {
        '@mine' => mine,
        '@starred' => starred,
        '@weak' => weak,
        _ => null,
      };
      final t = selection.startsWith('@') || selection == '*'
          ? null
          : repo.topicOrNull(selection);
      if (pool == null && selection != '*' && t == null) return;
      await launchPractice(context, kind, topic: t, words: pool);
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  String _description(PracticeKind k) => switch (k) {
    PracticeKind.flashcards => 'Recall, reveal, self-rate',
    PracticeKind.memory => 'Match six picture-word pairs',
    PracticeKind.speak => 'Say a word into the microphone',
    PracticeKind.mixed => 'A variety of eligible exercises',
    PracticeKind.review => 'Revisit words due today',
    PracticeKind.daily => 'Your personalized daily session',
    PracticeKind.picture => 'Identify an illustrated object',
    PracticeKind.find => 'Choose the matching picture',
    PracticeKind.listen => 'Hear and choose the word',
    PracticeKind.tiles => 'Arrange scrambled letters',
    PracticeKind.typing => 'Type from a cue',
    PracticeKind.scene => 'Find an object in a scene',
    PracticeKind.lightning => 'A 60-second true/false challenge',
  };
  Color _accent(PracticeKind k) => switch (k) {
    PracticeKind.flashcards => PxTokens.indigo,
    PracticeKind.picture => PxTokens.mint,
    PracticeKind.find => PxTokens.sky,
    PracticeKind.scene => PxTokens.coral,
    PracticeKind.listen => PxTokens.sky,
    PracticeKind.speak => PxTokens.mint,
    PracticeKind.tiles => PxTokens.sun,
    PracticeKind.typing => PxTokens.indigo,
    PracticeKind.memory => PxTokens.coral,
    PracticeKind.lightning => PxTokens.sun,
    PracticeKind.mixed => PxTokens.mint,
    PracticeKind.review => PxTokens.mint,
    PracticeKind.daily => PxTokens.sun,
  };
  int _difficulty(PracticeKind k) => switch (k) {
    PracticeKind.flashcards || PracticeKind.listen => 1,
    PracticeKind.picture ||
    PracticeKind.find ||
    PracticeKind.tiles ||
    PracticeKind.memory => 2,
    _ => 3,
  };
  Widget _modeTile(PracticeKind k, PictureApprovals approvals) {
    final b = Theme.of(context).brightness,
        ink = PxTokens.ink(b),
        accent = _accent(k);
    final repo = context.read<Repository>();
    final transition = context.watch<Reviewed2DTransition?>();
    final reviewed = repo.allWords.where((w)=>transition!=null ? transition.wordImage(w.id,gradedCapability:'recognition')!=null : approvals.ids.contains(w.id)&&hasMeshObject(w));
    final locked = switch (k) {
          PracticeKind.memory => memoryDeck(
            reviewed,
            approvals.ids,
            meshOnly: true,
            reviewed2D:transition,
          ).isEmpty,
          PracticeKind.scene => transition!=null ? !repo.allWords.any((w)=>transition.sceneEligible(w.id,w.topicId,w.page)) : !reviewed.any((w)=>meshForTopic(w.topicId)?.visibleIds.contains(w.id)??false),
          _ => k.needsPictures && reviewed.isEmpty,
        },
        enabled = !opening && !locked;
    final difficulty = _difficulty(k);
    return Semantics(
      enabled: enabled,
      child: PxTile(
        key: ValueKey('practice:mode:${k.name}'),
        semanticLabel:
            '${k.title}, ${locked ? 'requires original illustrations' : 'difficulty $difficulty of 3'}',
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(
              accent.withValues(alpha: .20),
              PxTokens.surface(b),
            ),
            PxTokens.tonal(b),
          ],
        ),
        onTap: enabled ? () => _open(k) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(k.icon, color: ink, size: 24),
                const Spacer(),
                Icon(
                  locked ? Icons.lock_outline : Icons.arrow_outward_rounded,
                  color: ink,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: PxTokens.s8),
            ClipRRect(
              borderRadius: BorderRadius.circular(PxTokens.sm),
              child: AspectRatio(
                aspectRatio: 2,
                child: ExcludeSemantics(child: ActivityCover(activity: k.name)),
              ),
            ),
            const SizedBox(height: PxTokens.s8),
            Text(k.title, style: PxText.titleM.copyWith(color: ink)),
            const SizedBox(height: PxTokens.s4),
            Text(
              locked ? 'Requires original illustrations' : _description(k),
              style: PxText.bodyM.copyWith(color: PxTokens.secondary(b)),
            ),
            const SizedBox(height: PxTokens.s8),
            ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: PxTokens.s4),
                      child: Icon(
                        i < difficulty ? Icons.circle : Icons.circle_outlined,
                        color: ink,
                        size: 10,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final approvals = context.read<PictureApprovals>(),
        repo = context.read<Repository>(),
        p = context.watch<ProgressStore>();
    final due = p.dueWords(repo, limit: repo.wordCount).length;
    final groups = <String, List<PracticeKind>>{
      'Choose your activity': [
        PracticeKind.flashcards,
        PracticeKind.picture,
        PracticeKind.find,
        PracticeKind.listen,
        PracticeKind.tiles,
        PracticeKind.typing,
        PracticeKind.scene,
        PracticeKind.memory,
        PracticeKind.speak,
      ],
      'More challenges': [PracticeKind.lightning, PracticeKind.mixed],
    };
    final allModes = groups.values.expand((modes) => modes).toList();
    final b = Theme.of(context).brightness, surface = PxTokens.surface(b);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ColoredBox(
          color: PxTokens.indigo,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  PxTokens.s20,
                  PxTokens.s16,
                  PxTokens.s20,
                  PxTokens.s24,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Practice studio',
                            style: PxText.titleL.copyWith(color: Colors.white),
                          ),
                          Text(
                            'See it, say it, remember it.',
                            style: PxText.bodyM.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const PipMascot(
                      mood: PipMood.happy,
                      size: 52,
                      animate: false,
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'More practice options',
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: Colors.white,
                      ),
                      onSelected: (v) => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => v == 'search'
                              ? const SearchScreen()
                              : const SettingsScreen(),
                        ),
                      ),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'search', child: Text('Search')),
                        PopupMenuItem(
                          value: 'settings',
                          child: Text('Settings'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                height: 28,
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
        Padding(
          padding: const EdgeInsets.fromLTRB(
            PxTokens.s20,
            0,
            PxTokens.s20,
            PxTokens.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: PxTokens.s16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: PxTokens.indigoGradient,
                  borderRadius: BorderRadius.circular(PxTokens.lg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TODAY’S MISSION',
                                style: PxText.label.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Daily challenge',
                                style: PxText.titleL.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                'A short personalized session.',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: PxTokens.s12),
                        const SizedBox(
                          width: 104,
                          height: 94,
                          child: ClipRRect(
                            borderRadius: BorderRadius.all(
                              Radius.circular(PxTokens.sm),
                            ),
                            child: ActivityCover(activity: 'daily'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PxTokens.s12),
                    PxButton(
                      label: 'Start challenge',
                      icon: Icons.bolt_rounded,
                      color: Colors.white,
                      onTap: opening ? null : () => _open(PracticeKind.daily),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                onTap: opening || due == 0
                    ? null
                    : () => _open(PracticeKind.review),
                borderRadius: BorderRadius.circular(PxTokens.md),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: PxTokens.s12),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 72,
                        height: 56,
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          child: ActivityCover(activity: 'review'),
                        ),
                      ),
                      const SizedBox(width: PxTokens.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Smart review',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              due == 0
                                  ? 'You’re caught up!'
                                  : '$due words due today',
                            ),
                          ],
                        ),
                      ),
                      if (due > 0) const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
              if (approvals.ids.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: PxTokens.s12),
                  child: Text(
                    approvals.invalid
                        ? 'Native illustration configuration is invalid. Visual grading is disabled.'
                        : 'Visual games require reviewed artwork. Listening and spelling are available with an English voice.',
                    style: TextStyle(color: context.subtle, fontSize: 12),
                  ),
                ),
              for (final group in groups.entries) ...[
                SectionTitle(group.key),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final single =
                        MediaQuery.textScalerOf(context).scale(15) > 23 ||
                        constraints.maxWidth < 300;
                    final width = single
                        ? constraints.maxWidth
                        : (constraints.maxWidth - PxTokens.s12) / 2;
                    return Wrap(
                      spacing: PxTokens.s12,
                      runSpacing: PxTokens.s12,
                      children: [
                        for (final k in group.value)
                          SizedBox(
                            width: width,
                            child: StaggeredArrival(
                              index: allModes.indexOf(k),
                              child: _modeTile(k, approvals),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: PxTokens.s12),
              ],
              const SizedBox(height: PxTokens.s16),
              const Text(
                'Microphone practice requires an installed offline English speech recognizer.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
