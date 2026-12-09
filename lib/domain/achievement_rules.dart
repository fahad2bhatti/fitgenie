// lib/domain/achievement_rules.dart
//
// Rule-based achievements (no AI). Every badge has a stable id so unlocking
// once and re-evaluating later can never double-fire. Text lives in
// AppStrings as `badge_<id>_title` / `badge_<id>_desc`.
//
// Free: starter + basic badges (including PR / heavy-lift).
// Pro: the long-tail badges plus one weekly streak freeze.

/// What a badge measures.
enum AchievementMetric {
  workouts,
  streak,
  scans,
  waterGoalDays,
  proteinGoalDays,
  stepGoalDays,
  prCount,
  heavyLiftCount,
  perfectDayStreak,
  totalVolumeKg,
  activeWeekStreak,
}

class BadgeDef {
  final String id;
  final AchievementMetric metric;
  final int target;
  final bool proOnly;

  const BadgeDef({
    required this.id,
    required this.metric,
    required this.target,
    this.proOnly = false,
  });

  String get titleKey => 'badge_${id}_title';
  String get descKey => 'badge_${id}_desc';
}

/// The full catalog. Order is the display order in the Achievements screen.
const List<BadgeDef> kBadges = [
  // ---- Free starter set ----
  BadgeDef(id: 'first_workout', metric: AchievementMetric.workouts, target: 1),
  BadgeDef(id: 'first_scan', metric: AchievementMetric.scans, target: 1),
  BadgeDef(id: 'streak_3', metric: AchievementMetric.streak, target: 3),
  BadgeDef(
      id: 'pr_first', metric: AchievementMetric.prCount, target: 1),
  BadgeDef(
      id: 'heavy_first',
      metric: AchievementMetric.heavyLiftCount,
      target: 1),

  // ---- Free basic set ----
  BadgeDef(id: 'workout_10', metric: AchievementMetric.workouts, target: 10),
  BadgeDef(id: 'streak_7', metric: AchievementMetric.streak, target: 7),
  BadgeDef(id: 'scan_25', metric: AchievementMetric.scans, target: 25),
  BadgeDef(
      id: 'water_7', metric: AchievementMetric.waterGoalDays, target: 7),
  BadgeDef(
      id: 'protein_7', metric: AchievementMetric.proteinGoalDays, target: 7),
  BadgeDef(id: 'steps_7', metric: AchievementMetric.stepGoalDays, target: 7),
  BadgeDef(id: 'pr_10', metric: AchievementMetric.prCount, target: 10),

  // ---- Pro-exclusive ----
  BadgeDef(
      id: 'streak_30',
      metric: AchievementMetric.streak,
      target: 30,
      proOnly: true),
  BadgeDef(
      id: 'workout_50',
      metric: AchievementMetric.workouts,
      target: 50,
      proOnly: true),
  BadgeDef(
      id: 'perfect_week',
      metric: AchievementMetric.perfectDayStreak,
      target: 7,
      proOnly: true),
  BadgeDef(
      id: 'volume_100k',
      metric: AchievementMetric.totalVolumeKg,
      target: 100000,
      proOnly: true),
  BadgeDef(
      id: 'protein_100',
      metric: AchievementMetric.proteinGoalDays,
      target: 100,
      proOnly: true),
  BadgeDef(
      id: 'scan_100',
      metric: AchievementMetric.scans,
      target: 100,
      proOnly: true),
  BadgeDef(
      id: 'consistency_12w',
      metric: AchievementMetric.activeWeekStreak,
      target: 12,
      proOnly: true),
];

/// Aggregated numbers the badges are evaluated against.
class AchievementStats {
  final int workouts;
  final int streak;
  final int scans;
  final int waterGoalDays;
  final int proteinGoalDays;
  final int stepGoalDays;
  final int prCount;
  final int heavyLiftCount;
  final int perfectDayStreak;
  final int activeWeekStreak;
  final double totalVolumeKg;

  const AchievementStats({
    this.workouts = 0,
    this.streak = 0,
    this.scans = 0,
    this.waterGoalDays = 0,
    this.proteinGoalDays = 0,
    this.stepGoalDays = 0,
    this.prCount = 0,
    this.heavyLiftCount = 0,
    this.perfectDayStreak = 0,
    this.activeWeekStreak = 0,
    this.totalVolumeKg = 0,
  });

  double valueOf(AchievementMetric metric) {
    switch (metric) {
      case AchievementMetric.workouts:
        return workouts.toDouble();
      case AchievementMetric.streak:
        return streak.toDouble();
      case AchievementMetric.scans:
        return scans.toDouble();
      case AchievementMetric.waterGoalDays:
        return waterGoalDays.toDouble();
      case AchievementMetric.proteinGoalDays:
        return proteinGoalDays.toDouble();
      case AchievementMetric.stepGoalDays:
        return stepGoalDays.toDouble();
      case AchievementMetric.prCount:
        return prCount.toDouble();
      case AchievementMetric.heavyLiftCount:
        return heavyLiftCount.toDouble();
      case AchievementMetric.perfectDayStreak:
        return perfectDayStreak.toDouble();
      case AchievementMetric.totalVolumeKg:
        return totalVolumeKg;
      case AchievementMetric.activeWeekStreak:
        return activeWeekStreak.toDouble();
    }
  }
}

class AchievementProgress {
  final BadgeDef def;
  final int current;
  final int target;
  final bool unlocked;

  const AchievementProgress({
    required this.def,
    required this.current,
    required this.target,
    required this.unlocked,
  });

  double get ratio {
    if (target <= 0) return 1;
    final r = current / target;
    return r < 0 ? 0 : (r > 1 ? 1 : r);
  }
}

/// Progress for every badge, in catalog order.
List<AchievementProgress> evaluateAchievements(
  AchievementStats stats,
  Set<String> unlockedIds,
) {
  return kBadges.map((def) {
    final raw = stats.valueOf(def.metric);
    final current = raw.clamp(0, def.target).toInt();
    return AchievementProgress(
      def: def,
      current: current,
      target: def.target,
      unlocked: unlockedIds.contains(def.id),
    );
  }).toList();
}

/// Badges that just became eligible and were not unlocked before.
List<BadgeDef> newlyUnlocked(
  AchievementStats stats,
  Set<String> unlockedIds,
) {
  return kBadges
      .where((def) =>
          !unlockedIds.contains(def.id) &&
          stats.valueOf(def.metric) >= def.target)
      .toList();
}

/// Badges a free user cannot unlock (shown with a Pro tag).
bool isBadgeLockedByPlan(BadgeDef def, bool isPro) => def.proOnly && !isPro;
