import '../widgets/ui_emoji.dart';
import '../widgets/study_activity.dart';
import 'unit_screen.dart';
import '../l10n/ui_text.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/progress_store.dart';
import '../core/repository.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../theme/motion_prefs.dart';
import '../widgets/px_progress.dart';
import '../widgets/px_button.dart';
import 'topic_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import '../v3/preview/study_review_stats.dart';
import '../v3/preview/study_review.dart';
import '../core/audio.dart';
import '../v3/transition/generated_word_images.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../l10n/generated/app_localizations.dart';

List<DateTime> recentDays(DateTime now, {int count = 14}) => [
  for (var i = count - 1; i >= 0; i--)
    DateTime(now.year, now.month, now.day - i),
];

class ProgressScreen extends StatelessWidget {
  final DateTime? asOf;
  const ProgressScreen({super.key, this.asOf});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressStore>(), repo = context.read<Repository>();
    final glossary = context.watch<Reviewed2DTransition?>()==null
      ?context.watch<GeneratedWordImages?>()?.glossary:null;
    final l=glossary==null?null:AppLocalizations.of(context);
    final history = glossary == null ? null : p.studyHistory();
    final allWeak = p.weakWords(repo, limit: repo.wordCount),
        weak = allWeak.take(10).toList(),
        saved = p.starredWords(repo),
        now = asOf ?? DateTime.now(),
        days = recentDays(now);
    final b = Theme.of(context).brightness,
        ink = PxTokens.ink(b),
        surface = PxTokens.surface(b);
    // "Learned" counts the current vocabulary's entries that entered SRS.
    final learned = repo.allWords.where((w) => p.boxOf(w.id) > 0).length;
    final maxXp = days.fold<int>(
      1,
      (m, d) => math.max(m, p.xpByDay[dayKey(d)] ?? 0),
    );
    final stats = [
      (p.wordsSeen, 'Met'),
      (learned, 'Learned'),
      (p.wordsMastered, 'Mastered'),
    ];
    return ColoredBox(
      color: surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PxTokens.column),
          child: ListView(
            key: const PageStorageKey('progress-editorial'),
            padding: EdgeInsets.zero,
            children: [
              DecoratedBox(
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
                        22,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: UiText(
                                  'Your learning journey',
                                  style: PxText.display.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: uiText(context, 'Search'),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => const SearchScreen(),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.search_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              IconButton(
                                tooltip: uiText(context, 'Settings'),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => const SettingsScreen(),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.settings_outlined,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: PxTokens.s20),
                          if (history != null && l != null)
                            Row(
                              children:[
                                PxRing(
                                  value: (history.countOn(dayKey(now)) / p.studyWordGoal).clamp(0.0,1.0),
                                  color: PxTokens.mint,
                                  size: 90,
                                  trackColor: Colors.white.withValues(alpha:.4),
                                  child: const Icon(Icons.local_library_rounded, color: Colors.white,size:38),
                                ),
                                const SizedBox(width:16),
                                Expanded(child:Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children:[
                                    Text(draftCourseDirection(p.studyCourse).title(l),
                                      style:PxText.titleM.copyWith(color:Colors.white)),
                                    const SizedBox(height:8),
                                    Text(l.offlinePracticeGoal,
                                      style:PxText.label.copyWith(color:Colors.white)),
                                    Text('${history.countOn(dayKey(now))} / ${uiArgs(context, '{a} words', [p.studyWordGoal])}',
                                      style:PxText.titleL.copyWith(color:Colors.white)),
                                  ],
                                )),
                              ],
                            )
                          else Row(
                            children: [
                              PxRing(
                                value: p.levelFraction,
                                color: PxTokens.sun,
                                size: 100,
                                trackColor: Colors.white.withValues(alpha: .68),
                                child: Padding(
                                  padding: const EdgeInsets.all(PxTokens.s12),
                                  child: FittedBox(
                                    child: Text(
                                      '${p.level}',
                                      style: PxText.numeral.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: PxTokens.s16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    UiText(
                                      p.levelTitle,
                                      style: PxText.titleL.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                    TweenAnimationBuilder<int>(
                                      tween: IntTween(begin: 0, end: p.xp),
                                      duration: MotionPrefs.movement(
                                        context,
                                        const Duration(milliseconds: 800),
                                      ),
                                      builder: (context, n, _) => Text(
                                        uiArgs(context,'{a} XP · {b} to next level',[n,p.xpForNext-p.xp]),
                                        style: PxText.bodyM.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: PxTokens.s8),
                                    Text(
                                      uiArgs(context,'{a} day streak · best {b}',[p.streak,p.bestStreak]),
                                      style: PxText.label.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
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
                    if(glossary!=null&&l!=null) ...[
                      OutlinedButton.icon(key:const ValueKey('draft-course-stats'),
                        icon:const Icon(Icons.insights),
                        onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(
                          builder:(_)=>StudyReviewStatsScreen(words:repo.allWords,
                            glossary:glossary,initialDirection:p.studyCourse,
                            onReview:(direction,skill) async {
                              final images=context.read<GeneratedWordImages?>()!;
                              final speaker=context.read<Speaker>();
                              await Navigator.of(context).push(MaterialPageRoute<void>(
                                builder:(_)=>StudyReview(images:images,pool:repo.allWords,
                                  voice:speaker,initialDirection:direction.name,initialSkill:skill,
                                  onPracticed:(mode,id)=>p.studyHistory(mode.name).save(
                                    word:id,day:dayKey(DateTime.now())),
                                )));
                            }))),
                        label:Text(l.draftCourseStats)),
                      Text(l.draftReviewNote,style:PxText.label.copyWith(color:PxTokens.secondary(b))),
                      const SizedBox(height:16),
                      Material(
                        type: MaterialType.transparency,
                        child: StudyActivity(
                          history: history!,
                          days: days,
                          onUnit: (unit) => Navigator.of(context).push(
                            MaterialPageRoute<void>(builder: (_) => UnitScreen(unit: unit)),
                          ),
                        ),
                      ),
                    ],
                    if (history == null || p.xp > 0 || p.sessions > 0 ||
                        allWeak.isNotEmpty || learned > 0 || p.badges.isNotEmpty) ...[
                    if (l != null) ...[
                      Text(l.legacyEnglishProgress,style:PxText.titleM.copyWith(color:ink)),
                      const SizedBox(height:8),
                    ],
                    LayoutBuilder(
                      builder: (context, c) {
                        final wide =
                            MediaQuery.textScalerOf(context).scale(15) <= 23 &&
                            c.maxWidth >= 280;
                        final children = [
                          for (var i = 0; i < stats.length; i++)
                            _StatTile(
                              value: stats[i].$1,
                              label: stats[i].$2,
                              icon: [
                                Icons.visibility_rounded,
                                Icons.school_rounded,
                                Icons.verified_rounded,
                              ][i],
                              accent: [
                                PxTokens.sky,
                                PxTokens.indigo,
                                PxTokens.mint,
                              ][i],
                            ),
                        ];
                        return wide
                            ? Row(
                                children: [
                                  for (var i = 0; i < children.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    Expanded(child: children[i]),
                                  ],
                                ],
                              )
                            : Column(
                                children: [
                                  for (final child in children)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: child,
                                    ),
                                ],
                              );
                      },
                    ),
                    const SizedBox(height: PxTokens.s12),
                    Text(
                      uiArgs(context,'{a} of {b} entries explored · {c} due for review',[p.wordsSeen,repo.wordCount,p.dueWords(repo,limit:repo.wordCount).length]),
                      style: PxText.bodyM.copyWith(
                        color: PxTokens.secondary(b),
                      ),
                    ),
                    const SizedBox(height: PxTokens.s24),
                    UiText(
                      'Last 14 days',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    LayoutBuilder(
                      builder: (context, c) {
                        final columns =
                            c.maxWidth >= 520 &&
                                MediaQuery.textScalerOf(context).scale(15) <= 23
                            ? 14
                            : MediaQuery.textScalerOf(context).scale(15) > 23
                            ? 4
                            : 7;
                        final width =
                            (c.maxWidth - 6 * (columns - 1)) / columns;
                        return Wrap(
                          spacing: 6,
                          runSpacing: 12,
                          children: [
                            for (final d in days)
                              SizedBox(
                                width: width,
                                child: Column(
                                  children: [
                                    Semantics(
                                      key: ValueKey('heat:${dayKey(d)}'),
                                      excludeSemantics: true,
                                      label:
                                          '${dayKey(d)}: ${p.xpByDay[dayKey(d)] ?? 0} XP${dayKey(d) == dayKey(now) ? ', today' : ''}${p.goalDays.contains(dayKey(d)) ? ', goal reached' : ''}',
                                      child: Container(
                                        height: 36,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Color.lerp(
                                            PxTokens.tonal(b),
                                            PxTokens.mint,
                                            ((p.xpByDay[dayKey(d)] ?? 0) /
                                                    maxXp)
                                                .clamp(0.0, 1.0)
                                                .toDouble(),
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            PxTokens.sm,
                                          ),
                                          border: Border.all(
                                            color: dayKey(d) == dayKey(now)
                                                ? ink
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                        child: Icon(
                                          p.goalDays.contains(dayKey(d))
                                              ? Icons.check_rounded
                                              : Icons.remove_rounded,
                                          color: PxTokens.readableOn(
                                            Color.lerp(
                                              PxTokens.tonal(b),
                                              PxTokens.mint,
                                              ((p.xpByDay[dayKey(d)] ?? 0) /
                                                      maxXp)
                                                  .clamp(0.0, 1.0)
                                                  .toDouble(),
                                            )!,
                                          ),
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: PxTokens.s4),
                                    Text(
                                      '${d.day}',
                                      style: PxText.label.copyWith(color: ink),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: PxTokens.s24),
                    UiText(
                      'Unit progress',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    for (final u in repo.units)
                      Padding(
                        key: ValueKey('progress:unit:${u.id}'),
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.auto_stories_outlined,
                                  color: u.color,
                                  size: 20,
                                ),
                                const SizedBox(width: PxTokens.s8),
                                Expanded(
                                  child: Text(
                                    u.title,
                                    style: PxText.bodyM.copyWith(color: ink),
                                  ),
                                ),
                                Text(
                                  '${(p.unitFraction(repo, u) * 100).round()}%',
                                  style: PxText.label.copyWith(color: ink),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            PxProgressBar(
                              value: p.unitFraction(repo, u),
                              color: u.color,
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: PxTokens.s20),
                    UiText(
                      'Achievements',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    Text(
                      uiArgs(context,'{a} / {b} unlocked',[badgeDefs.where((a)=>p.badges.contains(a.id)).length,badgeDefs.length]),
                      style: PxText.bodyM.copyWith(
                        color: PxTokens.secondary(b),
                      ),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    LayoutBuilder(
                      builder: (context, c) {
                        final cols =
                                MediaQuery.textScalerOf(context).scale(15) > 23
                                ? 1
                                : 3,
                            width = (c.maxWidth - 8 * (cols - 1)) / cols;
                        return Wrap(
                          spacing: 8,
                          runSpacing: 16,
                          children: [
                            for (final a in badgeDefs)
                              SizedBox(
                                width: width,
                                child: Column(
                                  children: [
                                    _AchievementMedallion(
                                      id: a.id,
                                      emoji: a.emoji,
                                      title: a.title,
                                      hint: a.desc,
                                      unlocked: p.badges.contains(a.id),
                                    ),
                                    const SizedBox(height: 6),
                                    UiText(
                                      a.title,
                                      textAlign: TextAlign.center,
                                      style: PxText.label.copyWith(color: ink),
                                    ),
                                    UiText(
                                      a.desc,
                                      textAlign: TextAlign.center,
                                      style: PxText.label.copyWith(
                                        color: PxTokens.secondary(b),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: PxTokens.s24),
                    UiText(
                      'Weak vocabulary',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    if (weak.isEmpty)
                      const UiText('Words you find difficult will appear here.')
                    else ...[
                      for (final w in weak)
                        VocabularyRow(
                          word: w,
                          topic: repo.topicOfWord(w),
                          onOpen: () =>
                              openTopic(context, repo.topicOfWord(w), word: w),
                        ),
                      if (allWeak.length > weak.length)
                        PxButton(
                          label: uiArgs(context,'View all {a} weak words',[allWeak.length]),
                          variant: PxButtonVariant.tonal,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const SearchScreen(initialWeak: true),
                            ),
                          ),
                        ),
                      const SizedBox(height: PxTokens.s8),
                      PxButton(
                        label: 'Practice weak words',
                        onTap: () => unawaited(
                          launchPractice(
                            context,
                            PracticeKind.mixed,
                            words: allWeak,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: PxTokens.s24),
                    ],
                    UiText(
                      'Starred words',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    if (saved.isEmpty)
                      const UiText(
                        'Save words to create your personal collection.',
                      )
                    else ...[
                      for (final w in saved.take(20))
                        VocabularyRow(
                          word: w,
                          topic: repo.topicOfWord(w),
                          onOpen: () =>
                              openTopic(context, repo.topicOfWord(w), word: w),
                        ),
                      if (saved.length > 20) ...[
                        Text(
                          uiArgs(context,'Showing 20 of {a} saved words.',[saved.length]),
                          style: PxText.bodyM.copyWith(
                            color: PxTokens.secondary(b),
                          ),
                        ),
                        const SizedBox(height: PxTokens.s8),
                        PxButton(
                          label: uiArgs(context,'View all {a} saved words',[saved.length]),
                          variant: PxButtonVariant.tonal,
                          icon: Icons.star_outline_rounded,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const SearchScreen(initialSaved: true),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: PxTokens.s8),
                      PxButton(
                        label: 'Practice saved words',
                        variant: weak.isEmpty
                            ? PxButtonVariant.filled
                            : PxButtonVariant.tonal,
                        onTap: () => unawaited(
                          launchPractice(
                            context,
                            PracticeKind.mixed,
                            words: saved,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: PxTokens.s24),
                    UiText(
                      'Appearance',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final mode in ThemeMode.values)
                          ChoiceChip(
                            label: Text(mode.name),
                            selected: p.themeMode == mode,
                            onSelected: (_) => p.updateSettings(theme: mode),
                          ),
                      ],
                    ),
                    if (p.saveError != null)
                      const UiText('Local storage could not be updated.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color accent;
  const _StatTile({
    required this.value,
    required this.label,
    required this.icon,
    required this.accent,
  });
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness, ink = PxTokens.ink(b);
    return Semantics(
      key: ValueKey('progress:stat:$label'),
      label: '$label $value',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            accent.withValues(alpha: .12),
            PxTokens.surface(b),
          ),
          borderRadius: BorderRadius.circular(PxTokens.md),
          border: Border.all(color: PxTokens.outline(b)),
        ),
        child: Column(
          children: [
            Icon(icon, color: ink, size: 24),
            const SizedBox(height: 4),
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: value),
              duration: MotionPrefs.movement(
                context,
                const Duration(milliseconds: 800),
              ),
              builder: (context, n, _) => FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$n',
                  style: PxText.numeral.copyWith(color: ink, fontSize: 28),
                ),
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: PxText.label.copyWith(color: PxTokens.secondary(b)),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementMedallion extends StatelessWidget {
  final String id, emoji, title, hint;
  final bool unlocked;
  const _AchievementMedallion({
    required this.id,
    required this.emoji,
    required this.title,
    required this.hint,
    required this.unlocked,
  });
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Semantics(
      key: ValueKey('progress:badge:$id'),
      label: '$title, ${unlocked ? 'unlocked' : 'locked'}. $hint',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 64,
        child: ClipOval(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: unlocked
                  ? const LinearGradient(
                      colors: [PxTokens.sun, PxTokens.coral],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: unlocked ? null : PxTokens.tonal(b),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (unlocked)
                  UiEmoji(emoji, size: 30)
                else
                  Icon(
                    Icons.lock_outline_rounded,
                    color: PxTokens.secondary(b),
                    size: 28,
                  ),
                if (unlocked && !MotionPrefs.reduced(context))
                  Positioned.fill(
                    child: IgnorePointer(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey((id, unlocked)),
                        tween: Tween(begin: 0, end: 1),
                        duration: MotionPrefs.badgeUnlock,
                        builder: (context, v, _) => v >= 1
                            ? const SizedBox.shrink()
                            : FractionallySizedBox(
                                alignment: Alignment(-1 + 2 * v, 0),
                                widthFactor: .24,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Colors.white.withValues(alpha: .55),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                      ),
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

