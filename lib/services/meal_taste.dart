// lib/services/meal_taste.dart
// meal-taste-genie-v1
//
// What the user usually eats, picked in the meals wizard. Stored on the
// device (Hive settings box), one entry per signed-in user.

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../core/hive_boxes.dart';
import '../data/desi_meals_data.dart';

class MealTaste {
  MealTaste._();

  static const List<String> slots = ['breakfast', 'lunch', 'dinner', 'snacks'];

  static String get _key =>
      'meal_taste_v1_${FirebaseAuth.instance.currentUser?.uid ?? 'anon'}';

  /// slot -> picked dish ids.
  static Map<String, List<String>> load() {
    try {
      final raw = HiveBoxes.settingsBox.get(_key);
      if (raw is Map) {
        return {
          for (final e in raw.entries)
            e.key.toString(): e.value is List
                ? (e.value as List).map((x) => x.toString()).toList()
                : <String>[],
        };
      }
    } catch (e) {
      debugPrint('MealTaste load failed: $e');
    }
    return {};
  }

  static Future<void> save(Map<String, List<String>> data) async {
    try {
      await HiveBoxes.settingsBox.put(_key, data);
    } catch (e) {
      debugPrint('MealTaste save failed: $e');
    }
  }

  static Set<String> ids() => {for (final list in load().values) ...list};

  static bool get isEmpty => ids().isEmpty;

  /// One line for the AI prompt, empty when nothing is picked.
  static String promptLine() {
    final data = load();
    if (data.isEmpty) return '';
    final byId = {for (final m in DesiMealsData.all) m.id: m.name};
    final parts = <String>[];
    for (final slot in slots) {
      final names = (data[slot] ?? const <String>[])
          .map((id) => byId[id])
          .whereType<String>()
          .toList();
      if (names.isNotEmpty) parts.add('$slot: ${names.join(', ')}');
    }
    if (parts.isEmpty) return '';
    return '• Favourite dishes (use these when they fit): ${parts.join('; ')}';
  }
}
