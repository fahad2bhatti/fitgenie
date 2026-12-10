// lib/domain/nutrition_gaps.dart
//
// Pro nutrient-gap hint: compares today's log with the goals and names one
// concrete desi food that would close the biggest gap. Pure and testable.

import '../data/desi_meals_data.dart';

class NutrientGap {
  /// 'protein' | 'calories' | 'carbs' | 'fats'
  final String kind;
  final int amount;
  final String food;

  const NutrientGap({
    required this.kind,
    required this.amount,
    required this.food,
  });
}

/// Smallest gap worth mentioning, as a share of the goal.
const double kGapThreshold = 0.15;

/// Picks the most useful gap of the day, or null when everything is on track.
NutrientGap? findNutrientGap({
  required int calories,
  required int protein,
  required int carbs,
  required int fats,
  required int caloriesGoal,
  required int proteinGoal,
  required int carbsGoal,
  required int fatsGoal,
  required List<DesiMeal> pool,
}) {
  final gaps = <NutrientGap>[];

  void consider(
    String kind,
    int current,
    int goal,
    int Function(DesiMeal) valueOf,
  ) {
    if (goal <= 0) return;
    final missing = goal - current;
    if (missing <= 0) return;
    if (missing / goal < kGapThreshold) return;
    final food = _bestFood(pool, valueOf);
    if (food == null) return;
    gaps.add(NutrientGap(kind: kind, amount: missing, food: food.name));
  }

  // Protein first: it matters most for the goal.
  consider('protein', protein, proteinGoal, (m) => m.protein);
  consider('calories', calories, caloriesGoal, (m) => m.calories);
  consider('carbs', carbs, carbsGoal, (m) => m.carbs);
  consider('fats', fats, fatsGoal, (m) => m.fats);

  if (gaps.isEmpty) return null;

  // Order: protein > calories > carbs > fats.
  const priority = {'protein': 0, 'calories': 1, 'carbs': 2, 'fats': 3};
  gaps.sort((a, b) => priority[a.kind]!.compareTo(priority[b.kind]!));
  return gaps.first;
}

/// Best single dish for a macro: most grams per 100 kcal, so the suggestion
/// does not blow the calorie budget.
DesiMeal? _bestFood(
  List<DesiMeal> pool,
  int Function(DesiMeal) valueOf,
) {
  DesiMeal? best;
  double bestScore = 0;
  for (final meal in pool) {
    final value = valueOf(meal);
    if (value <= 0 || meal.calories <= 0) continue;
    final score = value / meal.calories * 100;
    if (score > bestScore) {
      bestScore = score;
      best = meal;
    }
  }
  return best;
}
