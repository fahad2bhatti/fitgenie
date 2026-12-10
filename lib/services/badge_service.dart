// lib/services/badge_service.dart
//
// Achievement engine + badge persistence.
//
//   users/{uid}/badges/{badgeId}      -> { metric, target, unlockedAt }
//   users/{uid}/stats/summary         -> lifetime counters (scans, prs, ...)
//   users/{uid}/streakFreezes/{week}  -> Pro weekly streak freeze
//
// Rule evaluation is pure (lib/domain/achievement_rules.dart); this service
// only reads Firestore, writes newly unlocked badges once, and fires the local
// notification + in-app banner.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_navigator.dart';
import '../core/app_strings.dart';
import '../domain/achievement_rules.dart';
import '../domain/quota_rules.dart';
import 'notification_service.dart';

class BadgeService {
  BadgeService._();
  static final BadgeService instance = BadgeService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Last badge that unlocked, for UI that wants to react (banner is automatic).
  final ValueNotifier<BadgeDef?> latestUnlock = ValueNotifier(null);

  bool _evaluating = false;
  DateTime? _lastEvaluateAt;

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  // ---------------------------------------------------------------------------
  // Event hooks
  // ---------------------------------------------------------------------------

  /// Called after a successful meal scan.
  Future<void> recordMealScan() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _userDoc(uid).collection('stats').doc('summary').set({
        'scans': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Badge scan counter failed: $e');
    }
    await evaluate(force: true);
  }

  /// Called when a working set beats an earlier PR (and/or is a heavy lift).
  Future<void> recordPr({bool heavy = false}) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _userDoc(uid).collection('stats').doc('summary').set({
        'prCount': FieldValue.increment(1),
        if (heavy) 'heavyLiftCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Badge PR counter failed: $e');
    }
    await evaluate(force: true);
  }

  // ---------------------------------------------------------------------------
  // Evaluation
  // ---------------------------------------------------------------------------

  /// Recomputes stats and unlocks any badge whose target is met.
  /// Returns the badges unlocked by this call. Pass [force] to bypass the
  /// 5-minute throttle (used by the event hooks and the workout finish).
  Future<List<BadgeDef>> evaluate(
      {bool notify = true, bool force = false}) async {
    if (_evaluating) return const [];
    final uid = _uid;
    if (uid == null) return const [];
    final last = _lastEvaluateAt;
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < const Duration(minutes: 5)) {
      return const [];
    }
    _evaluating = true;
    _lastEvaluateAt = DateTime.now();
    try {
      final unlockedIds = await unlockedBadgeIds();
      final stats = await computeStats(uid);
      final fresh = newlyUnlocked(stats, unlockedIds);
      if (fresh.isEmpty) return const [];

      final batch = _db.batch();
      for (final badge in fresh) {
        batch.set(
          _userDoc(uid).collection('badges').doc(badge.id),
          {
            'metric': badge.metric.name,
            'target': badge.target,
            'proOnly': badge.proOnly,
            'unlockedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
      await batch.commit();

      if (notify) {
        for (final badge in fresh) {
          latestUnlock.value = badge;
          final title = AppStrings.get(badge.titleKey);
          try {
            await NotificationService().showInstantNotification(
              title: AppStrings.get('badges_unlock_push_title'),
              body: AppStrings.get('badges_unlock_push_body',
                  params: {'badge': title}),
            );
          } catch (e) {
            debugPrint('Badge notification failed: $e');
          }
          _showUnlockOverlay(badge);
        }
      }
      return fresh;
    } catch (e) {
      debugPrint('Badge evaluation failed: $e');
      return const [];
    } finally {
      _evaluating = false;
    }
  }

  Future<Set<String>> unlockedBadgeIds() async {
    final uid = _uid;
    if (uid == null) return {};
    try {
      final snap = await _userDoc(uid).collection('badges').get();
      return snap.docs.map((d) => d.id).toSet();
    } catch (e) {
      debugPrint('Badge read failed: $e');
      return {};
    }
  }

  /// Stats for the signed-in user (empty when signed out).
  Future<AchievementStats> computeMyStats() async {
    final uid = _uid;
    if (uid == null) return const AchievementStats();
    return computeStats(uid);
  }

  /// All counters the badge rules need, derived from Firestore.
  Future<AchievementStats> computeStats(String uid) async {
    int workouts = 0;
    int sessions = 0;
    double volume = 0;
    final workoutDays = <String>{};
    final freezeWeeks = await _freezeWeeks(uid);

    try {
      final snap = await _userDoc(uid)
          .collection('workouts')
          .orderBy('startedAt', descending: true)
          .limit(400)
          .get();
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['status'] == 'active') continue;
        final startedAt = data['startedAt'];
        if (startedAt is! Timestamp) continue;
        workouts++;
        sessions++;
        workoutDays.add(dayKeyOf(startedAt.toDate()));
        final sets = data['sets'];
        if (sets is List) {
          for (final s in sets) {
            if (s is! Map) continue;
            final w = (s['weight'] as num?)?.toDouble() ?? 0;
            final r = (s['reps'] as num?)?.toInt() ?? 0;
            volume += w * r;
          }
        }
      }
    } catch (e) {
      debugPrint('Badge workout read failed: $e');
    }

    int waterGoalDays = 0;
    int proteinGoalDays = 0;
    int stepGoalDays = 0;
    int perfectDayStreak = 0;

    try {
      final goalsDoc =
          await _userDoc(uid).collection('goals').doc('main').get();
      final goals = goalsDoc.data() ?? const <String, dynamic>{};
      final caloriesGoal = (goals['caloriesGoal'] as num?)?.toInt() ?? 2000;
      final proteinGoal = (goals['proteinGoal'] as num?)?.toInt() ?? 100;
      final waterGoal = (goals['waterGoal'] as num?)?.toInt() ?? 8;
      final stepsGoal = (goals['stepsGoal'] as num?)?.toInt() ?? 10000;

      final logs = await _userDoc(uid)
          .collection('dailyLogs')
          .orderBy(FieldPath.documentId, descending: true)
          .limit(120)
          .get();

      final byDay = <String, Map<String, dynamic>>{};
      for (final doc in logs.docs) {
        final data = doc.data();
        byDay[doc.id] = data;
        final water = (data['water'] as num?)?.toInt() ?? 0;
        final protein = (data['protein'] as num?)?.toInt() ?? 0;
        final steps = (data['steps'] as num?)?.toInt() ?? 0;
        if (waterGoal > 0 && water >= waterGoal) waterGoalDays++;
        if (proteinGoal > 0 && protein >= proteinGoal) proteinGoalDays++;
        if (stepsGoal > 0 && steps >= stepsGoal) stepGoalDays++;
      }

      bool perfect(String key) {
        final d = byDay[key];
        if (d == null) return false;
        final water = (d['water'] as num?)?.toInt() ?? 0;
        final protein = (d['protein'] as num?)?.toInt() ?? 0;
        final steps = (d['steps'] as num?)?.toInt() ?? 0;
        final calories = (d['calories'] as num?)?.toInt() ?? 0;
        final calorieOk =
            (calories - caloriesGoal).abs() <= (caloriesGoal * 0.1).round();
        return calorieOk &&
            protein >= proteinGoal &&
            water >= waterGoal &&
            steps >= stepsGoal;
      }

      perfectDayStreak = _trailingStreak(
        (day) => perfect(dayKeyOf(day)),
        freezeWeeks: freezeWeeks,
      );
    } catch (e) {
      debugPrint('Badge nutrition read failed: $e');
    }

    int scans = 0;
    int prCount = 0;
    int heavyLiftCount = 0;
    try {
      final summary =
          await _userDoc(uid).collection('stats').doc('summary').get();
      final data = summary.data() ?? const <String, dynamic>{};
      scans = (data['scans'] as num?)?.toInt() ?? 0;
      prCount = (data['prCount'] as num?)?.toInt() ?? 0;
      heavyLiftCount = (data['heavyLiftCount'] as num?)?.toInt() ?? 0;
    } catch (e) {
      debugPrint('Badge summary read failed: $e');
    }

    // Active week streak: consecutive ISO weeks with at least 3 workouts.
    final perWeek = <String, int>{};
    for (final day in workoutDays) {
      final parsed = DateTime.tryParse(day);
      if (parsed == null) continue;
      final key = weekKeyOf(parsed);
      perWeek[key] = (perWeek[key] ?? 0) + 1;
    }
    int activeWeeks = 0;
    var cursor = DateTime.now();
    while (true) {
      final key = weekKeyOf(cursor);
      if ((perWeek[key] ?? 0) >= 3) {
        activeWeeks++;
        cursor = cursor.subtract(const Duration(days: 7));
      } else {
        // Allow the current, still-running week to be short.
        if (activeWeeks == 0 && key == weekKeyOf(DateTime.now())) {
          cursor = cursor.subtract(const Duration(days: 7));
          if ((perWeek[weekKeyOf(cursor)] ?? 0) >= 3) continue;
        }
        break;
      }
    }

    final streak = _trailingStreak(
      (day) => workoutDays.contains(dayKeyOf(day)),
      freezeWeeks: freezeWeeks,
    );

    debugPrint('Badge stats: workouts=$workouts sessions=$sessions '
        'streak=$streak scans=$scans volume=$volume');

    return AchievementStats(
      workouts: workouts,
      streak: streak,
      scans: scans,
      waterGoalDays: waterGoalDays,
      proteinGoalDays: proteinGoalDays,
      stepGoalDays: stepGoalDays,
      prCount: prCount,
      heavyLiftCount: heavyLiftCount,
      perfectDayStreak: perfectDayStreak,
      activeWeekStreak: activeWeeks,
      totalVolumeKg: volume,
    );
  }

  /// Consecutive days matching [isActive], walking back from today/yesterday.
  /// A Pro streak freeze covers one missed day inside its own week.
  int _trailingStreak(
    bool Function(DateTime day) isActive, {
    required Set<String> freezeWeeks,
  }) {
    var streak = 0;
    var cursor = DateTime.now();
    if (!isActive(cursor)) {
      // A day that is still running must not break yesterday's streak.
      cursor = cursor.subtract(const Duration(days: 1));
    }
    final usedFreezeWeeks = <String>{};
    for (var i = 0; i < 400; i++) {
      if (isActive(cursor)) {
        streak++;
      } else {
        final key = weekKeyOf(cursor);
        final canFreeze =
            freezeWeeks.contains(key) && !usedFreezeWeeks.contains(key);
        if (!canFreeze) break;
        usedFreezeWeeks.add(key);
        streak++;
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  // ---------------------------------------------------------------------------
  // Pro weekly streak freeze
  // ---------------------------------------------------------------------------

  Future<Set<String>> _freezeWeeks(String uid) async {
    try {
      final snap = await _userDoc(uid).collection('streakFreezes').get();
      return snap.docs.map((d) => d.id).toSet();
    } catch (_) {
      return {};
    }
  }

  /// True when a freeze already exists for this ISO week.
  Future<bool> streakFreezeUsedThisWeek() async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      final doc = await _userDoc(uid)
          .collection('streakFreezes')
          .doc(weekKeyOf(DateTime.now()))
          .get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  /// One freeze per ISO week, Pro only. Returns false when not allowed.
  Future<bool> claimStreakFreeze() async {
    final uid = _uid;
    if (uid == null) return false;
    final key = weekKeyOf(DateTime.now());
    try {
      final ref = _userDoc(uid).collection('streakFreezes').doc(key);
      final existing = await ref.get();
      if (existing.exists) return false;
      await ref.set({
        'week': key,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Streak freeze failed: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // In-app unlock banner
  // ---------------------------------------------------------------------------

  void _showUnlockOverlay(BadgeDef badge) {
    final overlay = appNavigatorKey.currentState?.overlay;
    if (overlay == null) return;

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _BadgeUnlockBanner(
        badge: badge,
        onDone: () {
          if (entry.mounted) entry.remove();
        },
      ),
    );
    overlay.insert(entry);
  }
}

/// Slides in from the top for a few seconds, then removes itself.
class _BadgeUnlockBanner extends StatefulWidget {
  final BadgeDef badge;
  final VoidCallback onDone;

  const _BadgeUnlockBanner({required this.badge, required this.onDone});

  @override
  State<_BadgeUnlockBanner> createState() => _BadgeUnlockBannerState();
}

class _BadgeUnlockBannerState extends State<_BadgeUnlockBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;
      await _controller.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Positioned(
      top: top + 8,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -1.4),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: FitGenieTheme.card,
              borderRadius: BorderRadius.circular(FitGenieTheme.radiusLG),
              border: Border.all(
                  color: FitGenieTheme.primary.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: FitGenieTheme.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.emoji_events_rounded,
                      color: FitGenieTheme.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.get('badges_unlock_title'),
                        style: const TextStyle(
                          color: FitGenieTheme.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.get(widget.badge.titleKey),
                        style: const TextStyle(
                          color: FitGenieTheme.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
