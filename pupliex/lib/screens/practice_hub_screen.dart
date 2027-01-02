import '../l10n/ui_text.dart';
import '../l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/px_sheet.dart';
import '../widgets/px_tile.dart';
import '../widgets/motion.dart';
import '../widgets/pip_mascot.dart';
import '../core/models.dart';
import '../core/audio.dart';
import '../core/quiz.dart';

import 'package:provider/provider.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../v3/transition/generated_word_images.dart';


import '../core/repository.dart';
import '../core/progress_store.dart';
import '../widgets/cover_art.dart';
import 'memory_match_screen.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'topic_screen.dart';
import 'settings_screen.dart';
import '../v3/preview/study_course_picker.dart';
import '../v3/preview/study_review_stats.dart';
import 'search_screen.dart';

class PracticeHubScreen extends StatefulWidget {
  const PracticeHubScreen({super.key});
  @override
  State<PracticeHubScreen> createState() => _PracticeHubScreenState();
}

class _PracticeHubScreenState extends State<PracticeHubScreen> {
  bool opening = false;
  Future<void> _open(PracticeKind kind, {bool legacyReview = false}) async {
    if (opening) return;
    setState(() => opening = true);
    try {
      final repo = context.read<Repository>();
      if (kind == PracticeKind.daily || kind == PracticeKind.review) {
        await launchPractice(context, kind, legacyReview: legacyReview);
        return;
      }
      final topics = repo.learnableTopics,
          store = context.read<ProgressStore>();
      final glossary = context.read<Reviewed2DTransition?>() == null
          ? context.read<GeneratedWordImages?>()?.glossary : null;
      final course = store.studyCourse;
      final history = glossary == null ? null : store.studyHistory(course);
      final overview = glossary == null ? null : await StudyReviewOverview.load(
        words: repo.allWords, glossary: glossary, direction: draftCourseDirection(course),
      );
      if (!mounted) return;
      final mine = repo.allWords
          .where(
            (w) =>
                (history?.practiced(w.id) ?? ((store.progressOf(w.id)?.seen ?? 0) > 0)) ||
                store.isStarred(w.id),
          )
          .toList();
      final starred = store.starredWords(repo),
          weak = overview == null ? store.weakWords(repo, limit: repo.wordCount)
              : repo.allWords.where((w) => overview.weakIds.contains(w.id)).toList(),
          due = repo.allWords.where((w) => overview?.dueIds.contains(w.id) == true).toList();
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
                  UiText(kind.title, style: PxText.titleL),
                  const SizedBox(height: PxTokens.s8),
                  ListTile(
                    leading: const Icon(Icons.auto_awesome_rounded),
                    title: const UiText('My words (smart mix)'),
                    subtitle: Text(uiArgs(context,'{a} explored or saved words',[mine.length])),
                    enabled: mine.isNotEmpty,
                    onTap: mine.isEmpty
                        ? null
                        : () => Navigator.pop(sheet, '@mine'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.star_rounded),
                    title: const UiText('Starred'),
                    subtitle: Text(uiArgs(context,'{a} saved words',[starred.length])),
                    enabled: starred.isNotEmpty,
                    onTap: starred.isEmpty
                        ? null
                        : () => Navigator.pop(sheet, '@starred'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.refresh_rounded),
                    title: const UiText('Weak words'),
                    subtitle: Text(uiArgs(context,'{a} words to revisit',[weak.length])),
                    enabled: weak.isNotEmpty,
                    onTap: weak.isEmpty
                        ? null
                        : () => Navigator.pop(sheet, '@weak'),
                  ),
                  if (overview != null)
                    ListTile(
                      leading: const Icon(Icons.schedule),
                      title: Text(AppLocalizations.of(context).draftReviewDue),
                      subtitle: Text(uiArgs(context,'{a} words',[due.length])),
                      enabled: due.isNotEmpty,
                      onTap: due.isEmpty ? null : () => Navigator.pop(sheet, '@due'),
                    ),
                  ListTile(
                    leading: const Icon(Icons.public),
                    title: const UiText('All topics'),
                    onTap: () => Navigator.pop(sheet, '*'),
                  ),
                  const Divider(),
                  const UiText('Pick a topic', style: PxText.titleM),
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
                    subtitle: Text(uiArgs(context,'{a} words',[t.words.length])),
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
        '@due' => due,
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
    final reviewed = repo.allWords.where((w)=>transition?.wordImage(w.id, gradedCapability: 'recognition') != null);
    final preview = transition == null && k.hasPrivatePreview &&
        context.watch<GeneratedWordImages?>()?.glossary != null;
    final locked = !preview && switch (k) {
          PracticeKind.memory => memoryDeck(
            reviewed,
            approvals.ids,

            reviewed2D:transition,
          ).isEmpty,
          PracticeKind.scene => transition == null || !repo.allWords.any((w) => transition.sceneEligible(w.id, w.topicId, w.page)),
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
            UiText(k.title, style: PxText.titleM.copyWith(color: ink)),
            const SizedBox(height: PxTokens.s4),
            UiText(
              locked ? 'Requires original illustrations' : preview ? (k == PracticeKind.listen
                  ? AppLocalizations.of(context).previewLanguageNote
                  : 'Unreviewed artwork. No scores.') : _description(k),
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
    final speaker = context.read<Speaker>();
    final reviewed = context.watch<Reviewed2DTransition?>();
    final privateStudy = reviewed == null &&
        context.watch<GeneratedWordImages?>()?.glossary != null;
    final groups = <String, List<PracticeKind>>{
      'Recognition': [PracticeKind.flashcards, PracticeKind.picture, PracticeKind.find],
      'Listening and speaking': [PracticeKind.listen, PracticeKind.speak],
      'Spelling and typing': [PracticeKind.tiles, PracticeKind.typing],
      'Scenes and games': [PracticeKind.scene, PracticeKind.memory, PracticeKind.lightning],
      'Mixed practice': [PracticeKind.mixed],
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
                          UiText(
                            'Practice studio',
                            style: PxText.titleL.copyWith(color: Colors.white),
                          ),
                          UiText(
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
                        PopupMenuItem(value: 'search', child: UiText('Search')),
                        PopupMenuItem(
                          value: 'settings',
                          child: UiText('Settings'),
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
              if (privateStudy) ...[
                const StudyCoursePicker(),
                const SizedBox(height: PxTokens.s12),
                FilledButton.tonalIcon(
                  key: const ValueKey('practice-course-review'),
                  onPressed: opening ? null : () => _open(PracticeKind.review),
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(AppLocalizations.of(context).draftReviewTitle),
                ),
                const SizedBox(height: PxTokens.s12),
              ],
              ValueListenableBuilder<bool>(
                valueListenable: speaker.availability,
                builder: (context, audioAvailable, _) {
                  final engine = SessionBuilder(
                    repo,
                    p,
                    audioAvailable: audioAvailable,
                    reviewed2D: reviewed,
                  );
                  final scheduled = p.dueWords(repo, limit: repo.wordCount).length;
                  final due = engine.reviewableCount;
                  final done = privateStudy && p.studyHistory().completedDaily(dayKey(DateTime.now()));
                  final daily = privateStudy
                      ? context.read<GeneratedWordImages?>()!.glossary!.count.clamp(0,10)
                      : engine.dailyChallenge().length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!privateStudy || scheduled > 0) ...[
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: PxTokens.deepOcean,
                          borderRadius: BorderRadius.circular(PxTokens.lg),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(privateStudy ? AppLocalizations.of(context).draftReviewLegacy : uiText(context,'Smart review'), style: PxText.titleL.copyWith(color: Colors.white)),
                            const SizedBox(height: 8),
                            Text(
                              due > 0
                                  ? uiArgs(context, '{a} words due today', [due])
                                  : uiText(context, scheduled == 0 ? 'You’re caught up!' : 'No questions available'),
                              style: PxText.bodyM.copyWith(color: Colors.white),
                            ),
                            if (scheduled > due) ...[
                              const SizedBox(height: 4),
                              Text(
                                uiArgs(context, '{a} entries excluded (duplicate or unavailable cues)', [scheduled - due]),
                                style: PxText.label.copyWith(color: Colors.white),
                              ),
                            ],
                            if (due > 0 || (scheduled > 0 && !audioAvailable)) ...[
                              const SizedBox(height: 16),
                              PxButton(
                                label: 'Review vocabulary',
                                icon: Icons.refresh_rounded,
                                color: PxTokens.mint,
                                onTap: opening ? null : () => _open(PracticeKind.review, legacyReview: privateStudy),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ],
                      PxTile(
                        onTap: opening || (daily == 0 && audioAvailable)
                            ? null : () => _open(PracticeKind.daily),
                        child: Row(children: [
                          const Icon(Icons.bolt_rounded, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const UiText('Daily challenge', style: PxText.titleM),
                                Text(done ? AppLocalizations.of(context).offlineTodayDone : daily == 0
                                    ? uiText(context, 'No questions available')
                                    : '$daily ${uiText(context, 'Questions')}'),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ]),
                      ),
                    ],
                  );
                },
              ),
              if (approvals.ids.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: PxTokens.s12),
                  child: Text(
                    approvals.invalid
                        ? 'Native illustration configuration is invalid. Visual grading is disabled.'
                        : privateStudy
                            ? AppLocalizations.of(context).previewLanguageNote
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
              if (privateStudy)
                Text(AppLocalizations.of(context).offlineRecognizer, style: const TextStyle(fontSize: 12))
              else const UiText(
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
