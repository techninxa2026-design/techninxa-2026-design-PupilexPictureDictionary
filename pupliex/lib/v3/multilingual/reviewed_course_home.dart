import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../widgets/ui_emoji.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../widgets/pip_mascot.dart';
import '../data/models.dart';
import 'course_engine.dart';
import 'course_rewards.dart';
import 'course_progress.dart';
import 'course_rewards_widgets.dart';
import 'course_daily_word.dart';
import 'course_lesson_list.dart';

/// Reviewed home uses only the currently verified course inventory. Counts
/// never include candidate or missing dictionary pages.
class ReviewedCourseHome extends StatefulWidget {
  final MultilingualEngine engine;
  final String Function(String) languageName;
  final Future<void> Function(Course) onWords, onBrowse, onGuided, onProgress;
  final Future<void> Function(Course)? onSettings;
  final Future<void> Function(Course)? onLessons;
  final Future<CourseRewards> Function(Course)? onLoadRewards;
  final Future<ReviewedHomeReview> Function(Course)? onLoadReview;
  final Future<void> Function(Course)? onReview, onResume;
  final Future<void> Function(Course, CourseWord)? onDailyWord;
  final Future<void> Function(Course, DateTime)? onDailyChallenge;
  const ReviewedCourseHome({
    super.key,
    required this.engine,
    required this.languageName,
    required this.onWords,
    required this.onBrowse,
    required this.onGuided,
    required this.onProgress,
    this.onSettings,
    this.onLessons,
    this.onLoadRewards,
    this.onLoadReview,
    this.onReview,
    this.onResume,
    this.onDailyWord,
    this.onDailyChallenge,
  });
  @override
  State<ReviewedCourseHome> createState() => _ReviewedCourseHomeState();
}

class _ReviewedCourseHomeState extends State<ReviewedCourseHome>
    with WidgetsBindingObserver {
  static const _preference = 'pupilex-reviewed-direction';
  String? _selected;
  bool _touched = false, _opening = false;
  Future<CourseRewards>? _rewardLoad;
  Future<ReviewedHomeReview>? _reviewLoad;
  DateTime _now = DateTime.now();
  Timer? _dayTimer;
  bool get _hasDaily =>
      widget.onDailyWord != null || widget.onDailyChallenge != null;

  void _scheduleDayTick() {
    _dayTimer?.cancel();
    if (!_hasDaily) return;
    final now = DateTime.now(),
        next = DateTime(now.year, now.month, now.day + 1);
    _dayTimer = Timer(next.difference(now), () {
      if (!mounted) return;
      setState(() {
        _now = DateTime.now();
        _refreshRewards();
      });
      _scheduleDayTick();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_hasDaily || !mounted) return;
    if (state == AppLifecycleState.resumed) {
      setState(() {
        _now = DateTime.now();
        _refreshRewards();
      });
      _scheduleDayTick();
    } else {
      _dayTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Course? get _currentCourse =>
      widget.engine.courses[_selected] ??
      widget.engine.courses['en-bn'] ??
      widget.engine.courses.values.firstOrNull;

  void _refreshRewards() {
    final selected = _currentCourse;
    _rewardLoad = selected == null
        ? null
        : widget.onLoadRewards?.call(selected);
    _reviewLoad = selected == null ? null : widget.onLoadReview?.call(selected);
  }

  @override
  void initState() {
    super.initState();
    _refreshRewards();
    if (_hasDaily) {
      WidgetsBinding.instance.addObserver(this);
      _scheduleDayTick();
    }
    unawaited(_restore());
  }

  Future<void> _restore() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getString(
        _preference,
      );
      if (mounted && !_touched && widget.engine.courses.containsKey(saved)) {
        setState(() {
          _selected = saved;
          _refreshRewards();
        });
      }
    } catch (_) {}
  }

  Future<void> _remember(String courseId) async {
    try {
      await (await SharedPreferences.getInstance()).setString(
        _preference,
        courseId,
      );
    } catch (_) {}
  }

  void _choose(String courseId) {
    if (_opening) return;
    setState(() {
      _selected = courseId;
      _touched = true;
      _refreshRewards();
    });
    unawaited(_remember(courseId));
  }

  Future<void> _launch(
    Course course,
    Future<void> Function(Course) action,
  ) async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _touched = true;
      _selected = course.id;
    });
    unawaited(_remember(course.id));
    try {
      await action(course);
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
          _now = DateTime.now();
          _refreshRewards();
        });
      }
    }
  }

  Widget _direction(Course course, {TextStyle? style}) {
    final font = (style ?? const TextStyle()).copyWith(
      fontFamilyFallback: const ['Noto Sans Bengali', 'Roboto'],
    );
    return Wrap(
      spacing: 6,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          widget.languageName(course.sourceLocale),
          style: font,
          locale: Locale(course.sourceLocale.split('-').first),
        ),
        Icon(Icons.arrow_forward_rounded, size: 18, color: style?.color),
        Text(
          widget.languageName(course.targetLocale),
          style: font,
          locale: Locale(course.targetLocale.split('-').first),
        ),
      ],
    );
  }

  String _headline(BuildContext context) =>
      switch (Localizations.localeOf(context).languageCode) {
        'bn' => 'ছবির অভিধান',
        'es' => 'Diccionario visual',
        _ => 'Picture dictionary',
      };
  String _tagline(BuildContext context) =>
      switch (Localizations.localeOf(context).languageCode) {
        'bn' => 'ছবির সঙ্গে নতুন ভাষা শিখুন।',
        'es' => 'Aprende un idioma, una imagen a la vez.',
        _ => 'Learn a language, one picture at a time.',
      };
  String _pageCount(BuildContext context, int n) =>
      switch (Localizations.localeOf(context).languageCode) {
        'bn' => 'পৃষ্ঠা: $n',
        'es' => 'Páginas: $n',
        _ => 'Pages: $n',
      };
  Widget _stat(String text, IconData icon, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 6),
      Flexible(
        child: Text(text, style: TextStyle(color: color)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context),
        theme = Theme.of(context),
        scheme = theme.colorScheme;
    final profile = context.watch<ProgressStore?>();
    final courses = widget.engine.courses;
    if (courses.isEmpty) return Text(l.noCourses);
    final course =
        courses[_selected] ?? courses['en-bn'] ?? courses.values.first;
    final words = widget.engine.words(course.id).length,
        pages = widget.engine.studyScenes(course.id).length;
    final browse = pages > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 8, 2, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (profile != null && profile.name.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      UiEmoji(profile.avatar, size: 28),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          switch (Localizations.localeOf(context)
                              .languageCode) {
                            'bn' => 'হ্যালো, ${profile.name}',
                            'es' => 'Hola, ${profile.name}',
                            _ => 'Hi, ${profile.name}',
                          },
                          key: const ValueKey('reviewed-home-greeting'),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                _headline(context),
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(_tagline(context), style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
        Card(
          key: ValueKey('reviewed-home-selected:${course.id}'),
          color: scheme.primaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const PipMascot(
                        mood: PipMood.happy,
                        size: 48,
                        animate: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.courseTitle,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                          _direction(
                            course,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.onSettings != null)
                      IconButton(
                        key: const ValueKey('reviewed-home-settings'),
                        tooltip: uiText(context, 'Settings'),
                        icon: const Icon(Icons.settings_outlined),
                        onPressed: _opening
                            ? null
                            : () => _launch(course, widget.onSettings!),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 18,
                  runSpacing: 8,
                  children: [
                    _stat(
                      '${l.ui142}: $words',
                      Icons.library_books_outlined,
                      scheme.onPrimaryContainer,
                    ),
                    _stat(
                      _pageCount(context, pages),
                      Icons.image_outlined,
                      scheme.onPrimaryContainer,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (browse)
                  FilledButton.icon(
                    key: const ValueKey('reviewed-home-browse'),
                    onPressed: _opening
                        ? null
                        : () => _launch(course, widget.onBrowse),
                    icon: const Icon(Icons.collections_outlined),
                    label: Text(l.starterScenes),
                  ),
                OutlinedButton.icon(
                  key: const ValueKey('reviewed-home-words'),
                  onPressed: _opening
                      ? null
                      : () => _launch(course, widget.onWords),
                  icon: const Icon(Icons.menu_book),
                  label: const UiText('Words'),
                ),
                if (widget.onLessons != null)
                  OutlinedButton.icon(
                    key: const ValueKey('reviewed-home-lessons'),
                    icon: const Icon(Icons.view_list_outlined),
                    label: Text(reviewedLessonsTitle(context)),
                    onPressed: _opening
                        ? null
                        : () => _launch(course, widget.onLessons!),
                  ),
                OutlinedButton.icon(
                  key: const ValueKey('reviewed-home-practice'),
                  onPressed: _opening
                      ? null
                      : () => _launch(course, widget.onGuided),
                  icon: const Icon(Icons.school_outlined),
                  label: Text(l.practice),
                ),
                TextButton.icon(
                  key: const ValueKey('reviewed-home-progress'),
                  onPressed: _opening
                      ? null
                      : () => _launch(course, widget.onProgress),
                  icon: const Icon(Icons.insights_outlined),
                  label: Text(l.courseProgress),
                ),
              ],
            ),
          ),
        ),
        if (_rewardLoad != null) ...[
          const SizedBox(height: 12),
          FutureBuilder(
            future: _rewardLoad,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return TextButton(
                  onPressed: () => setState(_refreshRewards),
                  child: Text(l.retry),
                );
              }
              return CourseRewardsCard(rewards: snapshot.data!, compact: true);
            },
          ),
        ],
        if (_reviewLoad != null) ...[
          const SizedBox(height: 12),
          FutureBuilder(
            future: _reviewLoad,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return TextButton(
                  onPressed: () => setState(_refreshRewards),
                  child: Text(l.retry),
                );
              }
              final data = snapshot.data!;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${l.courseDue}: ${data.dueSkills} · ${l.ui142}: ${data.dueWords}',
                        key: const ValueKey('reviewed-home-due-count'),
                        style: theme.textTheme.titleMedium,
                      ),
                      if (data.blockedDue > 0)
                        Text('${l.courseBlockedDue}: ${data.blockedDue}'),
                      if (widget.onReview != null)
                        OutlinedButton.icon(
                          key: const ValueKey('reviewed-home-review'),
                          icon: const Icon(Icons.replay),
                          label: Text(l.courseDue),
                          onPressed: _opening || data.dueWords == 0
                              ? null
                              : () => _launch(course, widget.onReview!),
                        ),
                      if (data.resumable && widget.onResume != null)
                        FilledButton.icon(
                          key: const ValueKey('reviewed-home-resume'),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(l.guidedResume),
                          onPressed: _opening
                              ? null
                              : () => _launch(course, widget.onResume!),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
        if (widget.onDailyWord != null) ...[
          const SizedBox(height: 12),
          CourseDailyWordCard(
            key: ValueKey((course.id, _now.year, _now.month, _now.day)),
            engine: widget.engine,
            courseId: course.id,
            now: _now,
            onOpenWord: (_, word) =>
                _launch(course, (c) => widget.onDailyWord!(c, word)),
          ),
        ],
        if (widget.onDailyChallenge != null) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const ValueKey('reviewed-home-daily-challenge'),
            icon: const Icon(Icons.event_available_outlined),
            label: const UiText('Daily challenge'),
            onPressed: _opening
                ? null
                : () =>
                      _launch(course, (c) => widget.onDailyChallenge!(c, _now)),
          ),
        ],
        const SizedBox(height: 20),
        Text(l.courseTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final available in courses.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              key: ValueKey('reviewed-home-course:${available.id}'),
              child: ListTile(
                selected: available.id == course.id,
                selectedTileColor: scheme.primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                leading: Icon(
                  available.id == course.id
                      ? Icons.check_circle
                      : Icons.language_outlined,
                ),
                title: _direction(available),
                subtitle: Text(
                  '${l.ui142}: ${widget.engine.words(available.id).length} · ${_pageCount(context, widget.engine.studyScenes(available.id).length)}',
                ),
                trailing: available.id == course.id
                    ? null
                    : const Icon(Icons.chevron_right),
                onTap: _opening ? null : () => _choose(available.id),
              ),
            ),
          ),
      ],
    );
  }
}
