// lib/screens/achievements_screen.dart
//
// Badge list with progress bars. Free users get the starter/basic set; Pro
// badges show a Pro tag and stay locked until the subscription is active.

import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../domain/achievement_rules.dart';
import '../services/badge_service.dart';
import '../services/pro_service.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/fg_card.dart';
import 'paywall_screen.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  bool _loading = true;
  List<AchievementProgress> _badges = const [];
  bool _freezeUsed = false;
  bool _claimingFreeze = false;

  @override
  void initState() {
    super.initState();
    _load();
    // Pro can change while this screen is open (purchase / expiry).
    ProService.instance.addListener(_onProChanged);
  }

  @override
  void dispose() {
    ProService.instance.removeListener(_onProChanged);
    super.dispose();
  }

  void _onProChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      // Unlock anything already earned before showing the list.
      await BadgeService.instance.evaluate(notify: false);
      final unlocked = await BadgeService.instance.unlockedBadgeIds();
      final stats = await BadgeService.instance.computeMyStats();
      if (!mounted) return;
      setState(() {
        _badges = evaluateAchievements(stats, unlocked);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _badges = evaluateAchievements(const AchievementStats(), {});
        _loading = false;
      });
    }
    final used = await BadgeService.instance.streakFreezeUsedThisWeek();
    if (mounted) setState(() => _freezeUsed = used);
  }

  Future<void> _claimFreeze() async {
    if (!ProService.instance.isPro) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      );
      if (ProService.instance.isPro) await _load();
      return;
    }
    setState(() => _claimingFreeze = true);
    final ok = await BadgeService.instance.claimStreakFreeze();
    if (!mounted) return;
    setState(() {
      _claimingFreeze = false;
      _freezeUsed = ok || _freezeUsed;
    });
    if (ok) {
      AppSnackbar.showSuccess(
          context, AppStrings.get('badges_streak_freeze_saved'));
    } else {
      AppSnackbar.showInfo(
          context, AppStrings.get('badges_streak_freeze_used'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isPro = ProService.instance.isPro;
    final unlockedCount = _badges.where((b) => b.unlocked).length;

    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(AppStrings.get('badges_title')),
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
                  Text(
                    AppStrings.get('badges_progress', params: {
                      'current': '$unlockedCount',
                      'target': '${kBadges.length}',
                    }),
                    style: t.displaySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.get('badges_sub'),
                    style: const TextStyle(
                        color: FitGenieTheme.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  _buildFreezeCard(isPro),
                  const SizedBox(height: 16),
                  if (unlockedCount == 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        AppStrings.get('badges_empty'),
                        style: const TextStyle(
                            color: FitGenieTheme.muted, fontSize: 12),
                      ),
                    ),
                  for (final progress in _badges) ...[
                    _BadgeTile(
                      progress: progress,
                      lockedByPlan:
                          isBadgeLockedByPlan(progress.def, isPro),
                      onProTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PaywallScreen()),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildFreezeCard(bool isPro) {
    final used = _freezeUsed;
    return FGCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: FitGenieTheme.teal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.ac_unit_rounded,
                color: FitGenieTheme.teal, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get('badges_streak_freeze'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  used
                      ? AppStrings.get('badges_streak_freeze_used')
                      : (isPro
                          ? AppStrings.get('badges_streak_freeze_sub')
                          : AppStrings.get('badges_streak_freeze_pro')),
                  style:
                      const TextStyle(color: FitGenieTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: (used || _claimingFreeze) ? null : _claimFreeze,
            style: FilledButton.styleFrom(
              backgroundColor: FitGenieTheme.teal,
              foregroundColor: FitGenieTheme.bg,
              minimumSize: const Size(64, 38),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: Text(
              used
                  ? AppStrings.get('badges_streak_freeze_used')
                  : (isPro
                      ? AppStrings.get('badges_streak_freeze_ready')
                      : AppStrings.get('pro_badge')),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final AchievementProgress progress;
  final bool lockedByPlan;
  final VoidCallback onProTap;

  const _BadgeTile({
    required this.progress,
    required this.lockedByPlan,
    required this.onProTap,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.unlocked;
    final accent = lockedByPlan
        ? FitGenieTheme.muted
        : (unlocked ? FitGenieTheme.primary : FitGenieTheme.textSecondary);

    return FGCard(
      onTap: lockedByPlan ? onProTap : null,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              lockedByPlan ? Icons.lock_rounded : Icons.emoji_events_rounded,
              size: 20,
              color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.get(progress.def.titleKey),
                        style: TextStyle(
                          color: unlocked
                              ? FitGenieTheme.text
                              : FitGenieTheme.textSecondary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (progress.def.proOnly)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: FitGenieTheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          AppStrings.get('badges_pro_only'),
                          style: const TextStyle(
                            color: FitGenieTheme.primary,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.get(progress.def.descKey),
                  style:
                      const TextStyle(color: FitGenieTheme.muted, fontSize: 11),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: unlocked ? 1 : progress.ratio,
                          minHeight: 5,
                          backgroundColor: FitGenieTheme.border,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      unlocked
                          ? AppStrings.get('badges_unlocked')
                          : AppStrings.get('badges_progress', params: {
                              'current': '${progress.current}',
                              'target': '${progress.target}',
                            }),
                      style: TextStyle(
                        color: accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
