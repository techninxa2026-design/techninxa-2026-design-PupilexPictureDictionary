import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'course_unit_browse.dart';
import '../data/database.dart';
import '../guided/guided_screen.dart';
import 'course_engine.dart';
import 'course_progress.dart';

String reviewedLessonsTitle(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'bn' => 'পাঠসমূহ',
      'es' => 'Lecciones',
      _ => 'Lessons',
    };

typedef ReviewedLessonOverview = ({
  CourseLesson lesson,
  int words,
  int studied,
  int mastered,
  int pages,
  CoursePicture? picture,
});

/// The signed course curriculum supplies the lesson order and objectives.
/// No inherited taxonomy is invented or assumed to be cleared.
class CourseLessonListScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final String profileId, courseId;
  final Future<void> Function(BuildContext, CourseLesson) onOpenLesson;
  final Future<void> Function(BuildContext, String)? onOpenCategory;
  const CourseLessonListScreen({
    super.key,
    required this.engine,
    required this.database,
    required this.profileId,
    required this.courseId,
    required this.onOpenLesson,
    this.onOpenCategory,
  });

  @override
  State<CourseLessonListScreen> createState() => _CourseLessonListState();
}

class _CourseLessonListState extends State<CourseLessonListScreen> {
  late Future<List<ReviewedLessonOverview>> _load = _read();
  bool _opening = false;

  Future<List<ReviewedLessonOverview>> _read() async {
    final engine = widget.engine,
        course = widget.courseId,
        db = widget.database,
        profile = widget.profileId;
    final progress = await db.courseProgress(profile, course);
    final exposures = await db.guidedExposures(profile, course);
    final studied = {
      ...exposures,
      for (final row in progress)
        if ((row['seen'] as int) > 0) row['sense_id'] as String,
    };
    final mastery = CourseProgressSummary.calculate(
      engine,
      course,
      progress: progress,
      exposures: exposures,
      saved: const {},
      now: DateTime.now().millisecondsSinceEpoch,
    );
    final available = {for (final word in engine.words(course)) word.senseId};
    final pictures = engine.pictures[course] ?? const {};
    final scenes = engine.studyScenes(course);
    return [
      for (final lesson in engine.lessons[course] ?? const <CourseLesson>[])
        (() {
          final ids = lesson.senseIds.where(available.contains).toSet();
          final mastered = ids.where((id) {
            final skills = mastery.statusFor(id);
            return skills.isNotEmpty &&
                skills.values.every((s) => s == ReviewedSkillStatus.mastered);
          }).length;
          final picture = ids
              .map((id) => pictures[id])
              .whereType<CoursePicture>()
              .firstOrNull;
          return (
            lesson: lesson,
            words: ids.length,
            studied: ids.where(studied.contains).length,
            mastered: mastered,
            pages: scenes
                .where(
                  (scene) =>
                      scene.scene.regions.any((r) => ids.contains(r.senseId)),
                )
                .length,
            picture: picture,
          );
        })(),
    ];
  }

  Future<void> _open(CourseLesson lesson) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await widget.onOpenLesson(context, lesson);
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
          _load = _read();
        });
      }
    }
  }

  Future<void> _browseUnits() async {
    if (_opening || widget.onOpenCategory == null) return;
    setState(() => _opening = true);
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseUnitBrowseScreen(
            engine: widget.engine,
            database: widget.database,
            profileId: widget.profileId,
            courseId: widget.courseId,
            onOpenCategory: widget.onOpenCategory!,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
          _load = _read();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(reviewedLessonsTitle(context))),
      body: SafeArea(
        child: FutureBuilder(
          future: _load,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(() => _load = _read()),
                  child: Text(l.retry),
                ),
              );
            }
            final lessons = snapshot.data!;
            final browse =
                widget.onOpenCategory != null &&
                widget.engine.units(widget.courseId).isNotEmpty;
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: lessons.length + (browse ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (browse && i == 0) {
                  return Card(
                    child: ListTile(
                      key: const ValueKey('reviewed-browse-units'),
                      leading: const Icon(Icons.grid_view_rounded),
                      title: Text(reviewedUnitsTitle(context)),
                      subtitle: Text(
                        '${widget.engine.units(widget.courseId).length}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _opening ? null : _browseUnits,
                    ),
                  );
                }
                final data = lessons[i - (browse ? 1 : 0)],
                    picture = data.picture;
                return Card(
                  child: ListTile(
                    key: ValueKey('reviewed-lesson:${data.lesson.id}'),
                    leading: picture == null
                        ? const Icon(Icons.auto_stories_outlined)
                        : SizedBox(
                            width: 58,
                            height: 58,
                            child: VerifiedCoursePicture(
                              picture: picture,
                              onReady: (_) {},
                              height: 58,
                              cacheWidth: 160,
                            ),
                          ),
                    title: Text(data.lesson.objectives.first),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l.ui142}: ${data.words} · ${l.courseExposed}: ${data.studied}',
                        ),
                        Text(
                          '${l.courseMastered}: ${data.mastered}/${data.words}',
                        ),
                        Text('${l.starterScenes}: ${data.pages}'),
                        if (data.words > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: LinearProgressIndicator(
                              value: data.mastered / data.words,
                              semanticsLabel: l.courseMastered,
                            ),
                          ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _opening ? null : () => _open(data.lesson),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
