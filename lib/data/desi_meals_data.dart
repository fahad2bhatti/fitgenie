// lib/data/desi_meals_data.dart
//
// Real desi/Pakistani meal options with rough macros per serving. Used as the
// offline sample plan, the AI fallback and the "swap this meal" pool. Values
// are estimates for planning, not lab data.

class DesiMeal {
  final String id;
  final String name;
  final String mealType; // breakfast | lunch | dinner | snacks
  final int calories;
  final int protein;
  final int carbs;
  final int fats;

  /// 'veg' when the dish is vegetarian, 'nonveg' otherwise.
  final String diet;

  const DesiMeal({
    required this.id,
    required this.name,
    required this.mealType,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    this.diet = 'nonveg',
  });
}

class DesiMealsData {
  DesiMealsData._();

  static const List<DesiMeal> all = [
    // ---------------- Breakfast ----------------
    DesiMeal(
        id: 'b_anda_paratha',
        name: 'Anda Paratha (1 egg + 1 paratha)',
        mealType: 'breakfast',
        calories: 380,
        protein: 14,
        carbs: 38,
        fats: 19),
    DesiMeal(
        id: 'b_halwa_puri',
        name: 'Halwa Puri (small plate)',
        mealType: 'breakfast',
        calories: 520,
        protein: 8,
        carbs: 64,
        fats: 26,
        diet: 'veg'),
    DesiMeal(
        id: 'b_chana_chat',
        name: 'Chana Chaat (1 bowl)',
        mealType: 'breakfast',
        calories: 260,
        protein: 12,
        carbs: 38,
        fats: 6,
        diet: 'veg'),
    DesiMeal(
        id: 'b_omelette_toast',
        name: 'Masala Omelette (2 eggs) + 2 toast',
        mealType: 'breakfast',
        calories: 340,
        protein: 20,
        carbs: 26,
        fats: 17),
    DesiMeal(
        id: 'b_dahi_paratha',
        name: 'Dahi + 1 paratha',
        mealType: 'breakfast',
        calories: 320,
        protein: 13,
        carbs: 36,
        fats: 14,
        diet: 'veg'),
    DesiMeal(
        id: 'b_oats_doodh',
        name: 'Doodh Oats with dates',
        mealType: 'breakfast',
        calories: 300,
        protein: 13,
        carbs: 44,
        fats: 8,
        diet: 'veg'),
    DesiMeal(
        id: 'b_lassi_roti',
        name: 'Lassi + 2 roti with saag',
        mealType: 'breakfast',
        calories: 400,
        protein: 14,
        carbs: 52,
        fats: 14,
        diet: 'veg'),
    DesiMeal(
        id: 'b_aloo_poori',
        name: 'Aloo ki bhujia + 2 poori',
        mealType: 'breakfast',
        calories: 470,
        protein: 9,
        carbs: 58,
        fats: 23,
        diet: 'veg'),

    // ---------------- Lunch ----------------
    DesiMeal(
        id: 'l_chicken_biryani',
        name: 'Chicken Biryani (1 plate)',
        mealType: 'lunch',
        calories: 620,
        protein: 32,
        carbs: 72,
        fats: 22),
    DesiMeal(
        id: 'l_dal_chawal',
        name: 'Dal + 1 cup rice + salad',
        mealType: 'lunch',
        calories: 440,
        protein: 18,
        carbs: 68,
        fats: 9,
        diet: 'veg'),
    DesiMeal(
        id: 'l_chicken_karahi',
        name: 'Chicken Karahi (1 bowl) + 2 roti',
        mealType: 'lunch',
        calories: 610,
        protein: 38,
        carbs: 48,
        fats: 28),
    DesiMeal(
        id: 'l_aloo_gosht',
        name: 'Aloo Gosht + 2 roti',
        mealType: 'lunch',
        calories: 580,
        protein: 30,
        carbs: 52,
        fats: 26),
    DesiMeal(
        id: 'l_chana_masala',
        name: 'Chana Masala + 2 roti',
        mealType: 'lunch',
        calories: 480,
        protein: 20,
        carbs: 62,
        fats: 14,
        diet: 'veg'),
    DesiMeal(
        id: 'l_grilled_chicken',
        name: 'Grilled chicken breast (200 g) + salad',
        mealType: 'lunch',
        calories: 330,
        protein: 46,
        carbs: 10,
        fats: 11),
    DesiMeal(
        id: 'l_rajma_chawal',
        name: 'Rajma + rice',
        mealType: 'lunch',
        calories: 470,
        protein: 19,
        carbs: 74,
        fats: 8,
        diet: 'veg'),
    DesiMeal(
        id: 'l_fish_curry',
        name: 'Fish curry + 1 cup rice',
        mealType: 'lunch',
        calories: 430,
        protein: 32,
        carbs: 44,
        fats: 13),
    DesiMeal(
        id: 'l_chicken_shawarma',
        name: 'Chicken shawarma roll',
        mealType: 'lunch',
        calories: 480,
        protein: 26,
        carbs: 46,
        fats: 20),
    DesiMeal(
        id: 'l_daal_palak',
        name: 'Daal Palak + 2 roti',
        mealType: 'lunch',
        calories: 400,
        protein: 18,
        carbs: 54,
        fats: 11,
        diet: 'veg'),

    // ---------------- Dinner ----------------
    DesiMeal(
        id: 'd_tandoori_chicken',
        name: 'Tandoori chicken (2 pieces) + salad',
        mealType: 'dinner',
        calories: 420,
        protein: 42,
        carbs: 12,
        fats: 22),
    DesiMeal(
        id: 'd_vegetable_curry',
        name: 'Mixed vegetable curry + 2 roti',
        mealType: 'dinner',
        calories: 380,
        protein: 12,
        carbs: 48,
        fats: 15,
        diet: 'veg'),
    DesiMeal(
        id: 'd_nihari',
        name: 'Beef Nihari (small bowl) + 1 roti',
        mealType: 'dinner',
        calories: 540,
        protein: 30,
        carbs: 40,
        fats: 28),
    DesiMeal(
        id: 'd_chicken_pulao',
        name: 'Chicken Pulao (1 plate)',
        mealType: 'dinner',
        calories: 560,
        protein: 28,
        carbs: 66,
        fats: 20),
    DesiMeal(
        id: 'd_moong_dal',
        name: 'Moong Dal + 1 roti + salad',
        mealType: 'dinner',
        calories: 330,
        protein: 16,
        carbs: 46,
        fats: 8,
        diet: 'veg'),
    DesiMeal(
        id: 'd_keema_roti',
        name: 'Chicken Keema + 2 roti',
        mealType: 'dinner',
        calories: 520,
        protein: 34,
        carbs: 48,
        fats: 22),
    DesiMeal(
        id: 'd_grilled_fish',
        name: 'Grilled fish (200 g) + vegetables',
        mealType: 'dinner',
        calories: 350,
        protein: 38,
        carbs: 14,
        fats: 15),
    DesiMeal(
        id: 'd_bhindi',
        name: 'Bhindi masala + 2 roti',
        mealType: 'dinner',
        calories: 360,
        protein: 10,
        carbs: 44,
        fats: 15,
        diet: 'veg'),
    DesiMeal(
        id: 'd_chicken_tikka',
        name: 'Chicken tikka (250 g) + salad',
        mealType: 'dinner',
        calories: 400,
        protein: 44,
        carbs: 8,
        fats: 20),
    DesiMeal(
        id: 'd_dahi_chawal',
        name: 'Dahi + rice + salad',
        mealType: 'dinner',
        calories: 390,
        protein: 14,
        carbs: 60,
        fats: 9,
        diet: 'veg'),

    // ---------------- Snacks ----------------
    DesiMeal(
        id: 's_fruit_chat',
        name: 'Fruit chaat (1 bowl)',
        mealType: 'snacks',
        calories: 150,
        protein: 3,
        carbs: 34,
        fats: 1,
        diet: 'veg'),
    DesiMeal(
        id: 's_roasted_chana',
        name: 'Roasted chana (50 g)',
        mealType: 'snacks',
        calories: 180,
        protein: 9,
        carbs: 27,
        fats: 3,
        diet: 'veg'),
    DesiMeal(
        id: 's_dahi',
        name: 'Plain dahi (1 bowl)',
        mealType: 'snacks',
        calories: 120,
        protein: 8,
        carbs: 10,
        fats: 5,
        diet: 'veg'),
    DesiMeal(
        id: 's_whey_shake',
        name: 'Doodh + whey shake',
        mealType: 'snacks',
        calories: 220,
        protein: 26,
        carbs: 14,
        fats: 6,
        diet: 'veg'),
    DesiMeal(
        id: 's_samosa',
        name: 'Samosa (1)',
        mealType: 'snacks',
        calories: 260,
        protein: 5,
        carbs: 30,
        fats: 13,
        diet: 'veg'),
    DesiMeal(
        id: 's_chicken_roll',
        name: 'Chicken roll (small)',
        mealType: 'snacks',
        calories: 320,
        protein: 16,
        carbs: 34,
        fats: 13),
    DesiMeal(
        id: 's_boiled_eggs',
        name: '2 boiled eggs',
        mealType: 'snacks',
        calories: 155,
        protein: 13,
        carbs: 1,
        fats: 11),
    DesiMeal(
        id: 's_makhana',
        name: 'Roasted makhana (30 g)',
        mealType: 'snacks',
        calories: 110,
        protein: 4,
        carbs: 20,
        fats: 2,
        diet: 'veg'),
    DesiMeal(
        id: 's_dates_almonds',
        name: 'Dates (2) + almonds (10)',
        mealType: 'snacks',
        calories: 190,
        protein: 5,
        carbs: 22,
        fats: 10,
        diet: 'veg'),
  ];

  static List<DesiMeal> byType(String mealType) =>
      all.where((m) => m.mealType == mealType).toList();

  static DesiMeal? byName(String name) {
    for (final meal in all) {
      if (meal.name == name) return meal;
    }
    return null;
  }

  static List<DesiMeal> byId(String id) =>
      all.where((m) => m.id == id).toList();
}
