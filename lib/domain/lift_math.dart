// lib/domain/lift_math.dart
//
// Pure lifting maths: estimated 1RM, PR detection, heavy-lift detection and
// progressive-overload suggestions. No Firebase / Flutter imports so the rules
// stay unit-testable (see test/lift_math_test.dart).

/// One logged working set.
class SetLog {
  final String exercise;
  final double weight;
  final int reps;
  final DateTime? timestamp;

  const SetLog({
    required this.exercise,
    required this.weight,
    required this.reps,
    this.timestamp,
  });

  factory SetLog.fromMap(Map<String, dynamic> map) => SetLog(
        exercise: (map['exercise'] ?? '').toString(),
        weight: (map['weight'] as num?)?.toDouble() ?? 0,
        reps: (map['reps'] as num?)?.toInt() ?? 0,
        timestamp: DateTime.tryParse((map['timestamp'] ?? '').toString()),
      );

  /// Volume for this set in kg.
  double get volume => weight * reps;

  double get estimatedOneRm => estimateOneRepMax(weight, reps);
}

/// Epley formula: `w * (1 + reps / 30)`. A single rep is the weight itself.
double estimateOneRepMax(double weight, int reps) {
  if (weight <= 0 || reps <= 0) return 0;
  if (reps == 1) return weight;
  return weight * (1 + reps / 30.0);
}

/// Best numbers ever recorded for one exercise.
class LiftRecord {
  final double bestWeight;
  final double bestE1rm;
  final int bestReps;

  const LiftRecord({
    this.bestWeight = 0,
    this.bestE1rm = 0,
    this.bestReps = 0,
  });

  static LiftRecord empty = const LiftRecord();
}

/// Reads the records of a single exercise out of its full history.
LiftRecord liftRecord(List<SetLog> history) {
  double bestWeight = 0;
  double bestE1rm = 0;
  int bestReps = 0;
  for (final set in history) {
    if (set.weight > bestWeight) bestWeight = set.weight;
    if (set.estimatedOneRm > bestE1rm) bestE1rm = set.estimatedOneRm;
    if (set.reps > bestReps) bestReps = set.reps;
  }
  return LiftRecord(
    bestWeight: bestWeight,
    bestE1rm: bestE1rm,
    bestReps: bestReps,
  );
}

/// What kind of personal record a fresh set just set.
class PrCheck {
  final bool weightPr;
  final bool repPr;
  final bool e1rmPr;

  const PrCheck({
    this.weightPr = false,
    this.repPr = false,
    this.e1rmPr = false,
  });

  bool get isPr => weightPr || repPr || e1rmPr;

  /// Strongest claim, used for labels: est-1RM > weight > reps.
  String? get primary {
    if (e1rmPr) return 'e1rm';
    if (weightPr) return 'weight';
    if (repPr) return 'reps';
    return null;
  }
}

/// Compares [set] against everything logged before it for the same exercise.
///
/// * weight PR: heavier than any earlier working set.
/// * rep PR: same weight (within 1 kg) done for more reps than before.
/// * est-1RM PR: better Epley estimate than any earlier set.
PrCheck detectPr({required List<SetLog> history, required SetLog set}) {
  if (set.weight <= 0 || set.reps <= 0) return const PrCheck();

  bool weightPr = true;
  bool e1rmPr = true;
  int bestRepsAtWeight = 0;

  for (final old in history) {
    if (old.weight <= 0 || old.reps <= 0) continue;
    if (old.weight >= set.weight) weightPr = false;
    if (old.estimatedOneRm >= set.estimatedOneRm) e1rmPr = false;
    if ((old.weight - set.weight).abs() <= 1.0 && old.reps > bestRepsAtWeight) {
      bestRepsAtWeight = old.reps;
    }
  }

  return PrCheck(
    weightPr: weightPr,
    // Only a rep PR if the same weight was actually lifted before.
    repPr: bestRepsAtWeight > 0 && set.reps > bestRepsAtWeight,
    e1rmPr: e1rmPr,
  );
}

/// A set counts as a heavy lift at 85% or more of the user's best est-1RM.
bool isHeavyLift(double workingWeight, double bestE1rm) {
  if (workingWeight <= 0 || bestE1rm <= 0) return false;
  return workingWeight >= 0.85 * bestE1rm;
}

/// Rounds to the smallest plate step (default 2.5 kg).
double roundToStep(double weight, {double step = 2.5}) {
  if (step <= 0) return weight;
  return (weight / step).round() * step;
}

/// One training day for one exercise.
class SessionPerformance {
  final DateTime at;

  /// Best set of the session by estimated 1RM (0 when the session was empty).
  final double topE1rm;
  final double topWeight;
  final int topReps;

  const SessionPerformance({
    required this.at,
    required this.topE1rm,
    required this.topWeight,
    required this.topReps,
  });

  /// Builds a session from its sets, picking the strongest set.
  static SessionPerformance? fromSets(DateTime at, List<SetLog> sets) {
    SetLog? best;
    for (final set in sets) {
      if (set.weight <= 0 || set.reps <= 0) continue;
      if (best == null || set.estimatedOneRm > best.estimatedOneRm) {
        best = set;
      }
    }
    if (best == null) return null;
    return SessionPerformance(
      at: at,
      topE1rm: best.estimatedOneRm,
      topWeight: best.weight,
      topReps: best.reps,
    );
  }
}

/// Number of trailing sessions where the top est-1RM went down, e.g.
/// 100, 98, 96 -> 2 consecutive drops.
int decliningSessions(List<SessionPerformance> sessions) {
  if (sessions.length < 2) return 0;
  final sorted = [...sessions]..sort((a, b) => a.at.compareTo(b.at));
  int drops = 0;
  for (var i = sorted.length - 1; i > 0; i--) {
    if (sorted[i].topE1rm < sorted[i - 1].topE1rm) {
      drops++;
    } else {
      break;
    }
  }
  return drops;
}

/// Deload when performance has dropped for 2+ sessions in a row.
bool needsDeload(List<SessionPerformance> sessions) =>
    decliningSessions(sessions) >= 2;

/// What to load next for one exercise.
class NextSetSuggestion {
  final double weight;
  final int reps;

  /// True when performance dropped and the weight was reduced ~10%.
  final bool deload;

  /// True when the last session had no usable numbers.
  final bool hold;

  const NextSetSuggestion({
    required this.weight,
    required this.reps,
    this.deload = false,
    this.hold = false,
  });
}

/// Progressive overload for one exercise from its chronological sessions.
///
/// Rules:
/// * 2+ declining sessions -> deload 10%, same reps.
/// * Otherwise: hit the top of the rep range -> +2.5 kg and back to the bottom
///   of the range; else add one rep at the same weight.
NextSetSuggestion? suggestNextSet(
  List<SessionPerformance> sessions, {
  double step = 2.5,
  int minReps = 6,
  int maxReps = 12,
}) {
  if (sessions.isEmpty) return null;
  final sorted = [...sessions]..sort((a, b) => a.at.compareTo(b.at));
  final last = sorted.last;

  if (needsDeload(sorted)) {
    return NextSetSuggestion(
      weight: roundToStep(last.topWeight * 0.9, step: step),
      reps: last.topReps,
      deload: true,
    );
  }

  if (last.topReps >= maxReps) {
    return NextSetSuggestion(
      weight: roundToStep(last.topWeight + step, step: step),
      reps: minReps,
    );
  }

  return NextSetSuggestion(
    weight: last.topWeight,
    reps: last.topReps + 1,
  );
}

/// Formats a weight without trailing `.0`.
String formatWeight(double weight) =>
    weight % 1 == 0 ? '${weight.toInt()}' : weight.toStringAsFixed(1);
