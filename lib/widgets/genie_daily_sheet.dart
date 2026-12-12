// lib/widgets/genie_daily_sheet.dart
// meal-taste-genie-v1
// genie-hourly-v1
//
// Once a day, the Genie (logo + bold line) suggests today's meals.
// Pro: today's plan, or a start button. Free: locked teaser.
// Animation runs once (no loops).

import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../core/hive_boxes.dart';
import '../core/language_provider.dart';
import '../domain/meal_plan_builder.dart' show kMealCalorieSplit;
import '../screens/meal_plan_screen.dart';
import '../screens/meal_taste_screen.dart';
import '../screens/paywall_screen.dart';
import '../services/meal_plan_service.dart';
import '../services/meal_taste.dart';
import '../services/pro_service.dart';

class _T {
  _T._();
  static bool get _en => LanguageProvider().isEnglish;
  static String get title => _en ? 'Genie suggests' : 'Genie ka suggestion';
  static String get planSub => _en
      ? "Today's plan, built around what you eat"
      : 'Aaj ka plan, aapki pasand ke hisaab se';
  static String get tasteSub => _en
      ? 'Tell me what you usually eat and I will build your day around it'
      : 'Batao aap kya khate hain, main usi ke hisaab se din ka plan banaunga';
  static String get chooseFoods => _en ? 'Choose foods' : 'Khane chuno';
  static String get openPlan => _en ? 'Open plan' : 'Plan kholo';
}

class GenieDaily {
  GenieDaily._();

  static String get _key =>
      'genie_last_shown_ms_${FirebaseAuth.instance.currentUser?.uid ?? 'anon'}';

  /// Shows the Genie at most once per [gap] per user, on app open/resume.
  static const Duration gap = Duration(hours: 1);
  static bool _showing = false;

  static Future<void> maybeShow(
    BuildContext context, {
    required String userId,
  }) async {
    if (_showing) return;
    // Another screen (camera, scanner, paywall...) is on top: do not pop over it.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    try {
      final box = HiveBoxes.settingsBox;
      final now = DateTime.now().millisecondsSinceEpoch;
      final last = box.get(_key);
      if (last is int && now >= last && now - last < gap.inMilliseconds) {
        return;
      }
      await box.put(_key, now);
    } catch (_) {
      return;
    }
    if (!context.mounted) return;
    _showing = true;
    final navigator = Navigator.of(context);
    try {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Genie',
        barrierColor: Colors.black.withValues(alpha: 0.6),
        transitionDuration: MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 280),
        pageBuilder: (ctx, _, __) => SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(FitGenieTheme.screenPadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Material(
                  color: FitGenieTheme.card,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(FitGenieTheme.radiusXL),
                    side: const BorderSide(color: FitGenieTheme.border),
                  ),
                  child: _GenieSheet(userId: userId, navigator: navigator),
                ),
              ),
            ),
          ),
        ),
        transitionBuilder: (ctx, anim, _, child) {
          final curved = anim.drive(CurveTween(curve: Curves.easeOutCubic));
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      );
    } finally {
      _showing = false;
    }
  }
}

class _GenieSheet extends StatefulWidget {
  final String userId;
  final NavigatorState navigator;

  const _GenieSheet({required this.userId, required this.navigator});

  @override
  State<_GenieSheet> createState() => _GenieSheetState();
}

class _GenieSheetState extends State<_GenieSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  MealPlan? _plan;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    if (!ProService.instance.isPro) return;
    final plan = await MealPlanService.instance.cachedPlan();
    if (!mounted) return;
    setState(() {
      _plan = plan;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _close() => Navigator.pop(context);

  void _open(Widget Function() builder) {
    final nav = widget.navigator;
    Navigator.pop(context);
    nav.push(MaterialPageRoute<void>(builder: (_) => builder()));
  }

  Future<void> _chooseFoods() async {
    final nav = widget.navigator;
    final uid = widget.userId;
    Navigator.pop(context);
    final done = await nav.push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const MealTasteScreen()),
    );
    if (done == true) {
      await nav.push(
        MaterialPageRoute<void>(builder: (_) => MealPlanScreen(userId: uid)),
      );
    }
  }

  Widget _logo() {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = Curves.easeOutCubic.transform(_c.value);
        final glow = math.sin(math.pi * _c.value) * 0.35;
        return Opacity(
          opacity: v,
          child: Transform.scale(
            scale: 0.85 + 0.15 * v,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: FitGenieTheme.primary.withValues(alpha: glow),
                    blurRadius: 36,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/fitgenie_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.fitness_center,
                  size: 48,
                  color: FitGenieTheme.primary,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _planRows(MealPlan plan, TextTheme t) {
    const tabular = [FontFeature.tabularFigures()];
    final rows = <Widget>[];
    for (final slot in kMealCalorieSplit.keys) {
      final meals = plan.mealsOf(slot);
      if (meals.isEmpty) continue;
      rows.add(
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: FitGenieTheme.spaceSM),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: FitGenieTheme.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.get('meal_$slot'), style: t.labelSmall),
              const SizedBox(height: 2),
              for (final meal in meals)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        meal.name,
                        style: t.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: FitGenieTheme.spaceSM),
                    Text(
                      '${meal.calories} kcal',
                      style: t.bodySmall?.copyWith(
                        color: FitGenieTheme.muted,
                        fontFeatures: tabular,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _lockedRows(TextTheme t) {
    return Column(
      children: [
        for (final slot in kMealCalorieSplit.keys)
          Container(
            width: double.infinity,
            height: 48,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: FitGenieTheme.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(AppStrings.get('meal_$slot'),
                      style: t.titleMedium
                          ?.copyWith(color: FitGenieTheme.textSecondary)),
                ),
                const Icon(Icons.lock_outline_rounded,
                    size: 16, color: FitGenieTheme.muted),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isPro = ProService.instance.isPro;
    final plan = _plan;

    final String sub;
    final Widget body;
    final String primaryLabel;
    final VoidCallback primaryAction;

    if (!isPro) {
      sub = AppStrings.get('pro_h2');
      body = _lockedRows(t);
      primaryLabel = AppStrings.get('pro_upgrade_cta');
      primaryAction = () => _open(() => const PaywallScreen());
    } else if (plan != null) {
      sub = _T.planSub;
      body = _planRows(plan, t);
      primaryLabel = _T.openPlan;
      primaryAction = () => _open(() => MealPlanScreen(userId: widget.userId));
    } else if (MealTaste.isEmpty) {
      sub = _T.tasteSub;
      body = const SizedBox.shrink();
      primaryLabel = _T.chooseFoods;
      primaryAction = _chooseFoods;
    } else {
      sub = _T.planSub;
      body = const SizedBox.shrink();
      primaryLabel = AppStrings.get('meal_plan_build');
      primaryAction = () => _open(() => MealPlanScreen(userId: widget.userId));
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          FitGenieTheme.screenPadding,
          FitGenieTheme.spaceLG,
          FitGenieTheme.screenPadding,
          FitGenieTheme.spaceMD,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _logo(),
            const SizedBox(height: FitGenieTheme.spaceMD),
            Text(_T.title,
                style: t.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: FitGenieTheme.spaceSM),
            Text(
              sub,
              style: t.bodyMedium?.copyWith(color: FitGenieTheme.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: FitGenieTheme.spaceMD),
            body,
            const SizedBox(height: FitGenieTheme.spaceMD),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: primaryAction,
                style: FilledButton.styleFrom(
                  backgroundColor: FitGenieTheme.primary,
                  foregroundColor: FitGenieTheme.onPrimary,
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(primaryLabel),
              ),
            ),
            TextButton(
              onPressed: _close,
              style:
                  TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(AppStrings.get('pro_not_now')),
            ),
          ],
        ),
      ),
    );
  }
}
