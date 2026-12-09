import 'package:fitgenie/domain/achievement_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('badge ids are unique and stable', () {
    final ids = kBadges.map((b) => b.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('every metric has at least one badge', () {
    for (final metric in AchievementMetric.values) {
      expect(kBadges.any((b) => b.metric == metric), isTrue,
          reason: 'no badge uses $metric');
    }
  });

  test('starter and PR badges are free, long-tail badges are Pro', () {
    BadgeDef byId(String id) => kBadges.firstWhere((b) => b.id == id);
    expect(byId('first_workout').proOnly, isFalse);
    expect(byId('pr_first').proOnly, isFalse);
    expect(byId('heavy_first').proOnly, isFalse);
    expect(byId('streak_30').proOnly, isTrue);
    expect(byId('workout_50').proOnly, isTrue);
  });

  test('newlyUnlocked only returns badges not yet stored', () {
    const stats = AchievementStats(workouts: 10, scans: 25, streak: 3);
    final fresh = newlyUnlocked(stats, {'first_workout'}).map((b) => b.id);
    expect(fresh, contains('workout_10'));
    expect(fresh, contains('first_scan'));
    expect(fresh, contains('scan_25'));
    expect(fresh, contains('streak_3'));
    expect(fresh, isNot(contains('first_workout')));
    expect(fresh, isNot(contains('workout_50')));
  });

  test('progress is clamped and unlocked state comes from stored ids', () {
    const stats = AchievementStats(workouts: 4);
    final progress = evaluateAchievements(stats, {'first_workout'});
    final ten = progress.firstWhere((p) => p.def.id == 'workout_10');
    expect(ten.current, 4);
    expect(ten.ratio, closeTo(0.4, 0.001));
    final first = progress.firstWhere((p) => p.def.id == 'first_workout');
    expect(first.unlocked, isTrue);
    expect(first.ratio, 1);
  });

  test('Pro-only badges are plan locked for free users', () {
    final pro = kBadges.firstWhere((b) => b.proOnly);
    expect(isBadgeLockedByPlan(pro, false), isTrue);
    expect(isBadgeLockedByPlan(pro, true), isFalse);
  });
}
