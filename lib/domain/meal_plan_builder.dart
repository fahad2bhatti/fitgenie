// lib/domain/meal_plan_builder.dart
//
// Pure helper that builds the free sample full-day plan (and the offline
// fallback for Pro) from the desi meal pool. No AI, fully deterministic.

import '../data/desi_meals_data.dart';

/// Calorie split of the day per meal slot.
const Map<String, double> kMealCalorieSplit = {
  'breakfast': 0.25,
  'lunch': 0.35,
  'dinner': 0.30,
  'snacks': 0.10,
};

/// Picks one dish per slot that best matches the calorie target while
/// preferring more protein. Same inputs always give the same plan.
List<DesiMeal> buildSampleMeals({
  required int caloriesGoal,
  required int proteinGoal,
  required List<DesiMeal> pool,
  Set<String> preferredIds = const {},
}) {
  final result = <DesiMeal>[];
  final slotTargets = <String, int>{
    for (final entry in kMealCalorieSplit.entries)
      entry.key: (caloriesGoal * entry.value).round(),
  };
  // Protein is spread over the day roughly like calories.
  final proteinShare = proteinGoal / 4;

  for (final slot in kMealCalorieSplit.keys) {
    var options = pool.where((m) => m.mealType == slot).toList();
    if (options.isEmpty) continue;
    final liked = options.where((m) => preferredIds.contains(m.id)).toList();
    if (liked.isNotEmpty) options = liked;
    final target = slotTargets[slot]!;

    DesiMeal best = options.first;
    double bestScore = double.infinity;
    for (final meal in options) {
      final calorieGap = (meal.calories - target).abs() / 100.0;
      final proteinGap = (meal.protein - proteinShare).abs() / 10.0;
      final score = calorieGap + proteinGap * 0.6;
      if (score < bestScore) {
        bestScore = score;
        best = meal;
      }
    }
    result.add(best);
  }
  return result;
}

/// Alternative dish for "swap this meal": same slot, different id, closest
/// calories. Returns null when the slot has only one option.
DesiMeal? pickSwap({
  required String mealType,
  required String currentName,
  required List<DesiMeal> pool,
}) {
  final options = pool
      .where((m) => m.mealType == mealType && m.name != currentName)
      .toList();
  if (options.isEmpty) return null;
  DesiMeal? current;
  for (final meal in pool) {
    if (meal.name == currentName) {
      current = meal;
      break;
    }
  }
  final targetCalories = current?.calories ?? options.first.calories;

  options.sort((a, b) {
    final diff = (a.calories - targetCalories).abs() -
        (b.calories - targetCalories).abs();
    if (diff != 0) return diff;
    return a.id.compareTo(b.id); // stable + deterministic
  });
  return options.first;
}
