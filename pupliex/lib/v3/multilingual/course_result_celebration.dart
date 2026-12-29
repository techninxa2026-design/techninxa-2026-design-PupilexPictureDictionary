import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/progress_store.dart' show BadgeDef;
import '../../l10n/ui_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../theme/motion_prefs.dart';
import '../../widgets/ui_emoji.dart';
import '../data/database.dart';
import 'course_badges.dart';
import 'course_engine.dart';

/// Render immutable reviewed results; this widget never grants XP or unlocks a badge.
class CourseResultCelebration extends StatefulWidget {
  final int correct, attempted;
  final bool memoryCompleted, celebrate;
  final List<BadgeDef> newlyUnlocked;
  const CourseResultCelebration({
    super.key,
    required this.correct,
    required this.attempted,
    this.memoryCompleted = false,
    this.celebrate = true,
    this.newlyUnlocked = const [],
  });
  @override
  State<CourseResultCelebration> createState() =>
      _CourseResultCelebrationState();
}

class _CourseResultCelebrationState extends State<CourseResultCelebration>
    with WidgetsBindingObserver {
  final confetti = ConfettiController(
    duration: const Duration(milliseconds: 900),
  );
  bool played = false;
  int get stars {
    if (widget.memoryCompleted) return 3;
    if (widget.attempted <= 0) return 0;
    final accuracy = widget.correct / widget.attempted;
    return accuracy >= .9
        ? 3
        : accuracy >= .6
        ? 2
        : 1;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!played) {
      played = true;
      if (widget.celebrate && stars >= 2 && MotionPrefs.canRepeat(context)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && MotionPrefs.canRepeat(context)) confetti.play();
        });
      }
    }
    if (!MotionPrefs.canRepeat(context)) confetti.stop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) confetti.stop();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MotionPrefs.reduced(context), theme = Theme.of(context);
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Semantics(
              label: uiArgs(context, '{a} out of 3 stars', [stars]),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          key: ValueKey('reviewed-result-star:$i'),
                          size: 40,
                          color: i < stars
                              ? const Color(0xffd99c23)
                              : theme.colorScheme.outline,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!reduce && widget.celebrate)
              IgnorePointer(
                child: ConfettiWidget(
                  confettiController: confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  numberOfParticles: 10,
                  minBlastForce: 3,
                  maxBlastForce: 10,
                ),
              ),
          ],
        ),
        if (widget.newlyUnlocked.isNotEmpty) ...[
          const SizedBox(height: 12),
          UiText('New achievements', style: theme.textTheme.titleMedium),
          for (final badge in widget.newlyUnlocked)
            Card(
              child: ListTile(
                key: ValueKey('reviewed-result-badge:${badge.id}'),
                leading: UiEmoji(badge.emoji, size: 36),
                title: UiText(badge.title),
                subtitle: UiText(badge.desc),
              ),
            ),
        ],
      ],
    );
  }
}

/// Read the real retry history first, then atomically evaluate earned badges.
final class CourseRoundDetails {
  final int recovered;
  final List<BadgeDef> newlyUnlocked;
  const CourseRoundDetails(this.recovered, this.newlyUnlocked);

  static Future<CourseRoundDetails> load(
    V3Database db,
    MultilingualEngine engine,
    String profile,
    String course,
    String session, {
    required DateTime now,
  }) async {
    final recovered = await db.reviewedRoundRecovered(profile, course, session);
    final badges = await CourseBadges.refresh(
      db,
      engine,
      profile,
      course,
      now: now,
    );
    return CourseRoundDetails(recovered, badges);
  }

  /// Attach an error observer immediately; the original future is retained
  /// for the result view's retry, even if completion happens before a frame.
  static Future<CourseRoundDetails> observe(Future<CourseRoundDetails> future) {
    unawaited(future.then<void>((_) {}, onError: (Object _, StackTrace __) {}));
    return future;
  }
}

class CourseRoundDetailsPanel extends StatelessWidget {
  final int correct, attempted;
  final bool memoryCompleted, showRecovery, celebrate;
  final Future<CourseRoundDetails>? details;
  final VoidCallback? retry;
  const CourseRoundDetailsPanel({
    super.key,
    required this.correct,
    required this.attempted,
    this.memoryCompleted = false,
    this.showRecovery = false,
    this.celebrate = true,
    this.details,
    this.retry,
  });
  @override
  Widget build(BuildContext context) => FutureBuilder<CourseRoundDetails>(
    future: details,
    builder: (context, snapshot) {
      final data = snapshot.data, l = AppLocalizations.of(context);
      return Column(
        children: [
          CourseResultCelebration(
            correct: correct,
            attempted: attempted,
            memoryCompleted: memoryCompleted,
            celebrate: celebrate,
            newlyUnlocked: data?.newlyUnlocked ?? const [],
          ),
          if (showRecovery && data != null)
            Text(
              '${uiText(context, 'Words recovered on retry')}: ${data.recovered}',
              key: const ValueKey('reviewed-result-recovered'),
            ),
          if (snapshot.hasError && retry != null)
            TextButton(
              onPressed: retry,
              child: Text('${uiText(context, 'Achievements')} · ${l.retry}'),
            ),
        ],
      );
    },
  );
}
