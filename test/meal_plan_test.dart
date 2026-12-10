import 'package:fitgenie/data/desi_meals_data.dart';
import 'package:fitgenie/domain/meal_plan_builder.dart';
import 'package:fitgenie/domain/nutrition_gaps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildSampleMeals', () {
    test('picks one dish per slot from the matching pool', () {
      final meals = buildSampleMeals(
        caloriesGoal: 2000,
        proteinGoal: 120,
        pool: DesiMealsData.all,
      );
      expect(meals.length, kMealCalorieSplit.length);
      for (final meal in meals) {
        expect(DesiMealsData.byType(meal.mealType), contains(meal));
      }
    });

    test('is deterministic for the same goals', () {
      final a = buildSampleMeals(
          caloriesGoal: 2500, proteinGoal: 150, pool: DesiMealsData.all);
      final b = buildSampleMeals(
          caloriesGoal: 2500, proteinGoal: 150, pool: DesiMealsData.all);
      expect(a.map((m) => m.id), b.map((m) => m.id));
    });

    test('a higher calorie goal picks at least as many calories', () {
      int total(int goal) => buildSampleMeals(
            caloriesGoal: goal,
            proteinGoal: 100,
            pool: DesiMealsData.all,
          ).fold(0, (sum, m) => sum + m.calories);
      expect(total(2800), greaterThanOrEqualTo(total(1600)));
    });

    test('empty pool yields no meals', () {
      expect(
          buildSampleMeals(
              caloriesGoal: 2000, proteinGoal: 100, pool: const []),
          isEmpty);
    });
  });

  group('pickSwap', () {
    test('returns a different dish of the same slot', () {
      final current = DesiMealsData.byType('lunch').first;
      final swap = pickSwap(
        mealType: 'lunch',
        currentName: current.name,
        pool: DesiMealsData.all,
      );
      expect(swap, isNotNull);
      expect(swap!.name, isNot(current.name));
      expect(swap.mealType, 'lunch');
    });

    test('picks the closest calories', () {
      final swap = pickSwap(
        mealType: 'dinner',
        currentName: 'Chicken Tikka (250 g) + salad', // 400 kcal
        pool: DesiMealsData.all,
      );
      expect(swap, isNotNull);
      expect(swap!.calories, closeTo(400, 60));
    });
  });

  group('findNutrientGap', () {
    NutrientGap? gap({
      int protein = 180,
      int proteinGoal = 180,
      int calories = 2400,
      int caloriesGoal = 2400,
    }) =>
        findNutrientGap(
          calories: calories,
          protein: protein,
          carbs: 250,
          fats: 70,
          caloriesGoal: caloriesGoal,
          proteinGoal: proteinGoal,
          carbsGoal: 250,
          fatsGoal: 70,
          pool: DesiMealsData.all,
        );

    test('null when all macros are on track', () {
      expect(gap(), isNull);
    });

    test('protein is reported before calories', () {
      final result = gap(protein: 60, calories: 1200);
      expect(result, isNotNull);
      expect(result!.kind, 'protein');
      expect(result.amount, 120);
      expect(result.food, isNotEmpty);
    });

    test('a small gap below the threshold is ignored', () {
      // 10 g short of 180 g = 5.5% -> no hint.
      expect(gap(protein: 170), isNull);
    });

    test('suggests a protein-dense food', () {
      final result = findNutrientGap(
        calories: 2200,
        protein: 60,
        carbs: 250,
        fats: 70,
        caloriesGoal: 2400,
        proteinGoal: 180,
        carbsGoal: 250,
        fatsGoal: 70,
        pool: DesiMealsData.all,
      );
      final food = DesiMealsData.byName(result!.food)!;
      expect(food.protein / food.calories, greaterThan(0.08));
    });
  });
}
