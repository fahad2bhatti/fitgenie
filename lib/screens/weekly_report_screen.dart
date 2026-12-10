// lib/screens/weekly_report_screen.dart
//
// Sunday weekly report (Pro). Stats are computed locally; only the
// "next week" suggestion is AI, cached per ISO week.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../domain/quota_rules.dart';
import '../services/pro_service.dart';
import '../services/report_service.dart';
import '../widgets/app_snackbar.dart';
import '../widgets/fg_card.dart';
import 'advanced_stats_screen.dart';
import 'paywall_screen.dart';

class WeeklyReportScreen extends StatefulWidget {
  final String userId;

  const WeeklyReportScreen({super.key, required this.userId});

  @override
  State<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends State<WeeklyReportScreen> {
  bool _loading = true;
  bool _generating = false;
  WeeklyReportData? _report;
  String? _suggestion;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final report = await ReportService.instance.loadWeek();
    final suggestion = await ReportService.instance.cachedSuggestion();
    if (!mounted) return;
    setState(() {
      _report = report;
      _suggestion = suggestion;
      _loading = false;
    });
  }

  Future<void> _generate() async {
    if (!ProService.instance.isPro) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PaywallScreen()),
      );
      if (mounted) setState(() {});
      return;
    }
    setState(() => _generating = true);
    final suggestion = await ReportService.instance.generateSuggestion();
    if (!mounted) return;
    setState(() => _generating = false);
    if (suggestion == null) {
      final service = ReportService.instance;
      AppSnackbar.showInfo(
        context,
        service.lastError == 'limit'
            ? AppStrings.get('ai_quota_body', params: {
                'time': formatQuotaReset(service.lastResetAt),
              })
            : AppStrings.get('pro_network_error'),
      );
      return;
    }
    setState(() => _suggestion = suggestion);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final report = _report;
    final isPro = ProService.instance.isPro;

    return Scaffold(
      backgroundColor: FitGenieTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(AppStrings.get('report_title')),
        actions: [
          IconButton(
            tooltip: AppStrings.get('stats_title'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AdvancedStatsScreen(userId: widget.userId)),
            ),
            icon: const Icon(Icons.bar_chart_rounded),
          ),
        ],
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
                  Text(
                    AppStrings.get('report_week', params: {
                      'date': DateFormat('d MMM').format(report.weekStart),
                    }),
                    style: t.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.get('report_sunday_note'),
                    style: const TextStyle(
                        color: FitGenieTheme.muted, fontSize: 11),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _statCard(
                          '${report.workouts}',
                          AppStrings.get('report_workouts'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statCard(
                          '${report.totalVolume.round()}',
                          AppStrings.get('report_volume'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statCard(
                          '${report.adherence}%',
                          AppStrings.get('report_nutrition'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (report.workouts == 0)
                    FGCard(
                      child: Text(
                        AppStrings.get('report_empty'),
                        style:
                            const TextStyle(color: FitGenieTheme.textSecondary),
                      ),
                    )
                  else
                    FGCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.get('stats_muscle_volume').toUpperCase(),
                            style: t.labelSmall,
                          ),
                          const SizedBox(height: 10),
                          for (final muscle in report.muscles.take(6)) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      muscle.muscle,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 4,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: LinearProgressIndicator(
                                        value: report.muscles.isEmpty
                                            ? 0
                                            : muscle.volume /
                                                report.muscles.first.volume,
                                        minHeight: 6,
                                        backgroundColor: FitGenieTheme.border,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                                FitGenieTheme.primary),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${muscle.volume.round()} kg',
                                    style: const TextStyle(
                                        color: FitGenieTheme.muted,
                                        fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  _buildSuggestionCard(isPro),
                  const SizedBox(height: 14),
                  if (report.daysLogged > 0)
                    FGCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.get('report_nutrition').toUpperCase(),
                            style: t.labelSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.get('report_nutrition_day', params: {
                              'calories': '${report.avgCalories}',
                              'protein': '${report.avgProtein}',
                            }),
                            style: const TextStyle(fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.get('report_adherence', params: {
                              'percent': '${report.adherence}',
                            }),
                            style: const TextStyle(
                                color: FitGenieTheme.muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _statCard(String value, String label) {
    return FGCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: FitGenieTheme.primary,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(color: FitGenieTheme.muted, fontSize: 10),
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionCard(bool isPro) {
    if (!isPro) {
      return FGCard(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PaywallScreen()),
        ),
        child: Row(
          children: [
            const Icon(Icons.lock_outline_rounded,
                color: FitGenieTheme.muted, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppStrings.get('report_pro_title'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.get('report_pro_body'),
                    style: const TextStyle(
                        color: FitGenieTheme.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return FGCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppStrings.get('report_suggestion').toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              if (_suggestion == null)
                TextButton(
                  onPressed: _generating ? null : _generate,
                  child: Text(
                    _generating
                        ? AppStrings.get('report_generate')
                        : AppStrings.get('report_generate'),
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _suggestion ?? AppStrings.get('report_pro_body'),
            style: const TextStyle(
                color: FitGenieTheme.textSecondary, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }
}
