import 'dart:math' as math;

import '../data/database.dart';

typedef CourseRewardDay = ({DateTime day, int xp, bool active, bool goal});

/// Genuine per-course graded rewards, kept separate from self-ratings and
/// from the legacy dictionary's XP. Activity days belong to the profile.
final class CourseRewards {
  final DateTime today;
  final int goal, totalXp, todayXp;
  final Set<String> activeDays, goalDays;
  final List<CourseRewardDay> recentDays;
  const CourseRewards._({
    required this.today,
    required this.goal,
    required this.totalXp,
    required this.todayXp,
    required this.activeDays,
    required this.goalDays,
    required this.recentDays,
  });

  static String _key(DateTime day) => day.toIso8601String().substring(0, 10);
  static Future<CourseRewards> load(
    V3Database db,
    String profile,
    String course, {
    required DateTime now,
  }) async {
    final local = now.toLocal(),
        today = DateTime(local.year, local.month, local.day);
    final data = await db.reviewedRewards(profile, course, now: local);
    final days = <CourseRewardDay>[];
    for (var i = 13; i >= 0; i--) {
      final day = DateTime(today.year, today.month, today.day - i),
          key = _key(day);
      days.add((
        day: day,
        xp: data.xpByDay[key] ?? 0,
        active: data.activeDays.contains(key),
        goal: data.goalDays.contains(key),
      ));
    }
    return CourseRewards._(
      today: today,
      goal: data.goal,
      totalXp: data.totalXp,
      todayXp: data.xpByDay[_key(today)] ?? 0,
      activeDays: data.activeDays,
      goalDays: data.goalDays,
      recentDays: List.unmodifiable(days),
    );
  }

  bool get goalReachedToday => goalDays.contains(_key(today));
  double get dailyFraction => (todayXp / goal).clamp(0.0, 1.0).toDouble();
  int get level => 1 + math.sqrt(totalXp / 100).floor();
  String get levelTitle {
    const titles = [
      'Seedling',
      'Explorer',
      'Word Hunter',
      'Chatterbox',
      'Storyteller',
      'Wordsmith',
      'Scholar',
      'Linguist',
      'Maestro',
      'Legend',
    ];
    return titles[math.min(level - 1, titles.length - 1)];
  }

  int get _levelStart => 100 * (level - 1) * (level - 1);
  int get _nextLevel => 100 * level * level;
  double get levelFraction =>
      ((totalXp - _levelStart) / (_nextLevel - _levelStart))
          .clamp(0.0, 1.0)
          .toDouble();
  int _streak(Set<String> days) {
    var day = today;
    if (!days.contains(_key(day))) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var count = 0;
    while (days.contains(_key(day))) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  int get activeStreak => _streak(activeDays);
  int get goalStreak => _streak(goalDays);
}
