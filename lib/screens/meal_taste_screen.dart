// lib/screens/meal_taste_screen.dart
// meal-taste-genie-v1
//
// Easy wizard: one screen per meal (breakfast, lunch, dinner, optional
// snacks). Pick up to 3 dishes, tap Next.

import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../core/language_provider.dart';
import '../data/desi_meals_data.dart';
import '../services/meal_taste.dart';
import '../widgets/fg_card.dart';

class _T {
  _T._();
  static bool get _en => LanguageProvider().isEnglish;
  static String get title => _en ? 'My tastes' : 'Meri pasand';
  static String get question =>
      _en ? 'What do you usually eat?' : 'Aap aam taur par kya khate hain?';
  static String get next => _en ? 'Next' : 'Aage';
  static String get done => _en ? 'Done' : 'Ho gaya';
  static String get addSnacks => _en ? 'Add snacks' : 'Snacks add karo';
  static String get chooseRow =>
      _en ? 'Choose what you eat' : 'Apne khane chuno';
  static String picked(int n) => _en ? '$n dishes picked' : '$n khane chune';
  static String get pickUpTo => _en ? 'Pick up to 3' : 'Zyada se zyada 3 chuno';
}

class MealTasteScreen extends StatefulWidget {
  const MealTasteScreen({super.key});

  @override
  State<MealTasteScreen> createState() => _MealTasteScreenState();
}

class _MealTasteScreenState extends State<MealTasteScreen> {
  static const int _maxPick = 3;

  final List<String> _slots = ['breakfast', 'lunch', 'dinner'];
  late final Map<String, Set<String>> _picked;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    final saved = MealTaste.load();
    _picked = {
      for (final s in MealTaste.slots) s: {...(saved[s] ?? const <String>[])},
    };
    if (_picked['snacks']!.isNotEmpty) _slots.add('snacks');
  }

  void _toggle(String slot, String id) {
    final set = _picked[slot]!;
    setState(() {
      if (set.contains(id)) {
        set.remove(id);
      } else if (set.length < _maxPick) {
        set.add(id);
      }
    });
  }

  Future<void> _finish() async {
    await MealTaste.save({
      for (final s in MealTaste.slots) s: _picked[s]!.toList(),
    });
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final slot = _slots[_step];
    final options = DesiMealsData.all.where((m) => m.mealType == slot).toList();
    final isLast = _step == _slots.length - 1;
    final canAddSnacks = isLast && slot == 'dinner';
    final count = _picked[slot]!.length;
    const tabular = [FontFeature.tabularFigures()];

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          setState(() {
            _step--;
          });
        }
      },
      child: Scaffold(
        backgroundColor: FitGenieTheme.bg,
        appBar: AppBar(title: Text(_T.title)),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  FitGenieTheme.screenPadding,
                  FitGenieTheme.spaceSM,
                  FitGenieTheme.screenPadding,
                  FitGenieTheme.spaceMD,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (_step + 1) / _slots.length,
                        minHeight: 4,
                        backgroundColor: FitGenieTheme.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            FitGenieTheme.primary),
                      ),
                    ),
                    const SizedBox(height: FitGenieTheme.spaceMD),
                    Text(AppStrings.get('meal_$slot'), style: t.headlineMedium),
                    const SizedBox(height: FitGenieTheme.spaceXS),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _T.question,
                            style: t.bodyMedium
                                ?.copyWith(color: FitGenieTheme.textSecondary),
                          ),
                        ),
                        Text(
                          '$count / $_maxPick',
                          style: t.bodySmall?.copyWith(
                            color: FitGenieTheme.muted,
                            fontFeatures: tabular,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _T.pickUpTo,
                      style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                      horizontal: FitGenieTheme.screenPadding),
                  itemCount: options.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: FitGenieTheme.spaceSM),
                  itemBuilder: (context, i) {
                    final meal = options[i];
                    final selected = _picked[slot]!.contains(meal.id);
                    final shape = RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(FitGenieTheme.radiusMD),
                      side: BorderSide(
                        color: selected
                            ? FitGenieTheme.primary
                            : FitGenieTheme.border,
                      ),
                    );
                    return Material(
                      color: selected
                          ? FitGenieTheme.primary.withValues(alpha: 0.08)
                          : FitGenieTheme.card,
                      shape: shape,
                      child: InkWell(
                        customBorder: shape,
                        onTap: () => _toggle(slot, meal.id),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: FitGenieTheme.spaceMD,
                              vertical: FitGenieTheme.spaceSM,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        meal.name,
                                        style: t.titleMedium,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        '${meal.calories} kcal · ${meal.protein}g P',
                                        style: t.bodySmall?.copyWith(
                                          color: FitGenieTheme.muted,
                                          fontFeatures: tabular,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: FitGenieTheme.spaceSM),
                                Icon(
                                  selected
                                      ? Icons.check_circle
                                      : Icons.circle_outlined,
                                  size: 22,
                                  color: selected
                                      ? FitGenieTheme.primary
                                      : FitGenieTheme.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(FitGenieTheme.screenPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: isLast
                            ? _finish
                            : () {
                                setState(() {
                                  _step++;
                                });
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: FitGenieTheme.primary,
                          foregroundColor: FitGenieTheme.onPrimary,
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: Text(isLast ? _T.done : _T.next),
                      ),
                    ),
                    if (canAddSnacks)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _slots.add('snacks');
                            _step++;
                          });
                        },
                        style: TextButton.styleFrom(
                            minimumSize: const Size.fromHeight(48)),
                        child: Text(_T.addSnacks),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Row shown above the plan for Pro users. Opens the wizard.
class MealTasteRow extends StatefulWidget {
  const MealTasteRow({super.key});

  @override
  State<MealTasteRow> createState() => _MealTasteRowState();
}

class _MealTasteRowState extends State<MealTasteRow> {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final count = MealTaste.ids().length;
    return Padding(
      padding: const EdgeInsets.only(bottom: FitGenieTheme.spaceMD),
      child: FGCard(
        padding: const EdgeInsets.symmetric(
          horizontal: FitGenieTheme.spaceMD,
          vertical: FitGenieTheme.spaceSM,
        ),
        onTap: () async {
          await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const MealTasteScreen()),
          );
          if (!mounted) return;
          setState(() {});
        },
        child: Row(
          children: [
            const Icon(Icons.tune_rounded,
                size: 20, color: FitGenieTheme.textSecondary),
            const SizedBox(width: FitGenieTheme.spaceMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_T.title, style: t.titleMedium),
                  Text(
                    count == 0 ? _T.chooseRow : _T.picked(count),
                    style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 20, color: FitGenieTheme.muted),
          ],
        ),
      ),
    );
  }
}
