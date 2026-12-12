// lib/services/top_lifts.dart
// top-lifts-v1
//
// The user's top 3 exercises, picked in the wizard. Stored on the device
// (Hive settings box), one list per signed-in user.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/hive_boxes.dart';
import '../data/exercise_data.dart';

class TopLifts {
  TopLifts._();

  static const int max = 3;

  static String get _key =>
      'top_lifts_v1_${FirebaseAuth.instance.currentUser?.uid ?? 'anon'}';

  static List<String> ids() {
    try {
      final raw = HiveBoxes.settingsBox.get(_key);
      if (raw is List) return raw.map((e) => e.toString()).toList();
    } catch (e) {
      debugPrint('TopLifts load failed: $e');
    }
    return [];
  }

  static Future<void> save(List<String> ids) async {
    try {
      await HiveBoxes.settingsBox.put(_key, ids.take(max).toList());
    } catch (e) {
      debugPrint('TopLifts save failed: $e');
    }
  }

  /// Picked exercises in the order chosen (ids that no longer exist are skipped).
  static List<Exercise> exercises() {
    final all = ExerciseData.getAllExercises();
    final result = <Exercise>[];
    for (final id in ids()) {
      for (final e in all) {
        if (e.id == id) {
          result.add(e);
          break;
        }
      }
    }
    return result;
  }
}
