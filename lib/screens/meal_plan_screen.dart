// lib/screens/meal_plan_screen.dart
// meal-plan-pro-look-v1
//
// Full-day desi meal plan. Pro: 2 AI generations a day + swap any meal.
// Free: one local sample plan a day. Meal reminders: free fixed times, Pro
// custom times with quiet hours.

import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../core/language_provider.dart';
import '../domain/meal_plan_builder.dart';
import '../domain/quota_rules.dart';
import '../services/meal_plan_service.dart';
import '../services/notification_service.dart';
import '../services/nutrition_service.dart';
import '../services/pro_service.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/fg_card.dart';
import '../widgets/pro_feature_header.dart';
import 'paywall_screen.dart';
import 'meal_taste_screen.dart';

/// Screen-local strings. Move into AppStrings later.
class _T {
  _T._();
  static bool get _en => LanguageProvider().isEnglish;
  static String get sample => _en ? 'Sample' : 'Sample';
}

/// true: free users get the local sample plan (current behaviour).
/// false: tapping Build opens the paywall for free users.
const bool _freeGetsSample = false;

class MealPlanScreen extends StatefulWidget {
  final String userId;

  const MealPlanScreen({super.key, required this.userId});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  final MealPlanService _service = MealPlanService.instance;
  final NutritionService _nutrition = NutritionService();
  final NotificationService _notifications = NotificationService();

  bool _loading = true;
  bool _busy = false;
  MealPlan? _plan;
  MealPlanQuota _quota = const MealPlanQuota(used: 0, limit: 1);
  Map<String, dynamic> _reminders = const {};

  @override
  void initState() {
    super.initState();
    ProService.instance.addListener(_onProChanged);
    _load();
  }

  @override
  void dispose() {
    ProService.instance.removeListener(_onProChanged);
    super.dispose();
  }

  void _onProChanged() {
    if (!mounted) return;
    // Expiry must re-lock custom reminder times back to the fixed defaults.
    _notifications.scheduleMealReminders();
    _load();
  }

  Future<void> _load() async {
    final plan = await _service.cachedPlan();
    final quota = await _service.quota();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _quota = quota;
      _reminders = _notifications.mealReminderSettings();
      _loading = false;
    });
  }

  Future<void> _generate() async {
    if (_busy) return;
    if (!ProService.instance.isPro && !_freeGetsSample) {
      await _openPaywall();
      return;
    }
    if (!_quota.canGenerate) {
      if (!ProService.instance.isPro) {
        await _openPaywall();
      } else {
        AppSnackbar.showInfo(context, AppStrings.get('meal_plan_limit_body'));
      }
      return;
    }
    setState(() => _busy = true);
    final result = await _service.generate();
    if (!mounted) return;
    setState(() => _busy = false);

    if (result.plan == null) {
      final message = result.error == 'limit'
          ? (result.resetAt == null
              ? AppStrings.get('meal_plan_limit_body')
              : AppStrings.get('ai_quota_body', params: {
                  'time': formatQuotaReset(result.resetAt),
                }))
          : AppStrings.get('meal_plan_error');
      AppSnackbar.showInfo(context, message);
      return;
    }
    setState(() {
      _plan = result.plan;
      _quota = MealPlanQuota(used: _quota.used + 1, limit: _quota.limit);
    });
  }

  Future<void> _swap(String mealType) async {
    if (!ProService.instance.isPro) {
      await _openPaywall();
      return;
    }
    setState(() => _busy = true);
    final updated = await _service.swapMeal(mealType);
    if (!mounted) return;
    setState(() => _busy = false);
    if (updated == null) {
      AppSnackbar.showInfo(context, AppStrings.get('meal_plan_no_meals'));
      return;
    }
    setState(() => _plan = updated);
    AppSnackbar.showSuccess(context, AppStrings.get('meal_plan_swap_done'));
  }

  Future<void> _addToToday() async {
    final plan = _plan;
    if (plan == null || _busy) return;
    setState(() => _busy = true);
    var added = 0;
    for (final meal in plan.meals) {
      try {
        await _nutrition.addMealEntry(
          uid: widget.userId,
          entry: MealEntry(
            name: meal.name,
            quantity: meal.quantity,
            mealType: meal.mealType,
            calories: meal.calories,
            protein: meal.protein,
            carbs: meal.carbs,
            fats: meal.fats,
            source: 'meal_plan',
          ),
        );
        added++;
      } catch (e) {
        debugPrint('Add planned meal failed: $e');
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (added == plan.meals.length) {
      AppSnackbar.showSuccess(context, AppStrings.get('meal_plan_added'));
    } else if (added > 0) {
      AppSnackbar.showInfo(context, AppStrings.get('meal_plan_added_partial'));
    } else {
      AppSnackbar.showError(context, AppStrings.get('meal_plan_error'));
    }
  }

  Future<void> _openPaywall() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaywallScreen()),
    );
    if (mounted) await _load();
  }

  // ---------------------------------------------------------------------------
  // Reminder settings
  // ---------------------------------------------------------------------------

  Future<void> _toggleReminders(bool value) async {
    if (!value) {
      await _notifications.saveMealReminderSettings({'enabled': false});
      if (!mounted) return;
      setState(() => _reminders = _notifications.mealReminderSettings());
      return;
    }
    if (!ProService.instance.isPro) {
      // Free: fixed times, no customisation.
      await _notifications.saveMealReminderSettings({'enabled': true});
      if (!mounted) return;
      setState(() => _reminders = _notifications.mealReminderSettings());
      return;
    }
    await _notifications.saveMealReminderSettings({'enabled': true});
    if (!mounted) return;
    setState(() => _reminders = _notifications.mealReminderSettings());
  }

  Future<void> _pickTime(String key) async {
    if (!ProService.instance.isPro) {
      await _openPaywall();
      return;
    }
    final hourKey = '${key}Hour';
    final minuteKey = '${key}Minute';
    final current = TimeOfDay(
      hour: _asInt(_reminders[hourKey], 9),
      minute: _asInt(_reminders[minuteKey], 0),
    );
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;
    await _notifications.saveMealReminderSettings({
      hourKey: picked.hour,
      minuteKey: picked.minute,
    });
    if (!mounted) return;
    setState(() => _reminders = _notifications.mealReminderSettings());
    AppSnackbar.showSuccess(context, AppStrings.get('meal_notif_saved'));
  }

  int _asInt(dynamic value, int fallback) =>
      value is num ? value.toInt() : fallback;

  String _fmt(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// Pro content enters once (fade + rise). Free content does not animate.
  Widget _reveal(bool isPro, int index, Widget child) =>
      isPro ? ProReveal(delayMs: index * 60, child: child) : child;

  Border? _proBorder(bool isPro) => isPro
      ? Border.all(color: FitGenieTheme.primary.withValues(alpha: 0.5))
      : null;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: ProService.instance,
      builder: (context, _) {
        final isPro = ProService.instance.isPro;
        final slots = kMealCalorieSplit.keys.toList();
        return Scaffold(
          backgroundColor: FitGenieTheme.bg,
          appBar: AppBar(title: Text(AppStrings.get('meal_plan_title'))),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  color: FitGenieTheme.primary,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      FitGenieTheme.screenPadding,
                      FitGenieTheme.spaceSM,
                      FitGenieTheme.screenPadding,
                      FitGenieTheme.spaceLG,
                    ),
                    children: [
                      Text(
                        AppStrings.get('meal_plan_sub'),
                        style: t.bodySmall?.copyWith(
                          color: FitGenieTheme.muted,
                        ),
                      ),
                      const SizedBox(height: FitGenieTheme.spaceMD),
                      if (isPro) const MealTasteRow(),
                      if (_plan == null)
                        _reveal(isPro, 0, _buildEmptyCard(t, isPro))
                      else ...[
                        _reveal(isPro, 0, _buildSummaryCard(t, _plan!, isPro)),
                        const SizedBox(height: FitGenieTheme.spaceMD),
                        for (var i = 0; i < slots.length; i++) ...[
                          _reveal(isPro, i + 1, _buildSlot(slots[i], isPro)),
                          const SizedBox(height: FitGenieTheme.spaceMD - 4),
                        ],
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _busy ? null : _addToToday,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            style: FilledButton.styleFrom(
                              backgroundColor: FitGenieTheme.primary,
                              foregroundColor: FitGenieTheme.onPrimary,
                              minimumSize: const Size.fromHeight(52),
                            ),
                            label: Text(AppStrings.get('meal_plan_add')),
                          ),
                        ),
                        if (!isPro) ...[
                          const SizedBox(height: FitGenieTheme.spaceSM),
                          ProUpsellRow(
                            text: AppStrings.get('pro_h2'),
                            onTap: _openPaywall,
                          ),
                        ],
                      ],
                      const SizedBox(height: FitGenieTheme.spaceLG),
                      _buildReminderCard(t, isPro),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildEmptyCard(TextTheme t, bool isPro) {
    return FGCard(
      border: _proBorder(isPro),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPro)
            ProSectionHeader(
              title: AppStrings.get('meal_plan_build'),
              subtitle: AppStrings.get('meal_plan_pro_body'),
            )
          else ...[
            Text(AppStrings.get('meal_plan_free_sample'), style: t.titleLarge),
            const SizedBox(height: FitGenieTheme.spaceSM),
            Text(
              AppStrings.get('meal_plan_sub'),
              style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
            ),
          ],
          const SizedBox(height: FitGenieTheme.spaceMD),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _busy ? null : _generate,
              icon: _busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.restaurant_menu_rounded, size: 18),
              style: FilledButton.styleFrom(
                backgroundColor: FitGenieTheme.primary,
                foregroundColor: FitGenieTheme.onPrimary,
                minimumSize: const Size.fromHeight(52),
              ),
              label: Text(AppStrings.get('meal_plan_build')),
            ),
          ),
          if (!isPro) ...[
            const SizedBox(height: FitGenieTheme.spaceSM),
            ProUpsellRow(
              text: AppStrings.get('pro_h2'),
              onTap: _openPaywall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCard(TextTheme t, MealPlan plan, bool isPro) {
    final left = _quota.left;
    final isSample = plan.source == 'sample';
    const tabular = [FontFeature.tabularFigures()];

    return FGCard(
      border: _proBorder(isPro && !isSample),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.get('meal_plan_title'),
                  style: t.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isSample) const _SampleTag() else const ProTag(),
            ],
          ),
          const SizedBox(height: FitGenieTheme.spaceMD),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${plan.calories}',
                style: t.displaySmall?.copyWith(
                  color: FitGenieTheme.hot,
                  fontFeatures: tabular,
                ),
              ),
              const SizedBox(width: FitGenieTheme.spaceSM),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  AppStrings.get('scanner_kcal'),
                  style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${plan.protein}g',
                    style: t.headlineSmall?.copyWith(fontFeatures: tabular),
                  ),
                  Text(
                    AppStrings.get('scanner_protein'),
                    style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: FitGenieTheme.spaceSM),
          Row(
            children: [
              Expanded(
                child: Text(
                  isSample
                      ? AppStrings.get('meal_plan_free_sample')
                      : (isPro
                          ? '$left/${_quota.limit} · ${AppStrings.get('meal_plan_rebuild')}'
                          : AppStrings.get('meal_plan_free_sample')),
                  style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                ),
              ),
              if (isPro)
                TextButton.icon(
                  onPressed: _busy ? null : _generate,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: Text(AppStrings.get('meal_plan_rebuild')),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlot(String mealType, bool isPro) {
    final plan = _plan;
    if (plan == null) return const SizedBox.shrink();
    final meals = plan.mealsOf(mealType);
    final t = Theme.of(context).textTheme;
    const tabular = [FontFeature.tabularFigures()];
    final slotKcal = meals.fold<num>(0, (s, m) => s + m.calories).toInt();

    return FGCard(
      padding: const EdgeInsets.all(FitGenieTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.get('meal_plan_$mealType'),
                  style: t.titleMedium,
                ),
              ),
              if (meals.isNotEmpty) ...[
                Text(
                  '$slotKcal ${AppStrings.get('meal_plan_calories_short')}',
                  style: t.bodySmall?.copyWith(
                    color: FitGenieTheme.muted,
                    fontFeatures: tabular,
                  ),
                ),
                const SizedBox(width: FitGenieTheme.spaceXS),
                TextButton(
                  onPressed: _busy ? null : () => _swap(mealType),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: FitGenieTheme.spaceSM,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isPro) ...[
                        const ProTag(compact: true),
                        const SizedBox(width: 6),
                      ],
                      Text(AppStrings.get('meal_plan_swap')),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (meals.isEmpty)
            Text(
              AppStrings.get('meal_plan_no_meals'),
              style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
            )
          else
            for (final meal in meals) ...[
              const SizedBox(height: FitGenieTheme.spaceSM),
              Text(meal.name, style: t.titleMedium),
              const SizedBox(height: 2),
              Text(
                meal.quantity,
                style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
              ),
              const SizedBox(height: FitGenieTheme.spaceXS),
              Text(
                '${meal.calories} ${AppStrings.get('meal_plan_calories_short')}'
                '  ·  ${meal.protein}g P  ·  ${meal.carbs}g C  ·  ${meal.fats}g F',
                style: t.bodySmall?.copyWith(
                  color: FitGenieTheme.textSecondary,
                  fontFeatures: tabular,
                ),
              ),
            ],
        ],
      ),
    );
  }

  Widget _buildReminderCard(TextTheme t, bool isPro) {
    final enabled = _reminders['enabled'] == true;
    final breakfast = _fmt(
      isPro ? _asInt(_reminders['breakfastHour'], 9) : 9,
      isPro ? _asInt(_reminders['breakfastMinute'], 0) : 0,
    );
    final lunch = _fmt(
      isPro ? _asInt(_reminders['lunchHour'], 13) : 13,
      isPro ? _asInt(_reminders['lunchMinute'], 30) : 30,
    );
    final dinner = _fmt(
      isPro ? _asInt(_reminders['dinnerHour'], 20) : 20,
      isPro ? _asInt(_reminders['dinnerMinute'], 0) : 0,
    );

    Widget timeRow(String label, String key, String value) => InkWell(
          onTap: () => _pickTime(key),
          borderRadius: BorderRadius.circular(FitGenieTheme.radiusSM),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: t.bodyMedium?.copyWith(
                      color: FitGenieTheme.textSecondary,
                    ),
                  ),
                ),
                Text(
                  value,
                  style: t.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: FitGenieTheme.spaceSM),
                Icon(
                  isPro ? Icons.edit_outlined : Icons.lock_outline_rounded,
                  size: 14,
                  color: FitGenieTheme.muted,
                ),
              ],
            ),
          ),
        );

    return FGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(AppStrings.get('meal_notif_title'),
                    style: t.titleMedium),
              ),
              Switch(
                value: enabled,
                onChanged: _toggleReminders,
                activeThumbColor: FitGenieTheme.primary,
              ),
            ],
          ),
          Text(
            isPro
                ? AppStrings.get('meal_notif_sub_pro')
                : AppStrings.get('meal_notif_sub_free'),
            style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
          ),
          if (enabled) ...[
            const SizedBox(height: FitGenieTheme.spaceSM),
            timeRow(
                AppStrings.get('meal_plan_breakfast'), 'breakfast', breakfast),
            timeRow(AppStrings.get('meal_plan_lunch'), 'lunch', lunch),
            timeRow(AppStrings.get('meal_plan_dinner'), 'dinner', dinner),
            if (isPro) ...[
              const Divider(height: 20),
              timeRow(
                AppStrings.get('meal_notif_quiet_start'),
                'quietStart',
                _fmt(_asInt(_reminders['quietStartHour'], 22),
                    _asInt(_reminders['quietStartMinute'], 0)),
              ),
              timeRow(
                AppStrings.get('meal_notif_quiet_end'),
                'quietEnd',
                _fmt(_asInt(_reminders['quietEndHour'], 7),
                    _asInt(_reminders['quietEndMinute'], 0)),
              ),
            ] else ...[
              const SizedBox(height: FitGenieTheme.spaceXS),
              ProUpsellRow(
                text: AppStrings.get('meal_notif_custom_pro'),
                onTap: _openPaywall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Neutral outlined tag for the free local sample plan.
class _SampleTag extends StatelessWidget {
  const _SampleTag();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: FitGenieTheme.spaceSM,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(FitGenieTheme.radiusSM),
        border: Border.all(color: FitGenieTheme.border),
      ),
      child: Text(
        _T.sample.toUpperCase(),
        style: t.labelSmall?.copyWith(fontSize: 10),
      ),
    );
  }
}
