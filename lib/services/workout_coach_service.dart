// lib/services/workout_coach_service.dart
// top-lifts-coach-v1
//
// Smart Workout Coach (Pro, limited free) + progressive overload.
//
//   users/{uid}/coachPlans/{yyyy-MM-dd}  cached plan (one AI call per day)
//   users/{uid}/usage/coach              quota counters
//       { date, proUsed, weekKey, freeUsed }
//
// Limits: Pro 3 generations/day (regenerate allowed), free 1 per ISO week.
// The Worker enforces them server-side (`task: 'coach'`, quota/{uid}_d|w*), so
// the counters in users/{uid}/usage/coach are only the UX mirror shown in the
// screen header. The Worker refunds a claimed generation when the AI call
// fails, and the local mirror is untouched until a plan was parsed.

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
import 'top_lifts.dart';
import 'workout_schedule.dart';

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

  /// Set when the Worker rejected the call with 429 (quota used up).
  final DateTime? resetAt;

  const CoachResult(this.plan, {this.error, this.resetAt});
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
  static const int freeWeekly = 0;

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

  /// UI mirror only: the Worker owns the real counter (`usage/coach` is
  /// read-only for clients), so a reset counter cannot unlock extra plans.
  Future<CoachQuota> quota() async {
    final uid = _uid;
    final now = DateTime.now();
    var limit = _isPro ? proDaily : freeWeekly;
    var weekly = !_isPro;
    if (uid == null) return CoachQuota(used: 0, limit: limit, weekly: weekly);
    try {
      final snap = await _usageRef(uid).get();
      final data = snap.data() ?? const <String, dynamic>{};
      final period = data['period']?.toString();
      final isWeek = period == null ? weekly : period == 'week';
      final fresh = isWeek
          ? data['weekKey']?.toString() == weekKeyOf(now)
          : isTodayKey(data['date']?.toString(), now);
      final used = fresh ? (data['used'] as num?)?.toInt() ?? 0 : 0;
      limit = (data['limit'] as num?)?.toInt() ?? limit;
      weekly = isWeek;
      return CoachQuota(used: used, limit: limit, weekly: weekly);
    } catch (_) {
      // Never block on a failed read.
      return CoachQuota(used: 0, limit: limit, weekly: weekly);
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
    if (!_isPro) return const CoachResult(null, error: 'limit');

    final state = await quota();
    if (!state.canGenerate) return const CoachResult(null, error: 'limit');

    final context = await _trainingContext(uid);
    context['schedule'] = WorkoutSchedule.promptLine();
    // top-lifts-coach-v1: history na ho to user ki chuni hui exercises kaafi hain.
    final picks = TopLifts.exercises();
    context['favourites'] = picks.map((e) => '${e.id}=${e.name}').join(', ');
    if ((context['history'] as String).isEmpty && picks.isEmpty) {
      return const CoachResult(null, error: 'no_history');
    }

    final prompt = _buildPrompt(context);
    final response = await _ai.completeJson(task: 'coach', prompt: prompt);
    final raw = response.text;
    if (raw == null) {
      return CoachResult(
        null,
        error: response.isQuota ? 'limit' : 'offline',
        resetAt: response.quota?.resetAt,
      );
    }

    final plan = _parsePlan(raw);
    if (plan == null) return const CoachResult(null, error: 'invalid');

    // The Worker already counted this generation (and refunds a failed AI
    // call), so there is nothing to consume on the client.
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
        .map((entry) =>
            '${entry.key}: ${entry.value.map((e) => '${e.id}=${e.name}').join(', ')}')
        .join('\n');

    return '''
You are FitGenie's strength coach. Build ONE safe workout for today.

USER
• Goal: ${context['goal']}
${context["schedule"] ?? ""}
• Level: ${context['level']}
• Equipment: ${context['equipment']}
• Recently trained muscles: ${context['muscles'].isEmpty ? 'none logged' : context['muscles']}

LAST 14 DAYS
${(context['history'] as String).isEmpty ? 'No workouts logged yet' : context['history']}

FAVOURITE EXERCISES (the user's own picks)
${((context['favourites'] as String?) ?? '').isEmpty ? 'none' : context['favourites']}

RULES
• Use ONLY exercise ids from the catalog below. Never invent ids.
• If a scheduled session for today is listed under USER, build that session. If it says rest day, set restDay true.
• If FAVOURITE EXERCISES are listed, include them in the workout and add 1-3 complementary exercises from the catalog.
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
