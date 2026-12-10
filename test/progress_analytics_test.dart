import 'package:fitgenie/domain/lift_math.dart';
import 'package:fitgenie/domain/progress_analytics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('aggregateVolume', () {
    test('sums per muscle, biggest first', () {
      final result = aggregateVolume([
        (muscle: 'Chest', volume: 1000.0, sets: 4),
        (muscle: 'Back', volume: 600.0, sets: 3),
        (muscle: 'Chest', volume: 500.0, sets: 2),
      ]);
      expect(result.first.muscle, 'Chest');
      expect(result.first.volume, 1500);
      expect(result.first.sets, 6);
      expect(result.last.muscle, 'Back');
    });

    test('ignores rows without a muscle', () {
      final result = aggregateVolume([
        (muscle: '', volume: 100.0, sets: 1),
      ]);
      expect(result, isEmpty);
    });
  });

  group('strengthTrend', () {
    SessionPerformance session(int day, double e1rm) => SessionPerformance(
          at: DateTime(2026, 1, day),
          topE1rm: e1rm,
          topWeight: e1rm / 1.3,
          topReps: 8,
        );

    test('is chronological and drops empty sessions', () {
      final points = strengthTrend([
        session(3, 100),
        session(1, 90),
        session(2, 95),
      ]);
      expect(points.map((p) => p.value), [90, 95, 100]);
    });

    test('delta compares first and last', () {
      final points = strengthTrend([session(1, 90), session(2, 100)]);
      expect(trendDelta(points), 10);
    });

    test('single point has no delta', () {
      expect(trendDelta(strengthTrend([session(1, 90)])), 0);
    });
  });

  group('adherencePercent', () {
    test('rounds and clamps', () {
      expect(adherencePercent(daysOnTarget: 5, daysLogged: 7), 71);
      expect(adherencePercent(daysOnTarget: 0, daysLogged: 0), 0);
      expect(adherencePercent(daysOnTarget: 9, daysLogged: 7), 100);
    });
  });
}
