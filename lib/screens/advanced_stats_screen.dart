// lib/screens/advanced_stats_screen.dart
//
// Pro advanced stats: weekly volume per muscle group, strength trend per lift
// and body-weight trend. Free users see the basic numbers plus a teaser.

import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../domain/progress_analytics.dart';
import '../services/pro_service.dart';
import '../services/report_service.dart';
import '../widgets/fg_card.dart';
import 'paywall_screen.dart';

class AdvancedStatsScreen extends StatefulWidget {
  final String userId;

  const AdvancedStatsScreen({super.key, required this.userId});

  @override
  State<AdvancedStatsScreen> createState() => _AdvancedStatsScreenState();
}

class _AdvancedStatsScreenState extends State<AdvancedStatsScreen> {
  bool _loading = true;
  WeeklyReportData? _thisWeek;
  Map<String, List<TrendPoint>> _strength = const {};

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
    // Purchase/expiry changes what is visible *and* what is fetched.
    if (mounted) _load();
  }

  Future<void> _load() async {
    final report = await ReportService.instance.loadWeek();
    Map<String, List<TrendPoint>> strength = const {};
    if (ProService.instance.isPro) {
      strength = await ReportService.instance.strengthTrends();
    }
    if (!mounted) return;
    setState(() {
      _thisWeek = report;
      _strength = strength;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isPro = ProService.instance.isPro;
    final report = _thisWeek;

    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(AppStrings.get('stats_title')),
      ),
      body: _loading || report == null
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
                  Text(AppStrings.get('stats_sub'),
                      style: const TextStyle(
                          color: FitGenieTheme.muted, fontSize: 13)),
                  const SizedBox(height: 14),
                  // Basic stats: free.
                  Row(
                    children: [
                      Expanded(
                        child: _mini('${report.workouts}',
                            AppStrings.get('report_workouts')),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _mini('${report.totalVolume.round()}',
                            AppStrings.get('report_volume')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (!isPro)
                    _buildTeaser(t)
                  else ...[
                    _buildMuscleVolume(t, report),
                    const SizedBox(height: 16),
                    _buildStrength(t),
                    const SizedBox(height: 16),
                    _buildBodyWeight(t, report),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _mini(String value, String label) => FGCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: FitGenieTheme.primary)),
            const SizedBox(height: 2),
            Text(label,
                style:
                    const TextStyle(color: FitGenieTheme.muted, fontSize: 10)),
          ],
        ),
      );

  Widget _buildTeaser(TextTheme t) {
    return FGCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded,
              color: FitGenieTheme.muted, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.get('stats_pro_teaser'), style: t.titleMedium),
                const SizedBox(height: 4),
                Text(
                  AppStrings.get('pro_h5'),
                  style:
                      const TextStyle(color: FitGenieTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: FitGenieTheme.muted, size: 20),
        ],
      ),
    );
  }

  Widget _buildMuscleVolume(TextTheme t, WeeklyReportData report) {
    return FGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.get('stats_muscle_volume').toUpperCase(),
              style: t.labelSmall),
          const SizedBox(height: 10),
          if (report.muscles.isEmpty)
            Text(AppStrings.get('stats_no_data'),
                style:
                    const TextStyle(color: FitGenieTheme.muted, fontSize: 12))
          else
            for (final muscle in report.muscles.take(8))
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(muscle.muscle,
                          style: const TextStyle(fontSize: 12)),
                    ),
                    Expanded(
                      flex: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: muscle.volume / report.muscles.first.volume,
                          minHeight: 6,
                          backgroundColor: FitGenieTheme.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              FitGenieTheme.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                        '${muscle.volume.round()} ${AppStrings.get('stats_kg')}',
                        style: const TextStyle(
                            color: FitGenieTheme.muted, fontSize: 10)),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildStrength(TextTheme t) {
    final entries = _strength.entries.take(3).toList();
    return FGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.get('stats_strength').toUpperCase(),
              style: t.labelSmall),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            Text(AppStrings.get('stats_no_data'),
                style:
                    const TextStyle(color: FitGenieTheme.muted, fontSize: 12))
          else
            for (final entry in entries) ...[
              _LiftTrend(
                name: entry.key,
                points: entry.value,
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }

  Widget _buildBodyWeight(TextTheme t, WeeklyReportData report) {
    final points = report.bodyWeight;
    final delta = trendDelta(points);
    return FGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.get('stats_bodyweight').toUpperCase(),
              style: t.labelSmall),
          const SizedBox(height: 8),
          if (points.isEmpty)
            Text(AppStrings.get('stats_no_data'),
                style:
                    const TextStyle(color: FitGenieTheme.muted, fontSize: 12))
          else ...[
            Row(
              children: [
                Text(
                  '${points.last.value.toStringAsFixed(1)} ${AppStrings.get('stats_kg')}',
                  style:
                      t.headlineSmall?.copyWith(color: FitGenieTheme.primary),
                ),
                const SizedBox(width: 8),
                Text(
                  '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} ${AppStrings.get('stats_kg')}',
                  style: TextStyle(
                    color: delta <= 0
                        ? FitGenieTheme.success
                        : FitGenieTheme.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _Sparkline(points: points, color: FitGenieTheme.teal),
          ],
        ],
      ),
    );
  }
}

/// Minimal trend line drawn with CustomPainter (no chart dependency needed).
class _Sparkline extends StatelessWidget {
  final List<TrendPoint> points;
  final Color color;

  const _Sparkline({required this.points, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      width: double.infinity,
      child: CustomPaint(painter: _SparklinePainter(points, color)),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<TrendPoint> points;
  final Color color;

  _SparklinePainter(this.points, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    var min = points.first.value;
    var max = points.first.value;
    for (final p in points) {
      if (p.value < min) min = p.value;
      if (p.value > max) max = p.value;
    }
    final range = (max - min).abs() < 0.01 ? 1.0 : max - min;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = size.width * (i / (points.length - 1));
      final y = size.height - ((points[i].value - min) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
    canvas.drawCircle(
      Offset(size.width,
          size.height - ((points.last.value - min) / range) * size.height),
      3,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.color != color;
}

class _LiftTrend extends StatelessWidget {
  final String name;
  final List<TrendPoint> points;

  const _LiftTrend({required this.name, required this.points});

  @override
  Widget build(BuildContext context) {
    final delta = trendDelta(points);
    final best = points.fold<double>(0, (m, p) => p.value > m ? p.value : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)} ${AppStrings.get('stats_kg')}',
              style: TextStyle(
                color:
                    delta >= 0 ? FitGenieTheme.success : FitGenieTheme.warning,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          AppStrings.get('stats_best',
              params: {'value': best.toStringAsFixed(1)}),
          style: const TextStyle(color: FitGenieTheme.muted, fontSize: 10),
        ),
        const SizedBox(height: 6),
        _Sparkline(points: points, color: FitGenieTheme.ai),
      ],
    );
  }
}
