// lib/screens/coach_screen.dart
//
// Smart Workout Coach. Pro: 3 AI workouts a day + regenerate, full next
// weight/reps suggestions and deload alerts. Free: 1 suggestion per week with
// last session numbers only.

import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../domain/lift_math.dart';
import '../domain/quota_rules.dart';
import '../services/pro_service.dart';
import '../services/workout_coach_service.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/fg_card.dart';
import 'paywall_screen.dart';
import 'workout_screen.dart';
import '../widgets/pro_feature_header.dart';
import '../core/language_provider.dart';
import 'top_lifts_screen.dart';

class CoachScreen extends StatefulWidget {
  final String userId;

  const CoachScreen({super.key, required this.userId});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final WorkoutCoachService _coach = WorkoutCoachService.instance;

  bool _loading = true;
  bool _building = false;
  CoachPlan? _plan;
  CoachQuota _quota = const CoachQuota(used: 0, limit: 1, weekly: true);
  Map<String, NextSetSuggestion> _suggestions = const {};
  Map<String, SessionPerformance> _last = const {};
  Map<String, int> _deloads = const {};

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
    if (mounted) _load();
  }

  Future<void> _load() async {
    final cached = await _coach.cachedPlan();
    final quota = await _coach.quota();
    final suggestions = await _coach.overloadSuggestions();
    final last = await _coach.lastPerformance();
    final deloads = await _coach.deloadAlerts();
    if (!mounted) return;
    setState(() {
      _plan = cached;
      _quota = quota;
      _suggestions = suggestions;
      _last = last;
      _deloads = deloads;
      _loading = false;
    });
  }

  Future<void> _build({bool regenerate = false}) async {
    if (_building) return;
    // coach-paid-v1: AI coach workouts are Pro-only.
    if (!ProService.instance.isPro) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      );
      if (mounted) await _load();
      return;
    }
    if (!_quota.canGenerate) {
      await _showLimit();
      return;
    }
    setState(() => _building = true);
    final result = await _coach.generate(regenerate: regenerate);
    if (!mounted) return;
    setState(() => _building = false);

    if (result.plan == null) {
      final message = switch (result.error) {
        'no_history' => AppStrings.get('coach_no_history'),
        'limit' => result.resetAt == null
            ? AppStrings.get('coach_limit_body')
            : AppStrings.get('ai_quota_body', params: {
                'time': formatQuotaReset(result.resetAt),
              }),
        _ => AppStrings.get('coach_error'),
      };
      if (result.error == 'no_history') {
        await _pickTopLiftsThenBuild(regenerate);
        return;
      }
      AppSnackbar.showInfo(context, message);
      return;
    }
    await _load();
  }

  Future<void> _pickTopLiftsThenBuild(bool regenerate) async {
    final en = LanguageProvider().isEnglish;
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitGenieTheme.card,
        title: Text(en ? 'Choose your exercises' : 'Apni exercises chuno'),
        content: Text(
          en
              ? "The coach needs a few logged workouts or your top exercises to build today's plan. Pick them now and the plan will be built around them."
              : 'Coach ko aaj ka plan banane ke liye kuch workouts ya aap ki top exercises chahiye. Abhi chun lo, plan unhi ke hisaab se banega.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(AppStrings.get('pro_not_now')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(en ? 'Choose' : 'Chuno'),
          ),
        ],
      ),
    );
    if (go != true || !mounted) return;
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TopLiftsScreen()),
    );
    if (done == true && mounted) await _build(regenerate: regenerate);
  }

  Future<void> _showLimit() async {
    if (!ProService.instance.isPro) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      );
      if (mounted) await _load();
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FitGenieTheme.card,
        title: Text(AppStrings.get('coach_limit_title')),
        content: Text(AppStrings.get('coach_limit_body')),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppStrings.get('pro_ok')),
          ),
        ],
      ),
    );
  }

  void _startWorkout(CoachPlan plan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActiveWorkoutScreen(
          userId: widget.userId,
          workoutType: 'coach',
          workoutTitle: plan.title.isEmpty ? 'Coach Workout' : plan.title,
          plan: plan.toWorkoutPlan(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isPro = ProService.instance.isPro;

    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(AppStrings.get('coach_title')),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              color: FitGenieTheme.primary,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  FitGenieTheme.screenPadding,
                  8,
                  FitGenieTheme.screenPadding,
                  24,
                ),
                children: [
                  Text(AppStrings.get('coach_sub'),
                      style: const TextStyle(
                          color: FitGenieTheme.muted, fontSize: 13)),
                  const SizedBox(height: 12),
                  _buildQuotaCard(isPro),
                  const SizedBox(height: 16),
                  if (_plan == null)
                    _buildEmptyCard(isPro)
                  else
                    ..._buildPlan(t, _plan!, isPro),
                  if (_deloads.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    for (final entry in _deloads.entries)
                      _buildDeloadCard(entry.key, entry.value),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildQuotaCard(bool isPro) {
    // workout-pro-look-v1
    final t = Theme.of(context).textTheme;
    return FGCard(
      padding: const EdgeInsets.symmetric(
        horizontal: FitGenieTheme.spaceMD,
        vertical: FitGenieTheme.spaceSM,
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_rounded,
              color: FitGenieTheme.ai, size: 20),
          const SizedBox(width: FitGenieTheme.spaceMD),
          Expanded(
            child: Text(
              isPro
                  ? '${_quota.left}/${_quota.limit} · ${AppStrings.get('coach_rebuild')}'
                  : AppStrings.get('coach_free_week_note'),
              style: t.bodySmall?.copyWith(
                color: FitGenieTheme.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (isPro)
            const ProTag()
          else
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaywallScreen()),
              ),
              style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
              child: Text(AppStrings.get('chat_go_pro')),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(bool isPro) {
    final t = Theme.of(context).textTheme;
    final card = FGCard(
      border: isPro
          ? Border.all(color: FitGenieTheme.primary.withValues(alpha: 0.5))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isPro)
            ProSectionHeader(
              title: AppStrings.get('coach_build'),
              subtitle: AppStrings.get('coach_sub'),
            )
          else ...[
            Row(
              children: [
                Flexible(
                  child: Text(
                    AppStrings.get('coach_free_used'),
                    style: t.titleLarge,
                  ),
                ),
                const SizedBox(width: FitGenieTheme.spaceSM),
                const ProTag(),
              ],
            ),
            const SizedBox(height: FitGenieTheme.spaceXS),
            Text(
              AppStrings.get('coach_pro_body'),
              style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
            ),
          ],
          const SizedBox(height: FitGenieTheme.spaceMD),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _building ? null : () => _build(),
              icon: _building
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome_rounded, size: 18),
              style: FilledButton.styleFrom(
                backgroundColor: FitGenieTheme.ai,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
              ),
              label: Text(AppStrings.get('coach_build')),
            ),
          ),
          if (!isPro) ...[
            const SizedBox(height: FitGenieTheme.spaceSM),
            ProUpsellRow(
              text: AppStrings.get('pro_h1'),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PaywallScreen()),
                );
                if (mounted) await _load();
              },
            ),
          ],
        ],
      ),
    );
    return isPro ? ProReveal(child: card) : card;
  }

  List<Widget> _buildPlan(TextTheme t, CoachPlan plan, bool isPro) {
    // Pro: har card ek baar halka upar uthta hai (stagger). Free: seedha.
    Widget reveal(int i, Widget child) =>
        isPro ? ProReveal(delayMs: (i > 8 ? 8 : i) * 60, child: child) : child;

    return [
      reveal(
        0,
        FGCard(
          border: isPro
              ? Border.all(color: FitGenieTheme.primary.withValues(alpha: 0.5))
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      plan.title,
                      style: t.headlineSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isPro) ...[
                    const SizedBox(width: FitGenieTheme.spaceSM),
                    const ProTag(),
                  ],
                  const Spacer(),
                  if (isPro)
                    IconButton(
                      tooltip: AppStrings.get('coach_rebuild'),
                      onPressed:
                          _building ? null : () => _build(regenerate: true),
                      icon: _building
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded,
                              color: FitGenieTheme.primary),
                    ),
                ],
              ),
              if (plan.focus.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  plan.focus,
                  style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                ),
              ],
              if (plan.message.isNotEmpty) ...[
                const SizedBox(height: FitGenieTheme.spaceSM),
                Text(
                  plan.message,
                  style: t.bodyMedium
                      ?.copyWith(color: FitGenieTheme.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (plan.restDay)
        FGCard(
          child: Text(
            AppStrings.get('coach_rest_day'),
            style: const TextStyle(color: FitGenieTheme.textSecondary),
          ),
        )
      else
        for (var i = 0; i < plan.exercises.length; i++) ...[
          reveal(i + 1, _buildExerciseCard(plan.exercises[i], isPro)),
          const SizedBox(height: 10),
        ],
      if (!plan.restDay) ...[
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _startWorkout(plan),
            icon: const Icon(Icons.play_arrow_rounded, size: 20),
            style: FilledButton.styleFrom(
              backgroundColor: FitGenieTheme.primary,
              foregroundColor: FitGenieTheme.onPrimary,
              minimumSize: const Size.fromHeight(52),
            ),
            label: Text(AppStrings.get('coach_start')),
          ),
        ),
      ],
    ];
  }

  Widget _buildExerciseCard(CoachExercise exercise, bool isPro) {
    final t = Theme.of(context).textTheme;
    final suggestion = _suggestions[exercise.name];
    final last = _last[exercise.name];

    String? hint;
    if (isPro && suggestion != null) {
      hint = AppStrings.get('coach_next_set', params: {
        'weight': formatWeight(suggestion.weight),
        'reps': '${suggestion.reps}',
      });
    } else if (last != null) {
      hint = AppStrings.get('coach_last_session', params: {
        'weight': formatWeight(last.topWeight),
        'reps': '${last.topReps}',
      });
    }

    return FGCard(
      padding: const EdgeInsets.all(FitGenieTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(exercise.name, style: t.titleMedium),
              ),
              Text(
                AppStrings.get('coach_sets_reps', params: {
                  'sets': '${exercise.sets}',
                  'reps': exercise.reps,
                }),
                style: t.labelLarge?.copyWith(
                  color: FitGenieTheme.primary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          if (hint != null) ...[
            const SizedBox(height: FitGenieTheme.spaceXS),
            Text(
              hint,
              style: t.bodySmall?.copyWith(color: FitGenieTheme.textSecondary),
            ),
          ],
          if (exercise.notes != null && exercise.notes!.isNotEmpty) ...[
            const SizedBox(height: FitGenieTheme.spaceXS),
            Text(
              exercise.notes!,
              style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDeloadCard(String exercise, int sessions) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: FitGenieTheme.warning.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(FitGenieTheme.radiusMD),
          border:
              Border.all(color: FitGenieTheme.warning.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.trending_down_rounded,
                    color: FitGenieTheme.warning, size: 18),
                const SizedBox(width: 8),
                Text(
                  AppStrings.get('coach_deload_title'),
                  style: const TextStyle(
                      color: FitGenieTheme.warning,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.get('coach_deload_body', params: {
                'exercise': exercise,
                'sessions': '$sessions',
              }),
              style: const TextStyle(
                  color: FitGenieTheme.textSecondary,
                  fontSize: 12,
                  height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
