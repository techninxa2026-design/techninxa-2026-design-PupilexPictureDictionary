import '../v3/preview/study_coverage.dart';
import '../l10n/ui_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/cover_art.dart';
import '../widgets/pip_mascot.dart';
import '../widgets/px_progress.dart';
import '../widgets/phase_b_motion.dart';
import '../v3/transition/reviewed_bindings.dart';
import 'topic_screen.dart';

/// All topics remain open. The path highlights a recommendation, not a gate.
class UnitScreen extends StatefulWidget {
  final Unit unit;
  const UnitScreen({super.key, required this.unit});
  @override
  State<UnitScreen> createState() => _UnitScreenState();
}

class _UnitScreenState extends State<UnitScreen> {
  bool path = true;
  @override
  Widget build(BuildContext context) {
    final unit = widget.unit,
        repo = context.read<Repository>(),
        p = context.watch<ProgressStore>();
    final topics = repo.topicsOf(unit);
    final history = watchStudyHistory(context);
    final coverage = history == null
        ? null : StudyCoverage(history, topics.expand((t) => t.words));
    final fraction = coverage?.fraction ?? p.unitFraction(repo, unit);
    final b = Theme.of(context).brightness,
        ink = PxTokens.ink(b),
        surface = PxTokens.surface(b);
    final bg = Color.lerp(unit.color, PxTokens.indigoDeep, .58)!;
    final fg = PxTokens.readableOn(bg);
    final done = topics
        .where(
          (t) =>
              t.words.isNotEmpty && p.topicStats(t).mastered == t.words.length,
        )
        .length;
    final next = topics.indexWhere(
      (t) => t.words.isNotEmpty && (history == null
          ? p.topicStats(t).mastered < t.words.length
          : t.words.any((w) => !history.practiced(w.id))),
    );
    return Scaffold(
      backgroundColor: surface,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: PxTokens.column),
            child: CustomScrollView(
              key: PageStorageKey('unit:${unit.id}'),
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: bg,
                  foregroundColor: fg,
                  surfaceTintColor: Colors.transparent,
                  title: Text(
                    unit.title,
                    style: PxText.titleM.copyWith(color: fg),
                  ),
                  actions: [
                    IconButton(
                      tooltip: path
                          ? 'Switch to list'
                          : 'Switch to learning path',
                      onPressed: () => setState(() => path = !path),
                      icon: Icon(
                        path ? Icons.view_list_rounded : Icons.route_rounded,
                      ),
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [bg, Color.lerp(bg, PxTokens.indigoDeep, .35)!],
                      ),
                    ),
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
                                      unit.emoji,
                                      style: const TextStyle(fontSize: 48),
                                      textScaler: TextScaler.noScaling,
                                    ),
                                    const SizedBox(height: PxTokens.s8),
                                    Text(
                                      unit.title,
                                      style: PxText.display.copyWith(color: fg),
                                    ),
                                    const SizedBox(height: PxTokens.s8),
                                    Text(
                                      coverage?.label(context) ?? uiArgs(context,'{a} of {b} topics mastered',[done,topics.length]),
                                      style: PxText.bodyM.copyWith(color: fg),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: PxTokens.s16),
                              PxRing(
                                value: fraction,
                                size: 88,
                                color: PxTokens.mint,
                                trackColor: fg.withValues(alpha: .68),
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: FittedBox(
                                    child: Text(
                                      '${(fraction * 100).round()}%',
                                      style: PxText.titleM.copyWith(color: fg),
                                    ),
                                  ),
                                ),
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
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s20,
                      0,
                      PxTokens.s20,
                      PxTokens.s12,
                    ),
                    child: Text(
                      path ? 'Your learning path' : 'All topics',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    PxTokens.s20,
                    0,
                    PxTokens.s20,
                    28,
                  ),
                  sliver: SliverList.builder(
                    itemCount: topics.length,
                    itemBuilder: (context, i) => path
                        ? _PathTopic(
                            topic: topics[i],
                            index: i,
                            last: i == topics.length - 1,
                            recommended: i == next,
                          )
                        : TopicTile(topic: topics[i]),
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

class _PathTopic extends StatelessWidget {
  final Topic topic;
  final int index;
  final bool last, recommended;
  const _PathTopic({
    required this.topic,
    required this.index,
    required this.last,
    required this.recommended,
  });
  @override
  Widget build(BuildContext context) {
    final history = watchStudyHistory(context);
    final coverage = history == null ? null : StudyCoverage(history, topic.words);
    final p = context.watch<ProgressStore>(),
        stats = p.topicStats(topic),
        fraction = coverage?.fraction ?? p.topicFraction(topic);
    final b = Theme.of(context).brightness,
        ink = PxTokens.ink(b),
        complete = coverage?.complete ?? (stats.total > 0 && stats.mastered == stats.total);
    final left = index.isEven,
        average = stats.total == 0
            ? 0
            : (topic.words.fold<int>(0, (n, w) => n + p.boxOf(w.id)) /
                      stats.total)
                  .floor();
    final node = Semantics(
      button: true,
      label: uiArgs(context,'{a}, {b} percent progress',[topic.title,(fraction*100).round()]),
      child: InkWell(
        key: ValueKey('path:${topic.id}'),
        customBorder: const CircleBorder(),
        onTap: () => openTopic(context, topic),
        child: SizedBox.square(
          dimension: 88,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PxRing(
                value: fraction,
                size: 88,
                color: complete ? PxTokens.correct : PxTokens.indigo,
              ),
              ClipOval(
                child: SizedBox.square(
                  dimension: 66,
                  child: TopicCover(topic: topic),
                ),
              ),
              if (complete)
                const Positioned(
                  right: 0,
                  bottom: 0,
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: PxTokens.correct,
                    child: Icon(
                      Icons.check_rounded,
                      color: PxTokens.inkLight,
                      size: 18,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final info = Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(PxTokens.md),
        onTap: () => openTopic(context, topic),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: PxTokens.s12,
            horizontal: 10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: left
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.end,
            children: [
              if (recommended)
                Row(
                  mainAxisAlignment: left
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.end,
                  children: [
                    const PipMascot(
                      size: 26,
                      mood: PipMood.happy,
                      animate: false,
                    ),
                    Flexible(
                      child: UiText(
                        'Up next',
                        style: PxText.label.copyWith(color: ink),
                      ),
                    ),
                  ],
                ),
              Text(
                topic.title,
                textAlign: left ? TextAlign.start : TextAlign.end,
                style: PxText.titleM.copyWith(color: ink),
              ),
              Text(
                coverage?.label(context) ?? (stats.total == 0
                    ? uiText(context, 'Reference topic')
                    : '${stats.mastered}/${stats.total} words mastered · ${topic.pages.length} page${topic.pages.length == 1 ? '' : 's'}'),
                textAlign: left ? TextAlign.start : TextAlign.end,
                style: PxText.bodyM.copyWith(color: PxTokens.secondary(b)),
              ),
              if (coverage == null && stats.total > 0) ...[
                const SizedBox(height: 6),
                Semantics(
                  label: 'Average word mastery',
                  child: MasteryPips(box: average),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return CustomPaint(
      painter: _PathConnector(
        left: left,
        first: index == 0,
        last: last,
        color: PxTokens.outline(b),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            if (left) ...[
              _recommendedNode(node),
              const SizedBox(width: PxTokens.s12),
              info,
            ] else ...[
              info,
              const SizedBox(width: PxTokens.s12),
              _recommendedNode(node),
            ],
          ],
        ),
      ),
    );
  }

  Widget _recommendedNode(Widget node) => PhaseBPeriodicMotion(
    enabled: recommended,
    interval: const Duration(seconds: 3),
    duration: const Duration(milliseconds: 900),
    builder: (context, t, child) =>
        Transform.scale(scale: 1 + .04 * (1 - (2 * t - 1).abs()), child: child),
    child: node,
  );
}

class _PathConnector extends CustomPainter {
  final bool left, first, last;
  final Color color;
  const _PathConnector({
    required this.left,
    required this.first,
    required this.last,
    required this.color,
  });
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 100) return;
    final a = left ? 44.0 : size.width - 44, b = size.width - a;
    final p = Path();
    if (!first) {
      p.moveTo(a, 0);
      p.lineTo(a, size.height / 2);
    }
    if (!last) {
      p.moveTo(a, size.height / 2);
      p.cubicTo(a, size.height * .88, b, size.height * .74, b, size.height);
    }
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PathConnector old) =>
      old.left != left ||
      old.first != first ||
      old.last != last ||
      old.color != color;
}

class TopicTile extends StatelessWidget {
  final Topic topic;
  const TopicTile({super.key, required this.topic});
  @override
  Widget build(BuildContext context) {
    final history = watchStudyHistory(context);
    final coverage = history == null ? null : StudyCoverage(history, topic.words);
    final p = context.watch<ProgressStore>(),
        stats = p.topicStats(topic),
        b = Theme.of(context).brightness;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(PxTokens.md),
        onTap: () => openTopic(context, topic),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: PxTokens.s12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(PxTokens.md),
                child: SizedBox(
                  width: 88,
                  height: 78,
                  child: TopicCover(topic: topic),
                ),
              ),
              const SizedBox(width: PxTokens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topic.title,
                      style: PxText.titleM.copyWith(color: PxTokens.ink(b)),
                    ),
                    Text(
                      coverage?.label(context) ?? (stats.total == 0
                          ? uiText(context, 'Reference topic')
                          : '${stats.total} words · ${topic.pages.length} page${topic.pages.length == 1 ? '' : 's'} · ${topic.words.where((w) => context.watch<Reviewed2DTransition?>()?.wordImage(w.id) != null).length} 2D pictures'),
                      style: PxText.bodyM.copyWith(
                        color: PxTokens.secondary(b),
                      ),
                    ),
                    if (stats.total > 0) ...[
                      const SizedBox(height: PxTokens.s8),
                      PxProgressBar(value: coverage?.fraction ?? p.topicFraction(topic)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: PxTokens.s8),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
