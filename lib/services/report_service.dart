// lib/services/report_service.dart
//
// Weekly progress report (Pro). Everything is computed locally from Firestore;
// the only AI call is the one-suggestion "next week" line, cached per ISO week
// in users/{uid}/reports/{yyyy-Www} so reopening costs nothing.
//
// The Worker enforces the weekly limit server-side (`task: 'report'`: Pro 1 per
// ISO week, free 0) and returns 429 with a reset time. The cache below stays as
// a no-re-bill guarantee for reopening the screen.

import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/exercise_data.dart';
import '../domain/lift_math.dart';
import '../domain/progress_analytics.dart';
import '../domain/quota_rules.dart';
import 'ai_service.dart';

class WeeklyReportData {
  final DateTime weekStart;
  final int workouts;
  final double totalVolume;
  final int totalSets;
  final List<MuscleVolume> muscles;
  final int daysLogged;
  final int daysOnTarget;
  final int avgCalories;
  final int avgProtein;
  final String? suggestion;
  final List<TrendPoint> bodyWeight;

  const WeeklyReportData({
    required this.weekStart,
    required this.workouts,
    required this.totalVolume,
    required this.totalSets,
    required this.muscles,
    required this.daysLogged,
    required this.daysOnTarget,
    required this.avgCalories,
    required this.avgProtein,
    this.suggestion,
    this.bodyWeight = const [],
  });

  int get adherence =>
      adherencePercent(daysOnTarget: daysOnTarget, daysLogged: daysLogged);
}

class ReportService {
  ReportService._();
  static final ReportService instance = ReportService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AIService _ai = AIService();

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  /// Monday 00:00 of this week.
  DateTime get weekStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
  }

  Future<WeeklyReportData> loadWeek([DateTime? start]) async {
    final uid = _uid;
    final week = start ?? weekStart;
    final weekEnd = week.add(const Duration(days: 7));
    if (uid == null) {
      return WeeklyReportData(
        weekStart: week,
        workouts: 0,
        totalVolume: 0,
        totalSets: 0,
        muscles: const [],
        daysLogged: 0,
        daysOnTarget: 0,
        avgCalories: 0,
        avgProtein: 0,
      );
    }

    var workouts = 0;
    var totalSets = 0;
    double volume = 0;
    final rows = <({String muscle, double volume, int sets})>[];

    try {
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('workouts')
          .where('startedAt', isGreaterThanOrEqualTo: Timestamp.fromDate(week))
          .where('startedAt', isLessThan: Timestamp.fromDate(weekEnd))
          .get();
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['status'] == 'active') continue;
        workouts++;
        final sets = ((data['sets'] as List?) ?? const [])
            .whereType<Map>()
            .map((s) => SetLog.fromMap(Map<String, dynamic>.from(s)))
            .toList();
        totalSets += sets.length;
        for (final set in sets) {
          final setVolume = set.volume;
          volume += setVolume;
          rows.add((
            muscle: _muscleOf(set.exercise),
            volume: setVolume,
            sets: 1,
          ));
        }
      }
    } catch (e) {
      debugPrint('Report workouts read failed: $e');
    }

    var daysLogged = 0;
    var daysOnTarget = 0;
    var caloriesSum = 0;
    var proteinSum = 0;
    var caloriesGoal = 2000;
    var proteinGoal = 100;

    try {
      final goals = await _db
          .collection('users')
          .doc(uid)
          .collection('goals')
          .doc('main')
          .get();
      final g = goals.data() ?? const <String, dynamic>{};
      caloriesGoal = (g['caloriesGoal'] as num?)?.toInt() ?? 2000;
      proteinGoal = (g['proteinGoal'] as num?)?.toInt() ?? 100;

      for (var i = 0; i < 7; i++) {
        final day = week.add(Duration(days: i));
        if (day.isAfter(DateTime.now())) break;
        final doc = await _db
            .collection('users')
            .doc(uid)
            .collection('dailyLogs')
            .doc(dayKeyOf(day))
            .get();
        final data = doc.data();
        if (data == null) continue;
        final calories = (data['calories'] as num?)?.toInt() ?? 0;
        final protein = (data['protein'] as num?)?.toInt() ?? 0;
        if (calories <= 0 && protein <= 0) continue;
        daysLogged++;
        caloriesSum += calories;
        proteinSum += protein;
        final calorieOk =
            (calories - caloriesGoal).abs() <= (caloriesGoal * 0.1).round();
        if (calorieOk && protein >= proteinGoal) daysOnTarget++;
      }
    } catch (e) {
      debugPrint('Report nutrition read failed: $e');
    }

    final bodyWeight = <TrendPoint>[];
    try {
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('weightLogs')
          .orderBy('date')
          .limit(60)
          .get();
      for (final doc in snap.docs) {
        final data = doc.data();
        final raw = data['date'] ?? data['timestamp'] ?? data['createdAt'];
        final weight = (data['weight'] as num?)?.toDouble();
        DateTime? at;
        if (raw is Timestamp) at = raw.toDate();
        if (raw is String) at = DateTime.tryParse(raw);
        if (at == null || weight == null) continue;
        bodyWeight.add(TrendPoint(at, weight));
      }
    } catch (e) {
      debugPrint('Report weight read failed: $e');
    }

    return WeeklyReportData(
      weekStart: week,
      workouts: workouts,
      totalVolume: volume,
      totalSets: totalSets,
      muscles: aggregateVolume(rows),
      daysLogged: daysLogged,
      daysOnTarget: daysOnTarget,
      avgCalories: daysLogged == 0 ? 0 : (caloriesSum / daysLogged).round(),
      avgProtein: daysLogged == 0 ? 0 : (proteinSum / daysLogged).round(),
      bodyWeight: bodyWeight,
    );
  }

  /// Estimated-1RM trend per lift from the last [workoutLimit] workouts.
  Future<Map<String, List<TrendPoint>>> strengthTrends(
      {int workoutLimit = 60}) async {
    final uid = _uid;
    if (uid == null) return {};
    final sessions = <String, List<SessionPerformance>>{};
    try {
      final snap = await _db
          .collection('users')
          .doc(uid)
          .collection('workouts')
          .orderBy('startedAt', descending: true)
          .limit(workoutLimit)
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
        final byExercise = <String, List<SetLog>>{};
        for (final set in sets) {
          if (set.exercise.isEmpty) continue;
          (byExercise[set.exercise] ??= []).add(set);
        }
        byExercise.forEach((name, list) {
          final perf = SessionPerformance.fromSets(startedAt.toDate(), list);
          if (perf != null) (sessions[name] ??= []).add(perf);
        });
      }
    } catch (e) {
      debugPrint('Strength trend read failed: $e');
      return {};
    }

    final result = <String, List<TrendPoint>>{};
    sessions.forEach((name, list) {
      final points = strengthTrend(list);
      if (points.isNotEmpty) result[name] = points;
    });
    // Most-trained lifts first.
    final ordered = result.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    return {for (final e in ordered) e.key: e.value};
  }

  String _muscleOf(String exerciseName) {
    for (final ex in ExerciseData.getAllExercises()) {
      if (ex.name == exerciseName) return ex.bodyPart;
    }
    return 'Other';
  }

  DocumentReference<Map<String, dynamic>> _reportRef(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('reports')
      .doc(weekKeyOf(DateTime.now()));

  Future<String?> cachedSuggestion() async {
    final uid = _uid;
    if (uid == null) return null;
    try {
      final snap = await _reportRef(uid).get();
      final text = snap.data()?['suggestion'];
      return text is String && text.trim().isNotEmpty ? text.trim() : null;
    } catch (_) {
      return null;
    }
  }

  /// Last failure while generating the suggestion, for the screen's message.
  String? lastError; // 'limit' | 'offline'
  DateTime? lastResetAt;

  /// One AI suggestion per week, cached. Returns null when the Worker is down
  /// (nothing is consumed or lost) or the limit is used up; see [lastError].
  Future<String?> generateSuggestion() async {
    lastError = null;
    lastResetAt = null;
    final uid = _uid;
    if (uid == null) {
      lastError = 'offline';
      return null;
    }

    final cached = await cachedSuggestion();
    if (cached != null) return cached;

    final report = await loadWeek();
    final muscles = report.muscles
        .take(4)
        .map((m) => '${m.muscle} ${m.volume.round()}kg')
        .join(', ');
    final prompt = '''
You are FitGenie's coach writing ONE sentence of advice for next week.
This week: ${report.workouts} workouts, ${report.totalVolume.round()} kg volume
($muscles). Nutrition adherence: ${report.adherence}% of logged days.
Give one concrete, safe focus for next week. Plain text, max 25 words, no emoji,
no medical advice.
''';

    final response = await _ai.completeJson(task: 'report', prompt: prompt);
    final raw = response.text;
    if (raw == null) {
      lastError = response.isQuota ? 'limit' : 'offline';
      lastResetAt = response.quota?.resetAt;
      return null;
    }

    String text;
    try {
      var cleaned = raw.trim().replaceAll('```json', '').replaceAll('```', '');
      final start = cleaned.indexOf('{');
      if (start != -1) {
        final json =
            jsonDecode(cleaned.substring(start, cleaned.lastIndexOf('}') + 1));
        text = (json is Map ? (json['suggestion'] ?? '') : '').toString();
      } else {
        text = cleaned;
      }
    } catch (_) {
      text = raw;
    }
    text = text.trim();
    if (text.isEmpty) return null;
    if (text.length > 300) text = text.substring(0, 300);

    try {
      await _reportRef(uid).set({
        'week': weekKeyOf(DateTime.now()),
        'suggestion': text,
        'workouts': report.workouts,
        'volume': report.totalVolume,
        'adherence': report.adherence,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Report cache write failed: $e');
    }
    return text;
  }
}
