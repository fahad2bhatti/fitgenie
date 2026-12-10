// lib/domain/progress_analytics.dart
//
// Pure aggregation for the advanced stats + weekly report.

import 'lift_math.dart';

class MuscleVolume {
  final String muscle;
  final double volume;
  final int sets;

  const MuscleVolume({
    required this.muscle,
    required this.volume,
    required this.sets,
  });
}

/// Sums volume/sets per muscle, biggest first.
List<MuscleVolume> aggregateVolume(
  Iterable<({String muscle, double volume, int sets})> rows,
) {
  final byMuscle = <String, ({double volume, int sets})>{};
  for (final row in rows) {
    if (row.muscle.isEmpty) continue;
    final current = byMuscle[row.muscle] ?? (volume: 0.0, sets: 0);
    byMuscle[row.muscle] = (
      volume: current.volume + row.volume,
      sets: current.sets + row.sets,
    );
  }
  final result = byMuscle.entries
      .map((e) => MuscleVolume(
            muscle: e.key,
            volume: e.value.volume,
            sets: e.value.sets,
          ))
      .toList();
  result.sort((a, b) => b.volume.compareTo(a.volume));
  return result;
}

class TrendPoint {
  final DateTime date;
  final double value;

  const TrendPoint(this.date, this.value);
}

/// Estimated-1RM trend per lift, chronological, one point per session.
List<TrendPoint> strengthTrend(List<SessionPerformance> sessions) {
  final sorted = [...sessions]..sort((a, b) => a.at.compareTo(b.at));
  return sorted
      .where((s) => s.topE1rm > 0)
      .map((s) => TrendPoint(s.at, s.topE1rm))
      .toList();
}

/// Change between the first and last point (0 when there is nothing to compare).
double trendDelta(List<TrendPoint> points) {
  if (points.length < 2) return 0;
  return points.last.value - points.first.value;
}

/// Share of logged days that hit the target, 0..100.
int adherencePercent({required int daysOnTarget, required int daysLogged}) {
  if (daysLogged <= 0) return 0;
  final percent = (daysOnTarget / daysLogged * 100).round();
  return percent.clamp(0, 100);
}
