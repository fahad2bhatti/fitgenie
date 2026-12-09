import 'package:fitgenie/domain/lift_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('estimateOneRepMax (Epley)', () {
    test('single rep is the weight itself', () {
      expect(estimateOneRepMax(100, 1), 100);
    });

    test('10 reps at 100 kg -> 133.33 kg', () {
      expect(estimateOneRepMax(100, 10), closeTo(133.33, 0.01));
    });

    test('invalid input returns 0', () {
      expect(estimateOneRepMax(0, 10), 0);
      expect(estimateOneRepMax(100, 0), 0);
    });
  });

  group('detectPr', () {
    final history = [
      const SetLog(exercise: 'Bench', weight: 100, reps: 5),
      const SetLog(exercise: 'Bench', weight: 80, reps: 10),
    ];

    test('heavier set is a weight PR and an est-1RM PR', () {
      final pr = detectPr(
        history: history,
        set: const SetLog(exercise: 'Bench', weight: 105, reps: 5),
      );
      expect(pr.weightPr, isTrue);
      expect(pr.e1rmPr, isTrue);
      expect(pr.primary, 'e1rm');
    });

    test('more reps at the same weight is a rep PR', () {
      final pr = detectPr(
        history: history,
        set: const SetLog(exercise: 'Bench', weight: 80, reps: 12),
      );
      expect(pr.weightPr, isFalse);
      expect(pr.repPr, isTrue);
      // 100x5 already estimated higher than 80x12.
      expect(pr.e1rmPr, isFalse);
      expect(pr.primary, 'reps');
    });

    test('a lighter, easier set is not a PR', () {
      final pr = detectPr(
        history: history,
        set: const SetLog(exercise: 'Bench', weight: 60, reps: 5),
      );
      expect(pr.isPr, isFalse);
    });

    test('first ever set is a PR', () {
      final pr = detectPr(
        history: const [],
        set: const SetLog(exercise: 'Squat', weight: 60, reps: 8),
      );
      expect(pr.isPr, isTrue);
    });
  });

  group('heavy lift', () {
    test('85% of best est-1RM counts', () {
      expect(isHeavyLift(85, 100), isTrue);
      expect(isHeavyLift(84.9, 100), isFalse);
    });

    test('no baseline means no heavy lift', () {
      expect(isHeavyLift(100, 0), isFalse);
    });
  });

  group('decliningSessions / deload', () {
    SessionPerformance session(int day, double e1rm, double weight) =>
        SessionPerformance(
          at: DateTime(2026, 1, day),
          topE1rm: e1rm,
          topWeight: weight,
          topReps: 8,
        );

    test('two consecutive drops are a deload', () {
      final sessions = [
        session(1, 100, 80),
        session(2, 98, 78),
        session(3, 96, 76),
      ];
      expect(decliningSessions(sessions), 2);
      expect(needsDeload(sessions), isTrue);

      final suggestion = suggestNextSet(sessions)!;
      expect(suggestion.deload, isTrue);
      // 76 * 0.9 = 68.4, rounded to the 2.5 kg plate step.
      expect(suggestion.weight, 67.5);
      expect(suggestion.reps, 8);
    });

    test('single drop does not deload', () {
      final sessions = [
        session(1, 100, 80),
        session(2, 98, 78),
      ];
      expect(needsDeload(sessions), isFalse);
    });

    test('progressing adds a rep at the same weight', () {
      final suggestion = suggestNextSet([
        session(1, 100, 80),
        session(2, 104, 82),
      ])!;
      expect(suggestion.deload, isFalse);
      expect(suggestion.weight, 82);
      expect(suggestion.reps, 9);
    });

    test('top of rep range adds weight and resets reps', () {
      final sessions = [
        SessionPerformance(
          at: DateTime(2026, 1, 1),
          topE1rm: 120,
          topWeight: 80,
          topReps: 12,
        ),
      ];
      final suggestion = suggestNextSet(sessions)!;
      expect(suggestion.weight, 82.5);
      expect(suggestion.reps, 6);
    });

    test('no history -> no suggestion', () {
      expect(suggestNextSet(const []), isNull);
    });
  });

  group('set volume', () {
    test('weight x reps', () {
      expect(const SetLog(exercise: 'Row', weight: 40, reps: 10).volume, 400);
    });
  });
}
