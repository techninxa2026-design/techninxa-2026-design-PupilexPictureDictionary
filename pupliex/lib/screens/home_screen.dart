import '../v3/preview/study_coverage.dart';
import '../widgets/ui_emoji.dart';
import '../v3/transition/generated_word_images.dart';
import '../v3/preview/study_round_screen.dart';
import '../v3/preview/study_production.dart';
import '../v3/preview/study_review_stats.dart';
import '../v3/preview/study_path.dart';
import '../v3/data/foundation.dart';
import '../v3/multilingual/course_screen.dart';
import '../l10n/ui_text.dart';
import '../l10n/generated/app_localizations.dart';
import '../l10n/ui_locale.dart';
import '../widgets/interface_language_picker.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/quiz.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';
import '../theme/px_text.dart';
import '../widgets/pip_mascot.dart';
import '../widgets/px_button.dart';
import '../widgets/px_progress.dart';
import '../widgets/px_sheet.dart';
import '../widgets/px_tile.dart';
import '../widgets/phase_b_motion.dart';
import '../widgets/motion.dart';
import '../widgets/cover_art.dart';
import '../widgets/study_lesson_card.dart';
import '../widgets/picture_crop.dart';
import '../v3/transition/reviewed_bindings.dart';
import 'guided_lesson_screen.dart';
import 'library_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'topic_screen.dart';

Word? wordOfDay(Repository repo, DateTime date) {
  if (repo.allWords.isEmpty) return null;
  final day = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).difference(DateTime.utc(2000)).inDays;
  return repo.allWords[day % repo.allWords.length];
}

/// Consecutive recorded activity days, distinct from the existing goal-reward
/// streak. Includes zero-XP study without changing reward scoring.
int homeActivityStreak(ProgressStore store, DateTime now) {
  bool active(DateTime date) {
    final key = dayKey(date);
    return store.isActivityDay(key);
  }

  var day = DateTime(now.year, now.month, now.day);
  if (!active(day)) day = DateTime(day.year, day.month, day.day - 1);
  var count = 0;
  while (active(day)) {
    count++;
    day = DateTime(day.year, day.month, day.day - 1);
  }
  return count;
}

class HomeScreen extends StatelessWidget {
  final VoidCallback onLibrary;
  final VoidCallback? onProgress;
  final DateTime? asOf;
  const HomeScreen({
    super.key,
    required this.onLibrary,
    this.onProgress,
    this.asOf,
  });
  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repository>(), p = context.watch<ProgressStore>();
    final now = asOf ?? DateTime.now(),
        featured = recommendedWorld(repo, p),
        today = wordOfDay(repo, now);
    final last = repo.topicOrNull(p.lastTopicId);
    final fallback = last != null && last.words.isNotEmpty ? last : featured;
    final speaker = context.read<Speaker>();
    final reviewed = context.watch<Reviewed2DTransition?>();
    final b = Theme.of(context).brightness,
        ink = PxTokens.ink(b);
    final surface = PxTokens.background(b);
    final images = context.watch<GeneratedWordImages?>();
    final study = images?.glossary != null && reviewed == null;
    final history = study ? p.studyHistory() : null;
    final resume = study ? recommendedStudyWorld(repo, p) : fallback;
    final headerInk = study ? ink : Colors.white;
    final accent = study ? PxTokens.accent(b) : PxTokens.indigo;
    final courses = context.read<V3Foundation?>() != null;
    final continuing = study ? history!.currentLesson == resume?.id : last != null && last.id == resume?.id;
    return ColoredBox(
      color: surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: PxTokens.column),
          child: CustomScrollView(
            key: const PageStorageKey('home'),
            slivers: [
              SliverToBoxAdapter(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: study
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [PxTokens.tonal(b), surface],
                          )
                        : PxTokens.indigoGradient,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          MediaQuery.paddingOf(context).top + (study ? 8 : 12),
                          20,
                          study ? 14 : 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Enter(
                              index: 0,
                              child: Row(
                                children: [
                                  Semantics(
                                    label: uiText(context,'Your avatar'),
                                    child: Container(
                                      width: 44,
                                      height: 44,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: study ? PxTokens.surface(b) : Colors.white.withValues(
                                          alpha: .16,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: UiEmoji(p.avatar, size: 24),
                                    ),
                                  ),
                                  const SizedBox(width: PxTokens.s12),
                                  Expanded(
                                    child: Text(
                                      p.name.isEmpty
                                          ? uiText(context,'Hi, Explorer')
                                          : uiArgs(context,'Hi, {a}',[p.name]),
                                      maxLines: study ? 2 : null,
                                      overflow: study ? TextOverflow.ellipsis : null,
                                      style: PxText.titleM.copyWith(
                                        color: headerInk,
                                      ),
                                    ),
                                  ),
                                  if (context.watch<UiLocaleController?>() != null)
                                    InterfaceLanguagePicker(color: headerInk),
                                  IconButton(
                                    tooltip: uiText(context,'Settings'),
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => const SettingsScreen(),
                                      ),
                                    ),
                                    icon: Icon(
                                      Icons.settings_outlined,
                                      color: headerInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!study) ...[
                              const SizedBox(height: PxTokens.s16),
                              UiText('Discover words.', style: PxText.display.copyWith(color: Colors.white)),
                            ],
                            SizedBox(height: study ? 12 : PxTokens.s16),
                            Material(
                              color: study ? PxTokens.surface(b) : Colors.white,
                              elevation: study ? 1 : 0,
                              shadowColor: PxTokens.deepOcean.withValues(alpha: .25),
                              borderRadius: BorderRadius.circular(PxTokens.lg),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(
                                  PxTokens.lg,
                                ),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => const SearchScreen(),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: PxTokens.s16,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.search_rounded,
                                        color: accent,
                                      ),
                                      const SizedBox(width: PxTokens.s12),
                                      Expanded(
                                        child: UiText(
                                          'Search vocabulary',
                                          style: PxText.bodyM.copyWith(
                                            color: study ? PxTokens.secondary(b) : PxTokens.secondaryLight,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_forward_rounded,
                                        color: accent,
                                        size: 20,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: PxTokens.s16),
                            if (study && resume != null)
                              _Enter(
                                index: 1,
                                child: StudyLessonCard(
                                  topic: resume,
                                  images: images!,
                                  continuing: continuing,
                                  onStart: () => openGuidedLesson(context, resume),
                                ),
                              ),
                            if (!study) ...[
                              _Enter(
                                index: 1,
                                child: _GoalHero(topic: resume, continuing: continuing),
                              ),
                              const SizedBox(height: PxTokens.s12),
                              _stats(context, p, now),
                              if (courses) ...[
                                const SizedBox(height: PxTokens.s8),
                                _courses(context, inverted: true),
                              ],
                            ],
                          ],
                        ),
                      ),
                      if (!study) Container(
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
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  PxTokens.s20,
                  0,
                  PxTokens.s20,
                  30,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (study) ...[
                      const StudyPathButton(),
                      FilledButton.tonalIcon(
                        key: const ValueKey('home-course-review'),
                        onPressed: () => unawaited(launchPractice(context, PracticeKind.review)),
                        icon: const Icon(Icons.replay_rounded),
                        label: Text(AppLocalizations.of(context).draftReviewTitle),
                      ),
                      const SizedBox(height: PxTokens.s12),
                      if (courses && signedCourseConfigured) ...[
                        _courses(context),
                        const SizedBox(height: PxTokens.s16),
                      ],
                    ],
                    UiText(
                      'Practice today',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    const SizedBox(height: PxTokens.s8),
                    ValueListenableBuilder<bool>(
                      valueListenable: speaker.availability,
                      builder: (context, audioAvailable, _) {
                        final engine = SessionBuilder(
                          repo,
                          p,
                          audioAvailable: audioAvailable,
                          reviewed2D: reviewed,
                        );
                        final scheduled = p
                            .dueWords(repo, limit: repo.wordCount)
                            .length;
                        final due = engine.reviewableCount;
                        final done = history?.completedDaily(dayKey(now)) ?? false;
                        final daily = study ? (done ? 0 : math.min(10, images!.glossary!.count))
                            : engine.dailyChallenge().length;
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            final sideBySide =
                                constraints.maxWidth >= 320 &&
                                MediaQuery.textScalerOf(context).scale(15) <= 20;
                            final review = study && scheduled == 0
                                ? _Enter(
                                    index: 2,
                                    child: _ActivityTile(
                                      title: 'Mixed practice',
                                      value: '${math.min(10, images!.glossary!.count)}',
                                      subtitle: 'Questions',
                                      icon: Icons.shuffle_rounded,
                                      color: PxTokens.mint,
                                      onTap: () => unawaited(launchPractice(context, PracticeKind.mixed)),
                                    ),
                                  )
                                : _Enter(
                              index: 2,
                              child: _ActivityTile(
                                title: study ? AppLocalizations.of(context).draftReviewLegacy : 'Review vocabulary',
                                value: '$due',
                                pulse: due > 0,
                                subtitle: due == 0
                                    ? (scheduled == 0
                                        ? 'You’re caught up!'
                                        : 'No questions available')
                                    : 'Words due',
                                detail: scheduled > due
                                    ? uiArgs(context, '{a} entries excluded (duplicate or unavailable cues)', [scheduled - due])
                                    : null,
                                icon: Icons.refresh_rounded,
                                color: PxTokens.mint,
                                onTap: due == 0 && (scheduled == 0 || audioAvailable)
                                    ? null
                                    : () => unawaited(
                                        launchPractice(
                                          context,
                                          PracticeKind.review,
                                          legacyReview: study,
                                        ),
                                      ),
                              ),
                            );
                            final challenge = _Enter(
                              index: 3,
                              child: _ActivityTile(
                                title: 'Daily challenge',
                                value: done ? '✓' : '$daily',
                                shine: daily > 0,
                                subtitle: done ? 'Done' : daily == 0
                                    ? 'No questions available'
                                    : 'Questions',
                                icon: Icons.bolt_rounded,
                                color: PxTokens.sun,
                                onTap: !study && daily == 0 && audioAvailable
                                    ? null
                                    : () => unawaited(
                                        launchPractice(context, PracticeKind.daily),
                                      ),
                              ),
                            );
                            return sideBySide
                                ? Row(
                                    key: const ValueKey('home-practice-bento'),
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(child: review),
                                      const SizedBox(width: PxTokens.s12),
                                      Expanded(child: challenge),
                                    ],
                                  )
                                : Column(
                                    key: const ValueKey('home-practice-stacked'),
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      review,
                                      const SizedBox(height: PxTokens.s12),
                                      challenge,
                                    ],
                                  );
                          },
                        );
                      },
                    ),
                    if (study) ...[
                      const SizedBox(height: PxTokens.s20),
                      Material(
                        color: PxTokens.deepOcean,
                        clipBehavior: Clip.antiAlias,
                        borderRadius: BorderRadius.circular(PxTokens.md),
                        child: InkWell(
                          onTap: onProgress,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _DailyGoal(practiceCount: history!.countOn(dayKey(now))),
                                const SizedBox(height: 12),
                                Text(AppLocalizations.of(context).offlinePracticeGoalInfo,
                                  style: PxText.bodyM.copyWith(color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (today != null) ...[
                      const SizedBox(height: PxTokens.s24),
                      _Enter(
                        index: 4,
                        child: _DailyWord(
                          word: today,
                          topic: repo.topicOfWord(today),
                        ),
                      ),
                    ],
                    const SizedBox(height: PxTokens.s24),
                    _Enter(
                      index: 5,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PxTokens.md),
                        onTap: onProgress,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: PxTokens.s8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: UiText(
                                      'This week',
                                      style: PxText.titleL.copyWith(color: ink),
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right_rounded),
                                ],
                              ),
                              const SizedBox(height: PxTokens.s16),
                              _WeekStrip(now: now),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: PxTokens.s24),
                    _Enter(
                      index: 6,
                      child: Row(
                        children: [
                          Expanded(
                            child: UiText(
                              'Browse the dictionary',
                              style: PxText.titleL.copyWith(color: ink),
                            ),
                          ),
                          TextButton(
                            onPressed: onLibrary,
                            child: const UiText('See all'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(15) > 23
                          ? 244
                          : 170,
                      child: ListView.separated(
                        key: const PageStorageKey('home-units'),
                        scrollDirection: Axis.horizontal,
                        itemCount: repo.units.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: PxTokens.s16),
                        itemBuilder: (context, i) =>
                            _UnitCard(unit: repo.units[i]),
                      ),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    PxButton(
                      label: uiText(context,'All learning worlds'),
                      variant: PxButtonVariant.tonal,
                      icon: Icons.grid_view_rounded,
                      onTap: onLibrary,
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stats(BuildContext context, ProgressStore p, DateTime now) => Wrap(
    spacing: PxTokens.s8,
    runSpacing: PxTokens.s8,
    children: [
      _HeaderPill(child: _StreakStat(streak: homeActivityStreak(p, now))),
      _HeaderPill(child: _HeaderStat(
        icon: Icons.flag_rounded, label: uiArgs(context, '{a} goal streak', [p.streak]))),
      _HeaderPill(child: _HeaderStat(icon: Icons.bolt_rounded, label: '${p.xp} XP')),
      _HeaderPill(child: _HeaderStat(
        icon: Icons.star_rounded,
        label: uiArgs(context, 'Level {a} · {b}', [p.level, uiText(context, p.levelTitle)]))),
    ],
  );

  Widget _courses(BuildContext context, {bool inverted = false}) => OutlinedButton.icon(
    key: const ValueKey('home:language-courses'),
    style: inverted ? OutlinedButton.styleFrom(
      foregroundColor: Colors.white,
      side: const BorderSide(color: Colors.white70),
    ) : null,
    onPressed: () => openLanguageCourses(context),
    icon: const Icon(Icons.language),
    label: const UiText('Language courses'),
  );
}

class _HeaderPill extends StatelessWidget {
  final Widget child;
  const _HeaderPill({required this.child});
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(PxTokens.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: PxTokens.s12,
        vertical: PxTokens.s8,
      ),
      child: child,
    ),
  );
}

class _HeaderStat extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeaderStat({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: PxTokens.sun),
      const SizedBox(width: 6),
      Flexible(
        child: UiText(label, style: PxText.label.copyWith(color: Colors.white)),
      ),
    ],
  );
}

/// Animates an actual streak increase, not every visit to Home.
class _StreakStat extends StatefulWidget {
  final int streak;
  const _StreakStat({required this.streak});
  @override
  State<_StreakStat> createState() => _StreakStatState();
}

class _StreakStatState extends State<_StreakStat>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(
    vsync: this,
    duration: MotionPrefs.streakIncrement,
    value: 1,
  );
  late int previous = widget.streak;
  bool pending = false;
  @override
  void didUpdateWidget(covariant _StreakStat oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.streak > oldWidget.streak) {
      previous = oldWidget.streak;
      pending = true;
      _playIfVisible();
    } else if (widget.streak < oldWidget.streak) {
      pending = false;
      previous = widget.streak;
      motion.stop();
      motion.value = 1;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _playIfVisible();
  }

  void _playIfVisible() {
    if (MotionPrefs.reduced(context)) {
      motion.stop();
      motion.value = 1;
    }
    if (!pending || !TickerMode.valuesOf(context).enabled) return;
    pending = false;
    if (!MotionPrefs.reduced(context)) motion.forward(from: 0);
    final store = context.read<ProgressStore>();
    if (store.haptics) {
      unawaited(HapticFeedback.mediumImpact().catchError((Object _) {}));
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: uiArgs(context,'{a} day activity streak',[widget.streak]),
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: motion,
        builder: (context, _) {
          final v = MotionPrefs.reduced(context) ? 1.0 : motion.value;
          final count =
              (previous +
                      (widget.streak - previous) *
                          Curves.easeOutCubic.transform(v))
                  .round();
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Transform.rotate(
                angle: .22 * math.sin(v * math.pi * 4) * (1 - v),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  size: 18,
                  color: PxTokens.sun,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  uiArgs(context,'{a} day activity streak',[count]),
                  style: PxText.label.copyWith(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _Enter extends StatelessWidget {
  final int index;
  final Widget child;
  const _Enter({required this.index, required this.child});
  @override
  Widget build(BuildContext context) =>
      StaggeredArrival(index: index, child: child);
}

class _GoalHero extends StatelessWidget {
  final Topic? topic;
  final bool continuing;
  const _GoalHero({required this.topic, required this.continuing});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressStore>();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PxTokens.deepOcean,
        borderRadius: BorderRadius.circular(PxTokens.lg),
        border: Border.all(color: Colors.white.withValues(alpha: .22)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PxTokens.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (topic != null) ...[
              UiText('Up next', style: PxText.label.copyWith(color: Colors.white)),
              const SizedBox(height: PxTokens.s8),
              LayoutBuilder(builder: (context, c) {
                final stacked = c.maxWidth < 250 || MediaQuery.textScalerOf(context).scale(16) > 25;
                final art = ClipRRect(
                  borderRadius: BorderRadius.circular(PxTokens.sm),
                  child: AspectRatio(aspectRatio: stacked ? 2 : 1.15, child: TopicCover(topic: topic!)),
                );
                final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(topic!.title, style: PxText.titleM.copyWith(color: Colors.white)),
                    const SizedBox(height: PxTokens.s4),
                    Text(uiArgs(context,'{a} of {b} mastered',[p.topicStats(topic!).mastered,topic!.words.length]),
                      style: PxText.bodyM.copyWith(color: Colors.white)),
                    const SizedBox(height: PxTokens.s8),
                    PxProgressBar(value: p.topicFraction(topic!), color: PxTokens.mint,
                      trackColor: Colors.white.withValues(alpha: .30)),
                  ],
                );
                return stacked
                    ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [art,const SizedBox(height: 12),details])
                    : Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                        SizedBox(width: c.maxWidth * .42,child: art),
                        const SizedBox(width: 16), Expanded(child: details),
                      ]);
              }),
              const SizedBox(height: PxTokens.s12),
              PxButton(
                key: const ValueKey('home:resume'),
                color: PxTokens.mint,
                label: continuing ? 'Continue: ${topic!.title}' : 'Start learning',
                icon: Icons.play_arrow_rounded,
                onTap: () => openGuidedLesson(context, topic!),
              ),
              const SizedBox(height: PxTokens.s12),
              const Divider(color: Colors.white30, height: 1),
              const SizedBox(height: PxTokens.s12),
            ],
            const _DailyGoal(),
          ],
        ),
      ),
    );
  }
}

class _DailyGoal extends StatelessWidget {
  final int? practiceCount;
  const _DailyGoal({this.practiceCount});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressStore>();
    final achieved = practiceCount ?? p.todayXp;
    final goal = practiceCount == null ? p.dailyGoal : p.studyWordGoal;
    final fraction = (achieved / goal).clamp(0.0, 1.0).toDouble();
    final mood = achieved >= goal
        ? PipMood.cheer
        : achieved == 0
        ? PipMood.sleepy
        : PipMood.happy;
    return Row(children: [
      PxRing(
        key: const ValueKey('home:goal-ring'),
        value: fraction,size: 60,color: PxTokens.mint,
        trackColor: Colors.white.withValues(alpha: .68),
        child: Padding(padding: const EdgeInsets.all(8),child: FittedBox(
          fit: BoxFit.scaleDown,child: Text('${(fraction * 100).round()}%',
            style: PxText.titleL.copyWith(color: Colors.white)))),
      ),
      const SizedBox(width: PxTokens.s12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
        UiText('Daily goal',style: PxText.label.copyWith(color: Colors.white)),
        Text(practiceCount == null ? '$achieved / $goal XP' :
          '$achieved / ${uiArgs(context, '{a} words', [goal])}',
          style: PxText.bodyL.copyWith(color: Colors.white)),
      ])),
      if (MediaQuery.textScalerOf(context).scale(16) <= 25)
        PipMascot(mood: mood,size: 42),
    ]);
  }
}

class _ActivityTile extends StatelessWidget {
  final String title, value, subtitle;
  final String? detail;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool pulse, shine;
  const _ActivityTile({
    required this.title,
    required this.value,
    required this.subtitle,
    this.detail,
    required this.icon,
    required this.color,
    this.onTap,
    this.pulse = false,
    this.shine = false,
  });
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness, ink = PxTokens.ink(b);
    return PhaseBPeriodicMotion(
      enabled: pulse || shine,
      interval: Duration(seconds: shine ? 6 : 3),
      duration: Duration(milliseconds: shine ? 760 : 900),
      builder: (context, t, child) => Transform.scale(
        scale: pulse ? 1 + .018 * math.sin(math.pi * t) : 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(PxTokens.lg),
          child: Stack(
            children: [
              child!,
              if (shine && t > 0 && t < 1)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      key: const ValueKey('home:challenge-shine'),
                      painter: _ChallengeShine(t),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      child: PxTile(
        semanticLabel: '$title, $value, $subtitle${detail == null ? '' : ', $detail'}',
        onTap: onTap,
        gradient: LinearGradient(
          colors: [
            Color.alphaBlend(color.withValues(alpha: .16), PxTokens.surface(b)),
            PxTokens.tonal(b),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                  child: Icon(icon, size: 24, color: PxTokens.inkLight),
                ),
                const SizedBox(width: PxTokens.s8),
                Expanded(
                  child: Text(
                    value,
                    style: PxText.numeral.copyWith(color: ink),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PxTokens.s12),
            UiText(title, style: PxText.titleM.copyWith(color: ink)),
            const SizedBox(height: PxTokens.s4),
            UiText(
              subtitle,
              style: PxText.bodyM.copyWith(color: PxTokens.secondary(b)),
            ),
            if (detail != null) ...[
              const SizedBox(height: PxTokens.s4),
              Text(detail!, style: PxText.label.copyWith(color: PxTokens.secondary(b))),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChallengeShine extends CustomPainter {
  final double t;
  const _ChallengeShine(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final x = (size.width + size.height) * t - size.height;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: .28),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(x - 30, 0, 60, size.height));
    canvas.save();
    canvas.skew(-.25, 0);
    canvas.drawRect(Rect.fromLTWH(x - 30, 0, 60, size.height), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChallengeShine oldDelegate) =>
      oldDelegate.t != t;
}

class _DailyWord extends StatelessWidget {
  final Word word;
  final Topic topic;
  const _DailyWord({required this.word, required this.topic});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressStore>(),
        b = Theme.of(context).brightness,
        ink = PxTokens.ink(b);
    final glossary = context.watch<GeneratedWordImages?>()?.glossary;
    final direction = draftCourseDirection(p.studyCourse);
    final prompt = glossary != null && context.watch<Reviewed2DTransition?>() == null
        ? StudyProductionCatalog.build([word], glossary, direction, tiles:false).firstOrNull
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiText('Word of the day', style: PxText.titleM.copyWith(color: ink)),
        const SizedBox(height: PxTokens.s12),
        InkWell(
          borderRadius: BorderRadius.circular(PxTokens.md),
          onTap: () => openTopic(context, topic, word: word),
          child: PictureCrop(
            topic: topic,
            word: word,
            aspect: 16 / 9,
            ring: true,

          ),
        ),
        const SizedBox(height: PxTokens.s8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => openTopic(context, topic, word: word),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: PxTokens.s8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        prompt?.target ?? word.display,
                        locale: prompt == null ? null : Locale(direction.target!),
                        style: PxText.titleL.copyWith(color: ink),
                      ),
                      if (prompt != null) Text(
                        prompt.source,
                        locale: Locale(direction.source),
                        style: PxText.titleM.copyWith(color: PxTokens.accent(b)),
                      ),
                      Text(
                        topic.title +
                            ((context.watch<Reviewed2DTransition?>()?.wordImage(word.id) != null || context.watch<GeneratedWordImages?>()?.contains(word.id)==true) ? '' : ' · ${uiText(context,'Audio and text')}'),
                        style: PxText.bodyM.copyWith(
                          color: PxTokens.secondary(b),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton.filled(
              tooltip: uiText(context,'Hear word of the day'),
              icon: const Icon(Icons.volume_up_rounded),
              onPressed: () async {
                final speaker = context.read<Speaker>();
                if (prompt != null) {
                  final ok = await playStudyTarget(speaker, prompt, direction);
                  if (!ok && context.mounted) {
                    PxToast.show(context, AppLocalizations.of(context).voiceUnavailable);
                  }
                  return;
                }
                p.markSeen(word);
                await speaker.say(word.speech);
                if (context.mounted && !speaker.available) {
                  PxToast.show(context, 'English voice unavailable.');
                }
              },
            ),
            IconButton(
              tooltip: uiText(context,p.isStarred(word.id) ? 'Remove saved word' : 'Save word'),
              icon: Icon(
                p.isStarred(word.id)
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
              ),
              onPressed: () => p.toggleStar(word),
            ),
          ],
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  final DateTime now;
  const _WeekStrip({required this.now});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressStore>(),
        b = Theme.of(context).brightness,
        ink = PxTokens.ink(b);
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    final history = watchStudyHistory(context);
    final local = MaterialLocalizations.of(context);
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final d = DateTime(monday.year, monday.month, monday.day + i),
                    key = dayKey(d);
                final practiced = history?.countOn(key);
                final active = practiced == null ? p.isActivityDay(key) : practiced > 0,
                    today = key == dayKey(now);
                return Semantics(
                  key: ValueKey('week-day:$key'),
                  label: practiced == null
                      ? '$key: ${active ? 'active' : 'not active'}${today ? ', today' : ''}'
                      : '${local.formatFullDate(d)} · ${uiArgs(context, '{a} words practised', [local.formatDecimal(practiced)])}',
                  child: ExcludeSemantics(
                    child: Column(
                      children: [
                        Text(
                          history == null ? names[i] : local.narrowWeekdays[d.weekday % 7],
                          style: PxText.label.copyWith(color: ink),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: active ? PxTokens.sun : PxTokens.surface(b),
                            border: Border.all(
                              color: today ? ink : PxTokens.outline(b),
                              width: today ? 2 : 1,
                            ),
                          ),
                          child: active
                              ? const Icon(
                                  Icons.local_fire_department_rounded,
                                  color: PxTokens.inkLight,
                                  size: 16,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _UnitCard extends StatelessWidget {
  final Unit unit;
  const _UnitCard({required this.unit});
  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repository>(), p = context.watch<ProgressStore>();
    final history = watchStudyHistory(context);
    final fraction = history == null
        ? p.unitFraction(repo, unit)
        : StudyCoverage(history, repo.topicsOf(unit).expand((t) => t.words)).fraction;
    final color = Color.lerp(unit.color, Colors.white, .74)!;
    return SizedBox(
      width: 140,
      child: InkWell(
        borderRadius: BorderRadius.circular(PxTokens.md),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => UnitScreen(unit: unit)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 68,
              width: 140,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, Color.lerp(unit.color, Colors.white, .48)!],
                ),
                borderRadius: BorderRadius.circular(PxTokens.md),
              ),
              child: PhaseBScrollParallax(
                distance: 8,
                child: Text(
                  unit.emoji,
                  style: const TextStyle(fontSize: 34),
                  textScaler: TextScaler.noScaling,
                ),
              ),
            ),
            const SizedBox(height: PxTokens.s8),
            Text(
              unit.title,
              style: PxText.bodyM.copyWith(
                color: PxTokens.ink(Theme.of(context).brightness),
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: PxTokens.s8),
            PxProgressBar(value: fraction),
          ],
        ),
      ),
    );
  }
}


