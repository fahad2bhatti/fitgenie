// lib/services/workout_schedule.dart
// workout-schedule-v1
//
// The user's weekly routine (which weekday is rest / push / pull ...).
// Hive is the cache, users/{uid}.workoutSchedule is the cloud copy.
// Until the user customises it, the app default split is used.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/hive_boxes.dart';
import '../core/language_provider.dart';
import '../data/workout_plans_data.dart';

class WorkoutSchedule {
  WorkoutSchedule._();

  static const List<String> types = [
    'rest',
    'push',
    'pull',
    'legs',
    'upper',
    'lower',
    'full_body',
    'arms',
    'cardio_core',
  ];

  /// Same split the app used before routines existed.
  static const Map<int, String> defaults = {
    1: 'push',
    2: 'pull',
    3: 'legs',
    4: 'upper',
    5: 'full_body',
    6: 'cardio_core',
    7: 'rest',
  };

  static const List<String> _dayEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const List<String> _dayUr = [
    'Peer',
    'Mangal',
    'Budh',
    'Jumeraat',
    'Juma',
    'Hafta',
    'Itwaar',
  ];

  static bool get _en => LanguageProvider().isEnglish;
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;
  static String get _key => 'workout_schedule_v1_${_uid ?? 'anon'}';

  static Map<String, dynamic>? _raw() {
    try {
      final r = HiveBoxes.settingsBox.get(_key);
      if (r is Map) return Map<String, dynamic>.from(r);
    } catch (_) {}
    return null;
  }

  static bool get asked => _raw()?['asked'] == true;
  static bool get customized => _raw()?['customized'] == true;

  static int get weekStart {
    final v = _raw()?['weekStart'];
    return v is int && v >= 1 && v <= 7 ? v : 1;
  }

  static Map<int, String> days() {
    final out = Map<int, String>.from(defaults);
    final raw = _raw();
    if (raw == null || raw['customized'] != true) return out;
    final d = raw['days'];
    if (d is Map) {
      d.forEach((k, v) {
        final day = int.tryParse(k.toString());
        final type = v.toString();
        if (day != null && day >= 1 && day <= 7 && types.contains(type)) {
          out[day] = type;
        }
      });
    }
    return out;
  }

  static String typeFor(int weekday) => days()[weekday] ?? 'rest';
  static String todayType() => typeFor(DateTime.now().weekday);

  static Future<void> save({
    required int weekStart,
    required Map<int, String> days,
  }) async {
    final payload = {
      'weekStart': weekStart,
      'days': {for (final e in days.entries) '${e.key}': e.value},
    };
    try {
      await HiveBoxes.settingsBox.put(
        _key,
        {...payload, 'asked': true, 'customized': true},
      );
    } catch (e) {
      debugPrint('WorkoutSchedule save failed: $e');
    }
    final uid = _uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
          {'workoutSchedule': payload},
          SetOptions(merge: true)).timeout(const Duration(seconds: 6));
    } catch (e) {
      debugPrint('WorkoutSchedule cloud save failed: $e');
    }
  }

  /// User skipped: do not ask again, keep the default split.
  static Future<void> skip() async {
    try {
      await HiveBoxes.settingsBox
          .put(_key, {'asked': true, 'customized': false});
    } catch (_) {}
  }

  /// New phone: pull the saved routine from the cloud (if any).
  static Future<void> restoreFromCloud() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get()
          .timeout(const Duration(seconds: 3));
      final ws = snap.data()?['workoutSchedule'];
      if (ws is Map) {
        final d = ws['days'];
        await HiveBoxes.settingsBox.put(_key, {
          'weekStart': (ws['weekStart'] as num?)?.toInt() ?? 1,
          'days': d is Map
              ? {
                  for (final e in d.entries)
                    e.key.toString(): e.value.toString()
                }
              : <String, String>{},
          'asked': true,
          'customized': true,
        });
      }
    } catch (e) {
      debugPrint('WorkoutSchedule restore failed: $e');
    }
  }

  static WorkoutPlan? planFor(String type) {
    switch (type) {
      case 'push':
        return WorkoutPlansData.pushDay;
      case 'pull':
        return WorkoutPlansData.pullDay;
      case 'legs':
        return WorkoutPlansData.legDay;
      case 'upper':
        return WorkoutPlansData.upperBody;
      case 'lower':
        return WorkoutPlansData.lowerBody;
      case 'full_body':
        return WorkoutPlansData.fullBody;
      case 'arms':
        return WorkoutPlansData.armsDay;
      case 'cardio_core':
        return WorkoutPlansData.cardioCore;
      default:
        return null;
    }
  }

  static WorkoutPlan? todaysPlan() {
    if (!customized) return WorkoutPlansData.getTodaysPlan();
    return planFor(todayType());
  }

  static Map<String, String> todayInfo() {
    if (!customized) return WorkoutPlansData.getTodayInfo();
    final wd = DateTime.now().weekday;
    final type = typeFor(wd);
    final plan = planFor(type);
    return {
      'day': _dayEn[wd - 1],
      'type': plan?.name ?? 'Rest',
      'emoji': plan?.emoji ?? '',
      'tag': type == 'rest' ? 'rest' : type,
    };
  }

  /// Lines for the AI coach prompt (empty until the user sets a routine).
  static String promptLine() {
    if (!customized) return '';
    final type = todayType();
    final plan = planFor(type);
    final rest = [
      for (final e in days().entries)
        if (e.value == 'rest') _dayEn[e.key - 1],
    ];
    final today = plan == null
        ? 'rest day'
        : '${plan.name} (${plan.targetMuscles.join(', ')})';
    return "• Scheduled session today: $today\n"
        "• Weekly rest days: ${rest.isEmpty ? 'none' : rest.join(', ')}";
  }

  // ---- labels ----
  static String dayName(int weekday) => (_en ? _dayEn : _dayUr)[weekday - 1];

  static String shortDay(int weekday) => _dayEn[weekday - 1].substring(0, 1);

  static String label(String type) {
    switch (type) {
      case 'rest':
        return _en ? 'Rest day' : 'Aaram ka din';
      case 'push':
        return 'Push';
      case 'pull':
        return 'Pull';
      case 'legs':
        return 'Legs';
      case 'upper':
        return 'Upper body';
      case 'lower':
        return 'Lower body';
      case 'full_body':
        return 'Full body';
      case 'arms':
        return 'Arms';
      case 'cardio_core':
        return 'Cardio + Core';
      default:
        return type;
    }
  }

  static String shortLabel(String type) {
    switch (type) {
      case 'rest':
        return _en ? 'Rest' : 'Aaram';
      case 'push':
        return 'Push';
      case 'pull':
        return 'Pull';
      case 'legs':
        return 'Legs';
      case 'upper':
        return 'Upper';
      case 'lower':
        return 'Lower';
      case 'full_body':
        return 'Full';
      case 'arms':
        return 'Arms';
      case 'cardio_core':
        return 'Cardio';
      default:
        return type;
    }
  }
}
