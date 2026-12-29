import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../data/database.dart';
import '../guided/guided_screen.dart';
import 'course_engine.dart';
import 'course_progress.dart';

String reviewedUnitsTitle(BuildContext context) =>
    switch (Localizations.localeOf(context).languageCode) {
      'bn' => 'বিভাগ ও বিষয়',
      'es' => 'Unidades y temas',
      _ => 'Units and topics',
    };

/// A signed taxonomy is navigation, not a new course or a new source of
/// approved vocabulary. Root categories and leaf topics use exact senses.
class CourseUnitBrowseScreen extends StatefulWidget {
  final MultilingualEngine engine;
  final V3Database database;
  final String profileId, courseId;
  final Future<void> Function(BuildContext, String) onOpenCategory;
  final CourseUnit? unit;
  const CourseUnitBrowseScreen({
    super.key,
    required this.engine,
    required this.database,
    required this.profileId,
    required this.courseId,
    required this.onOpenCategory,
    this.unit,
  });
  @override
  State<CourseUnitBrowseScreen> createState() => _CourseUnitBrowseState();
}

class _CourseUnitBrowseState extends State<CourseUnitBrowseScreen> {
  late Future<CourseProgressSummary> _load = _read();
  bool _opening = false;
  Future<CourseProgressSummary> _read() async =>
      CourseProgressSummary.calculate(
        widget.engine,
        widget.courseId,
        progress: await widget.database.courseProgress(
          widget.profileId,
          widget.courseId,
        ),
        exposures: await widget.database.guidedExposures(
          widget.profileId,
          widget.courseId,
        ),
        saved: const {},
        now: DateTime.now().millisecondsSinceEpoch,
      );
  Future<void> _open({CourseUnit? unit, String? category}) async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      if (unit != null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CourseUnitBrowseScreen(
              engine: widget.engine,
              database: widget.database,
              profileId: widget.profileId,
              courseId: widget.courseId,
              onOpenCategory: widget.onOpenCategory,
              unit: unit,
            ),
          ),
        );
      } else {
        await widget.onOpenCategory(context, category!);
      }
    } finally {
      if (mounted) {
        setState(() {
          _opening = false;
          _load = _read();
        });
      }
    }
  }

  Widget _tile(
    CourseProgressSummary summary, {
    required String key,
    required String title,
    required Set<String> senses,
    required VoidCallback onTap,
  }) {
    final l = AppLocalizations.of(context),
        pictures = widget.engine.pictures[widget.courseId] ?? const {};
    final picture = senses
        .map((id) => pictures[id])
        .whereType<CoursePicture>()
        .firstOrNull;
    final learned = senses
        .where(
          (id) => summary
              .statusFor(id)
              .values
              .any((s) => s != ReviewedSkillStatus.notLearned),
        )
        .length;
    final mastered = senses
        .where(
          (id) =>
              summary.statusFor(id).isNotEmpty &&
              summary
                  .statusFor(id)
                  .values
                  .every((s) => s == ReviewedSkillStatus.mastered),
        )
        .length;
    final pages = widget.engine
        .studyScenes(widget.courseId)
        .where(
          (scene) => scene.scene.regions.any((r) => senses.contains(r.senseId)),
        )
        .length;
    return Card(
      child: ListTile(
        key: ValueKey(key),
        leading: picture == null
            ? const Icon(Icons.auto_stories_outlined)
            : SizedBox.square(
                dimension: 56,
                child: VerifiedCoursePicture(
                  picture: picture,
                  height: 56,
                  cacheWidth: 160,
                  onReady: (_) {},
                ),
              ),
        title: Text(title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l.ui142}: ${senses.length} · ${l.courseLearned}: $learned'),
            Text(
              '${l.courseMastered}: $mastered/${senses.length} · ${l.starterScenes}: $pages',
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: senses.isEmpty ? 0 : mastered / senses.length,
              semanticsLabel: l.courseMastered,
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: _opening ? null : onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), unit = widget.unit;
    return Scaffold(
      appBar: AppBar(
        title: unit == null
            ? Text(reviewedUnitsTitle(context))
            : Text(uiText(context, unit.titleKey)),
      ),
      body: SafeArea(
        child: FutureBuilder<CourseProgressSummary>(
          future: _load,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: TextButton(
                  onPressed: () => setState(() => _load = _read()),
                  child: Text(l.retry),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snapshot.data!,
                units = widget.engine.units(widget.courseId);
            final topics = unit == null
                ? const <CourseTopic>[]
                : widget.engine.topics(widget.courseId, unit.id);
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (unit == null)
                  for (final item in units)
                    _tile(
                      data,
                      key: 'reviewed-browse-unit:${item.id}',
                      title: uiText(context, item.titleKey),
                      senses: item.senseIds,
                      onTap: () => _open(unit: item),
                    )
                else ...[
                  _tile(
                    data,
                    key: 'reviewed-browse-all:${unit.id}',
                    title: l.ui142,
                    senses: unit.senseIds,
                    onTap: () => _open(category: unit.id),
                  ),
                  for (final topic in topics.where(
                    (topic) => topic.id != unit.id,
                  ))
                    _tile(
                      data,
                      key: 'reviewed-browse-topic:${topic.id}',
                      title: uiText(context, topic.titleKey),
                      senses: topic.senseIds,
                      onTap: () => _open(category: topic.id),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
