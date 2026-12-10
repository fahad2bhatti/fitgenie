// lib/services/meal_plan_service.dart
//
// Full-day desi meal plan. Pro: 2 AI generations a day + "swap this meal".
// Free: one local sample plan a day.
//
//   users/{uid}/mealPlans/{yyyy-MM-dd}  the plan
//   users/{uid}/usage/mealplan          { date, proUsed, sampleUsed }
//
// TODO(worker): the Cloudflare Worker is not in this repo. For server-side
// enforcement add a `task: 'mealplan'` branch (JSON output, ~700 token cap) and
// a transaction that increments `usage/mealplan` (Pro 2/day, free 0 AI calls)
// returning HTTP 402 when over. Until then the counters below enforce it.

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../data/desi_meals_data.dart';
import '../domain/meal_plan_builder.dart';
import '../domain/quota_rules.dart';
import 'ai_service.dart';
import 'pro_service.dart';

class MealPlanMeal {
  final String name;
  final String mealType;
  final String quantity;
  final int calories;
  final int protein;
  final int carbs;
  final int fats;

  const MealPlanMeal({
    required this.name,
    required this.mealType,
    required this.quantity,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'mealType': mealType,
        'quantity': quantity,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
      };

  factory MealPlanMeal.fromMap(Map<String, dynamic> map) => MealPlanMeal(
        name: (map['name'] ?? '').toString(),
        mealType: (map['mealType'] ?? 'lunch').toString(),
        quantity: (map['quantity'] ?? '1 serving').toString(),
        calories: (map['calories'] as num?)?.toInt() ?? 0,
        protein: (map['protein'] as num?)?.toInt() ?? 0,
        carbs: (map['carbs'] as num?)?.toInt() ?? 0,
        fats: (map['fats'] as num?)?.toInt() ?? 0,
      );

  MealPlanMeal copyWith({
    String? name,
    String? quantity,
    int? calories,
    int? protein,
    int? carbs,
    int? fats,
  }) =>
      MealPlanMeal(
        name: name ?? this.name,
        mealType: mealType,
        quantity: quantity ?? this.quantity,
        calories: calories ?? this.calories,
        protein: protein ?? this.protein,
        carbs: carbs ?? this.carbs,
        fats: fats ?? this.fats,
      );
}

class MealPlan {
  final List<MealPlanMeal> meals;
  final int targetCalories;
  final int targetProtein;
  final String source; // 'ai' | 'sample'

  const MealPlan({
    required this.meals,
    required this.targetCalories,
    required this.targetProtein,
    required this.source,
  });

  int get calories => meals.fold(0, (total, m) => total + m.calories);
  int get protein => meals.fold(0, (total, m) => total + m.protein);

  List<MealPlanMeal> mealsOf(String mealType) =>
      meals.where((m) => m.mealType == mealType).toList();

  Map<String, dynamic> toMap() => {
        'meals': meals.map((m) => m.toMap()).toList(),
        'targetCalories': targetCalories,
        'targetProtein': targetProtein,
        'source': source,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory MealPlan.fromMap(Map<String, dynamic> map) => MealPlan(
        meals: ((map['meals'] as List?) ?? const [])
            .whereType<Map>()
            .map((m) => MealPlanMeal.fromMap(Map<String, dynamic>.from(m)))
            .toList(),
        targetCalories: (map['targetCalories'] as num?)?.toInt() ?? 2000,
        targetProtein: (map['targetProtein'] as num?)?.toInt() ?? 100,
        source: (map['source'] ?? 'sample').toString(),
      );

  MealPlan withMeals(List<MealPlanMeal> next) => MealPlan(
        meals: next,
        targetCalories: targetCalories,
        targetProtein: targetProtein,
        source: source,
      );
}

class MealPlanQuota {
  final int used;
  final int limit;

  const MealPlanQuota({required this.used, required this.limit});

  int get left {
    final l = limit - used;
    return l < 0 ? 0 : l;
  }

  bool get canGenerate => left > 0;
}

class MealPlanResult {
  final MealPlan? plan;
  final String? error; // 'limit' | 'offline' | 'invalid'

  const MealPlanResult(this.plan, {this.error});
}

class MealPlanService {
  MealPlanService._();
  static final MealPlanService instance = MealPlanService._();

  static const int proDaily = 2;
  static const int freeDaily = 1;

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final AIService _ai = AIService();

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  bool get _isPro => ProService.instance.isPro;

  DocumentReference<Map<String, dynamic>> _planRef(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('mealPlans')
      .doc(dayKeyOf(DateTime.now()));

  DocumentReference<Map<String, dynamic>> _usageRef(String uid) =>
      _db.collection('users').doc(uid).collection('usage').doc('mealplan');

  Future<MealPlan?> cachedPlan() async {
    final uid = _uid;
    if (uid == null) return null;
    try {
      final snap = await _planRef(uid).get();
      final data = snap.data();
      if (data == null) return null;
      final plan = MealPlan.fromMap(data);
      return plan.meals.isEmpty ? null : plan;
    } catch (e) {
      debugPrint('Meal plan cache read failed: $e');
      return null;
    }
  }

  Future<MealPlanQuota> quota() async {
    final limit = _isPro ? proDaily : freeDaily;
    final uid = _uid;
    if (uid == null) return MealPlanQuota(used: 0, limit: limit);
    try {
      final snap = await _usageRef(uid).get();
      final data = snap.data() ?? const <String, dynamic>{};
      final sameDay = isTodayKey(data['date']?.toString(), DateTime.now());
      final used = sameDay
          ? (_isPro
              ? (data['proUsed'] as num?)?.toInt() ?? 0
              : (data['sampleUsed'] as num?)?.toInt() ?? 0)
          : 0;
      return MealPlanQuota(used: used, limit: limit);
    } catch (_) {
      return MealPlanQuota(used: 0, limit: limit);
    }
  }

  Future<bool> _consumeQuota() async {
    final uid = _uid;
    if (uid == null) return false;
    final day = dayKeyOf(DateTime.now());
    try {
      return await _db.runTransaction<bool>((tx) async {
        final snap = await tx.get(_usageRef(uid));
        final data = snap.data() ?? const <String, dynamic>{};
        final sameDay = data['date']?.toString() == day;
        final proUsed = sameDay ? (data['proUsed'] as num?)?.toInt() ?? 0 : 0;
        final sampleUsed =
            sameDay ? (data['sampleUsed'] as num?)?.toInt() ?? 0 : 0;
        if (_isPro) {
          if (proUsed >= proDaily) return false;
        } else if (sampleUsed >= freeDaily) {
          return false;
        }
        tx.set(
          _usageRef(uid),
          {
            'date': day,
            'proUsed': _isPro ? proUsed + 1 : proUsed,
            'sampleUsed': _isPro ? sampleUsed : sampleUsed + 1,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        return true;
      });
    } catch (e) {
      debugPrint('Meal plan quota write failed: $e');
      return false;
    }
  }

  /// Goals + a few preferences from the profile.
  Future<Map<String, dynamic>> _goals(String uid) async {
    final result = <String, dynamic>{
      'calories': 2000,
      'protein': 100,
      'carbs': 250,
      'fats': 70,
      'diet': 'any',
      'goal': 'Stay Fit',
    };
    try {
      final doc = await _db
          .collection('users')
          .doc(uid)
          .collection('goals')
          .doc('main')
          .get();
      final data = doc.data() ?? const <String, dynamic>{};
      result['calories'] = (data['caloriesGoal'] as num?)?.toInt() ?? 2000;
      result['protein'] = (data['proteinGoal'] as num?)?.toInt() ?? 100;
      result['carbs'] = (data['carbsGoal'] as num?)?.toInt() ?? 250;
      result['fats'] = (data['fatsGoal'] as num?)?.toInt() ?? 70;
    } catch (_) {}
    try {
      final user = await _db.collection('users').doc(uid).get();
      final data = user.data() ?? const <String, dynamic>{};
      result['diet'] =
          (data['dietPreference'] ?? data['diet'] ?? 'any').toString();
      result['goal'] = (data['goal'] ?? 'Stay Fit').toString();
    } catch (_) {}
    return result;
  }

  /// Pro: AI plan (2/day). Free: local sample (1/day, no AI cost).
  Future<MealPlanResult> generate() async {
    final uid = _uid;
    if (uid == null) return const MealPlanResult(null, error: 'offline');

    final state = await quota();
    if (!state.canGenerate) return const MealPlanResult(null, error: 'limit');

    final goals = await _goals(uid);
    final calories = goals['calories'] as int;
    final protein = goals['protein'] as int;

    MealPlan? plan;
    if (_isPro) {
      final raw = await _ai.completeJson(
        task: 'mealplan',
        prompt: _buildPrompt(goals),
      );
      if (raw == null) return const MealPlanResult(null, error: 'offline');
      plan = _parsePlan(raw, calories: calories, protein: protein);
      if (plan == null) return const MealPlanResult(null, error: 'invalid');
    }

    plan ??= _samplePlan(calories: calories, protein: protein);

    // Only a successful plan costs a generation.
    await _consumeQuota();
    try {
      await _planRef(uid).set(plan.toMap());
    } catch (e) {
      debugPrint('Meal plan cache write failed: $e');
    }
    return MealPlanResult(plan);
  }

  /// Pro-only local swap of one meal slot; never uses an AI call.
  Future<MealPlan?> swapMeal(String mealType) async {
    final uid = _uid;
    if (uid == null || !_isPro) return null;
    final plan = await cachedPlan();
    if (plan == null) return null;

    final slotMeals = plan.mealsOf(mealType);
    if (slotMeals.isEmpty) return null;
    final current = slotMeals.first;
    final swap = pickSwap(
      mealType: mealType,
      currentName: current.name,
      pool: DesiMealsData.all,
    );
    if (swap == null) return null;

    final index = plan.meals.indexOf(current);
    final next = [...plan.meals];
    next[index] = MealPlanMeal(
      name: swap.name,
      mealType: swap.mealType,
      quantity: '1 serving',
      calories: swap.calories,
      protein: swap.protein,
      carbs: swap.carbs,
      fats: swap.fats,
    );
    final updated = plan.withMeals(next);
    try {
      await _planRef(uid).set(updated.toMap());
    } catch (e) {
      debugPrint('Meal plan swap write failed: $e');
      return null;
    }
    return updated;
  }

  MealPlan _samplePlan({required int calories, required int protein}) {
    final picked = buildSampleMeals(
      caloriesGoal: calories,
      proteinGoal: protein,
      pool: DesiMealsData.all,
    );
    return MealPlan(
      meals: picked
          .map((m) => MealPlanMeal(
                name: m.name,
                mealType: m.mealType,
                quantity: '1 serving',
                calories: m.calories,
                protein: m.protein,
                carbs: m.carbs,
                fats: m.fats,
              ))
          .toList(),
      targetCalories: calories,
      targetProtein: protein,
      source: 'sample',
    );
  }

  String _buildPrompt(Map<String, dynamic> goals) {
    final desi = DesiMealsData.all
        .map((m) => '${m.name} (${m.calories} kcal, ${m.protein}g P)')
        .join('; ');
    return '''
You are FitGenie's nutrition coach. Build ONE full-day desi (Pakistani) meal plan.

TARGETS
• Calories: ${goals['calories']} kcal
• Protein: ${goals['protein']} g
• Carbs: ${goals['carbs']} g
• Fats: ${goals['fats']} g
• Diet preference: ${goals['diet']}
• Goal: ${goals['goal']}

RULES
• Breakfast, lunch, dinner and snacks. Use real desi dishes (roti, dal, chawal, karahi, biryani, chaat, dahi, lassi...).
• Respect the diet preference (vegetarian -> no meat/fish).
• Hit the calorie target within ~5% and get protein as close as possible.
• Prefer the dishes below when they fit, but you may use other desi dishes.
• Return ONLY valid JSON, no markdown:
{"meals":[{"name":"Anda Paratha","mealType":"breakfast","quantity":"1 egg + 1 paratha","calories":380,"protein":14,"carbs":38,"fats":19}]}

DISH LIBRARY
$desi
''';
  }

  MealPlan? _parsePlan(
    String raw, {
    required int calories,
    required int protein,
  }) {
    try {
      var text = raw.trim().replaceAll('```json', '').replaceAll('```', '');
      final start = text.indexOf('{');
      final end = text.lastIndexOf('}');
      if (start == -1 || end <= start) return null;
      final json = jsonDecode(text.substring(start, end + 1));
      if (json is! Map) return null;

      final meals = <MealPlanMeal>[];
      for (final item in (json['meals'] as List?) ?? const []) {
        if (item is! Map) continue;
        final name = (item['name'] ?? '').toString().trim();
        final type = (item['mealType'] ?? '').toString().trim().toLowerCase();
        if (name.isEmpty || !kMealCalorieSplit.containsKey(type)) continue;
        meals.add(MealPlanMeal(
          name: name,
          mealType: type,
          quantity: (item['quantity'] ?? '1 serving').toString(),
          calories: ((item['calories'] as num?)?.toInt() ?? 0).clamp(0, 3000),
          protein: ((item['protein'] as num?)?.toInt() ?? 0).clamp(0, 300),
          carbs: ((item['carbs'] as num?)?.toInt() ?? 0).clamp(0, 400),
          fats: ((item['fats'] as num?)?.toInt() ?? 0).clamp(0, 200),
        ));
      }
      if (meals.isEmpty) return null;
      return MealPlan(
        meals: meals,
        targetCalories: calories,
        targetProtein: protein,
        source: 'ai',
      );
    } catch (e) {
      debugPrint('Meal plan parse failed: $e');
      return null;
    }
  }
}
