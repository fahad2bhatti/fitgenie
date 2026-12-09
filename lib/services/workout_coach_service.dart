// lib/services/workout_coach_service.dart
//
// Smart Workout Coach (Pro, limited free) + progressive overload.
//
//   users/{uid}/coachPlans/{yyyy-MM-dd}  cached plan (one AI call per day)
//   users/{uid}/usage/coach              quota counters
//       { date, proUsed, weekKey, freeUsed }
//
// Limits: Pro 3 generations/day (regenerate allowed), free 1 per ISO week.
// The AI call goes through the Cloudflare Worker (`task: 'coach'`); the quota is
// only consumed after a plan was parsed, so offline/failed calls cost nothing.

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/exercise_data.dart';
import '../data/workout_plans_data.dart';
import '../domain/lift_math.dart';
import '../domain/quota_rules.dart';
import 'ai_service.dart';
import 'pro_service.dart';

// TODO(worker): the Cloudflare Worker is not in this repo. Before relying on
// this client limit, add to the Worker:
//   1. `task: 'coach'` branch in the POST handler (mirror of 'chat' but with a
//      JSON-only system prompt and a 600-token cap).
//   2. A per-user quota document in Firestore (`usage/coach`) incremented in a
//      transaction: Pro = 3/day, free = 1/ISO week; return HTTP 402 when over.
//   3. The same Firebase ID-token verification the existing tasks use.
// Until then the counters below are the only enforcement.

/// One exercise of a coach plan.
class CoachExercise {
  final String exerciseId;
  final String name;
  final int sets;
  final String reps;
  final int restSeconds;
  final String? notes;

  const CoachExercise({
    required this.exerciseId,
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'exerciseId': exerciseId,
        'name': name,
        'sets': sets,
        'reps': reps,
        'restSeconds': restSeconds,
        if (notes != null) 'notes': notes,
      };

  factory CoachExercise.fromMap(Map<String, dynamic> map) => CoachExercise(
        exerciseId: (map['exerciseId'] ?? '').toString(),
        name: (map['name'] ?? '').toString(),
        sets: (map['sets'] as num?)?.toInt() ?? 3,
        reps: (map['reps'] ?? '10').toString(),
        restSeconds: (map['restSeconds'] as num?)?.toInt() ?? 60,
        notes: map['notes']?.toString(),
      );
}

class CoachPlan {
  final String title;
  final String focus;
  final String message;
  final bool restDay;
  final List<CoachExercise> exercises;

  const CoachPlan({
    required this.title,
    required this.focus,
    required this.message,
    required this.exercises,
    this.restDay = false,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'focus': focus,
        'message': message,
        'restDay': restDay,
        'exercises': exercises.map((e) => e.toMap()).toList(),
        'createdAt': FieldValue.serverTimestamp(),
      };

  factory CoachPlan.fromMap(Map<String, dynamic> map) => CoachPlan(
        title: (map['title'] ?? '').toString(),
        focus: (map['focus'] ?? '').toString(),
        message: (map['message'] ?? '').toString(),
        restDay: map['restDay'] == true,
        exercises: ((map['exercises'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => CoachExercise.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
      );

  /// Converts the coach plan into the existing active-workout plan model.
  WorkoutPlan toWorkoutPlan() => WorkoutPlan(
        id: 'coach_${DateTime.now().millisecondsSinceEpoch}',
        name: title.isEmpty ? 'Coach Workout' : title,
        subtitle: focus,
        emoji: '🤖',
        color: 0xFF6B6BFF,
        difficulty: 'Personalized',
        estimatedMinutes: (exercises.length * 8).clamp(15, 75),
        description: message,
        exercises: exercises
            .map((e) => PlanExercise(
                  exerciseId: e.exerciseId,
                  sets: e.sets,
                  reps: e.reps,
                  notes: e.notes,
                  restSeconds: e.restSeconds,
                ))
            .toList(),
        targetMuscles: focus
            .split(RegExp(r'[,/]'))
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        category: 'coach',
      );
}

/// Result of a generate attempt.
class CoachResult {
  final CoachPlan? plan;

  /// Friendly failure reason: 'offline' | 'limit' | 'no_history' | 'invalid'.
  final String? error;

  const CoachResult(this.plan, {this.error});
}

class CoachQuota {
  final int used;
  final int limit;
  final bool weekly;

  const CoachQuota({
    required this.used,
    required this.limit,
    required this.weekly,
  });

  int get left {
    final l = limit - used;
    return l < 0 ? 0 : l;
  }

  bool get canGenerate => left > 0;
}

class WorkoutCoachService {
  WorkoutCoachService._();
  static final WorkoutCoachService instance = WorkoutCoachService._();

  static const int proDaily = 3;
  static const int freeWeekly = 1;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AIService _ai = AIService();

  Map<String, List<SessionPerformance>>? _sessionsCache;
  DateTime? _sessionsCacheAt;
  Map<String, NextSetSuggestion>? _suggestionCache;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _planRef(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('coachPlans')
      .doc(dayKeyOf(DateTime.now()));

  DocumentReference<Map<String, dynamic>> _usageRef(String uid) =>
      _db.collection('users').doc(uid).collection('usage').doc('coach');

  bool get _isPro => ProService.instance.isPro;

  // ---------------------------------------------------------------------------
  // Cache
  // ---------------------------------------------------------------------------

  Future<CoachPlan?> cachedPlan() async {
    final uid = _uid;
    if (uid == null) return null;
    try {
      final snap = await _planRef(uid).get();
      final data = snap.data();
      if (data == null) return null;
      final plan = CoachPlan.fromMap(data);
      return plan.exercises.isEmpty && !plan.restDay ? null : plan;
    } catch (e) {
      debugPrint('Coach cache read failed: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Quota
  // ---------------------------------------------------------------------------

  Future<CoachQuota> quota() async {
    final limit = _isPro ? proDaily : freeWeekly;
    final weekly = !_isPro;
    final uid = _uid;
    if (uid == null) return CoachQuota(used: 0, limit: limit, weekly: weekly);
    try {
      final snap = await _usageRef(uid).get();
      final data = snap.data() ?? const <String, dynamic>{};
      final now = DateTime.now();
      final used = _isPro
          ? (isTodayKey(data['date']?.toString(), now)
              ? (data['proUsed'] as num?)?.toInt() ?? 0
              : 0)
          : (data['weekKey']?.toString() == weekKeyOf(now)
              ? (data['freeUsed'] as num?)?.toInt() ?? 0
              : 0);
      return CoachQuota(used: used, limit: limit, weekly: weekly);
    } catch (_) {
      // Never block on a failed read.
      return CoachQuota(used: 0, limit: limit, weekly: weekly);
    }
  }

  /// Consumes one generation; returns false when the limit is already reached.
  Future<bool> _consumeQuota() async {
    final uid = _uid;
    if (uid == null) return false;
    final now = DateTime.now();
    final day = dayKeyOf(now);
    final week = weekKeyOf(now);
    try {
      return await _db.runTransaction<bool>((tx) async {
        final snap = await tx.get(_usageRef(uid));
        final data = snap.data() ?? const <String, dynamic>{};
        if (_isPro) {
          final used =
              isTodayKey(data['date']?.toString(), now)
                  ? (data['proUsed'] as num?)?.toInt() ?? 0
                  : 0;
          if (used >= proDaily) return false;
          tx.set(
            _usageRef(uid),
            {
              'date': day,
              'proUsed': used + 1,
              'weekKey': data['weekKey'] ?? week,
              'freeUsed': (data['freeUsed'] as num?)?.toInt() ?? 0,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
          return true;
        }
        final used = data['weekKey']?.toString() == week
            ? (data['freeUsed'] as num?)?.toInt() ?? 0
            : 0;
        if (used >= freeWeekly) return false;
        tx.set(
          _usageRef(uid),
          {
            'weekKey': week,
            'freeUsed': used + 1,
            'date': data['date'] ?? day,
            'proUsed': (data['proUsed'] as num?)?.toInt() ?? 0,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        return true;
      });
    } catch (e) {
      debugPrint('Coach quota write failed: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Generation
  // ---------------------------------------------------------------------------

  /// Builds today's workout. Regeneration is Pro-only and counts against the
  /// daily limit. Returns a CoachResult; the quota is untouched on failure.
  Future<CoachResult> generate({bool regenerate = false}) async {
    final uid = _uid;
    if (uid == null) return const CoachResult(null, error: 'offline');
    if (regenerate && !_isPro) return const CoachResult(null, error: 'limit');

    final state = await quota();
    if (!state.canGenerate) return const CoachResult(null, error: 'limit');

    final context = await _trainingContext(uid);
    if ((context['history'] as String).isEmpty) {
      return const CoachResult(null, error: 'no_history');
    }

    final prompt = _buildPrompt(context);
    final raw = await _ai.completeJson(task: 'coach', prompt: prompt);
    if (raw == null) return const CoachResult(null, error: 'offline');

    final plan = _parsePlan(raw);
    if (plan == null) return const CoachResult(null, error: 'invalid');

    // Only now spend the quota: a failed AI call never costs a generation.
    await _consumeQuota();
    try {
      await _planRef(uid).set(plan.toMap());
    } catch (e) {
      debugPrint('Coach plan cache write failed: $e');
    }
    return CoachResult(plan);
  }

  /// Per-exercise sessions (chronological) from the last 40 workouts.
  Future<Map<String, List<SessionPerformance>>> _sessions() async {
    final cached = _sessionsCache;
    final at = _sessionsCacheAt;
    if (cached != null &&
        at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 2)) {
      return cached;
    }

    final uid = _uid;
    if (uid == null) return {};
    final sessionsByExercise = <String, List<SessionPerformance>>{};
    try {
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('workouts')
          .orderBy('startedAt', descending: true)
          .limit(40)
          .get();

      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['status'] == 'active') continue;
        final startedAt = data['startedAt'];
        if (startedAt is! Timestamp) continue;
        final sets = ((data['sets'] as List?) ?? const [])
            .whereType<Map>()
            .map((s) => SetLog.fromMap(Map<String, dynamic>.from(s)))
            .toList();
        if (sets.isEmpty) continue;
        final byExercise = <String, List<SetLog>>{};
        for (final set in sets) {
          if (set.exercise.isEmpty) continue;
          (byExercise[set.exercise] ??= []).add(set);
        }
        byExercise.forEach((name, list) {
          final perf = SessionPerformance.fromSets(startedAt.toDate(), list);
          if (perf != null) (sessionsByExercise[name] ??= []).add(perf);
        });
      }
    } catch (e) {
      debugPrint('Overload read failed: $e');
      return {};
    }

    _sessionsCache = sessionsByExercise;
    _sessionsCacheAt = DateTime.now();
    _suggestionCache = null;
    return sessionsByExercise;
  }

  /// Per-exercise next weight/reps from the previous session.
  Future<Map<String, NextSetSuggestion>> overloadSuggestions() async {
    final cached = _suggestionCache;
    if (cached != null) return cached;

    final sessions = await _sessions();
    final result = <String, NextSetSuggestion>{};
    sessions.forEach((name, list) {
      final suggestion = suggestNextSet(list);
      if (suggestion != null) result[name] = suggestion;
    });
    _suggestionCache = result;
    return result;
  }

  /// Last session's best set per exercise (shown to free users).
  Future<Map<String, SessionPerformance>> lastPerformance() async {
    final sessions = await _sessions();
    final result = <String, SessionPerformance>{};
    sessions.forEach((name, list) {
      if (list.isEmpty) return;
      final sorted = [...list]..sort((a, b) => a.at.compareTo(b.at));
      result[name] = sorted.last;
    });
    return result;
  }

  /// Exercises whose top est-1RM has dropped for 2+ sessions.
  Future<Map<String, int>> deloadAlerts() async {
    final sessions = await _sessions();
    final alerts = <String, int>{};
    sessions.forEach((name, list) {
      final drops = decliningSessions(list);
      if (drops >= 2) alerts[name] = drops;
    });
    return alerts;
  }

  // ---------------------------------------------------------------------------
  // Prompt + parsing
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> _trainingContext(String uid) async {
    final result = <String, dynamic>{
      'goal': 'Stay Fit',
      'level': 'Intermediate',
      'equipment': 'gym',
      'history': '',
      'muscles': '',
    };
    try {
      final userDoc = await _db.collection('users').doc(uid).get();
      final data = userDoc.data() ?? const <String, dynamic>{};
      result['goal'] = (data['goal'] ?? 'Stay Fit').toString();
      result['level'] = (data['fitnessLevel'] ?? 'Intermediate').toString();
      result['equipment'] = (data['equipment'] ?? 'gym').toString();
    } catch (_) {}

    try {
      final since = DateTime.now().subtract(const Duration(days: 14));
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('workouts')
          .where('startedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
          .orderBy('startedAt', descending: true)
          .get();

      final lines = <String>[];
      final muscles = <String>{};
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['status'] == 'active') continue;
        final startedAt = data['startedAt'];
        if (startedAt is! Timestamp) continue;
        final date = dayKeyOf(startedAt.toDate());
        final sets = ((data['sets'] as List?) ?? const [])
            .whereType<Map>()
            .map((s) => SetLog.fromMap(Map<String, dynamic>.from(s)))
            .toList();
        final best = <String, SetLog>{};
        for (final set in sets) {
          if (set.exercise.isEmpty) continue;
          final current = best[set.exercise];
          if (current == null || set.weight > current.weight) {
            best[set.exercise] = set;
          }
          final bodyPart = _bodyPartOfName(set.exercise);
          if (bodyPart != null) muscles.add(bodyPart);
        }
        if (best.isEmpty) continue;
        final summary = best.values
            .map((s) => '${s.exercise} ${formatWeight(s.weight)}x${s.reps}')
            .join(', ');
        lines.add('$date: ${data['type'] ?? 'Workout'} — $summary');
      }
      result['history'] = lines.join('\n');
      result['muscles'] = muscles.join(', ');
    } catch (e) {
      debugPrint('Coach history read failed: $e');
    }
    return result;
  }

  String? _bodyPartOfName(String name) {
    for (final ex in ExerciseData.getAllExercises()) {
      if (ex.name == name) return ex.bodyPart;
    }
    return null;
  }

  String _buildPrompt(Map<String, dynamic> context) {
    final byPart = <String, List<Exercise>>{};
    for (final ex in ExerciseData.getAllExercises()) {
      (byPart[ex.bodyPart] ??= []).add(ex);
    }
    final catalog = byPart.entries
        .map((entry) => '${entry.key}: ${entry.value.map((e) => '${e.id}=${e.name}').join(', ')}')
        .join('\n');

    return '''
You are FitGenie's strength coach. Build ONE safe workout for today.

USER
• Goal: ${context['goal']}
• Level: ${context['level']}
• Equipment: ${context['equipment']}
• Recently trained muscles: ${context['muscles'].isEmpty ? 'none logged' : context['muscles']}

LAST 14 DAYS
${context['history']}

RULES
• Use ONLY exercise ids from the catalog below. Never invent ids.
• Train muscles that were NOT trained in the last 1-2 days; leave rest days alone.
• 4-6 exercises, compound first, 5-12 reps, sensible rest.
• If the history shows heavy fatigue (5+ training days in a row), set restDay true.
• Return ONLY valid JSON, no markdown:
{"title":"Push Day","focus":"Chest, Triceps","restDay":false,"message":"One short reason","exercises":[{"exerciseId":"chest_1","sets":4,"reps":"8","restSeconds":90,"notes":"short cue"}]}

CATALOG
$catalog
''';
  }

  CoachPlan? _parsePlan(String raw) {
    try {
      var text = raw.trim();
      text = text.replaceAll('```json', '').replaceAll('```', '');
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start == -1 || end <= start) return null;
      final json = jsonDecode(text.substring(start, end + 1));
      if (json is! Map) return null;

      final all = ExerciseData.getAllExercises();
      final byId = {for (final e in all) e.id: e};
      final exercises = <CoachExercise>[];
      for (final item in (json['exercises'] as List?) ?? const []) {
        if (item is! Map) continue;
        final id = (item['exerciseId'] ?? '').toString();
        final ex = byId[id];
        if (ex == null) continue; // unknown id -> dropped, never invented
        exercises.add(CoachExercise(
          exerciseId: id,
          name: ex.name,
          sets: ((item['sets'] as num?)?.toInt() ?? 3).clamp(1, 8),
          reps: (item['reps'] ?? '10').toString(),
          restSeconds:
              ((item['restSeconds'] as num?)?.toInt() ?? 60).clamp(0, 300),
          notes: item['notes']?.toString(),
        ));
      }
      final restDay = json['restDay'] == true;
      if (exercises.isEmpty && !restDay) return null;

      return CoachPlan(
        title: (json['title'] ?? 'Coach Workout').toString(),
        focus: (json['focus'] ?? '').toString(),
        message: (json['message'] ?? '').toString(),
        restDay: restDay,
        exercises: exercises,
      );
    } catch (e) {
      debugPrint('Coach plan parse failed: $e');
      return null;
    }
  }
}
