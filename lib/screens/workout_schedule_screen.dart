// lib/screens/workout_schedule_screen.dart
// workout-schedule-v1
//
// Weekly routine: which day is rest, which day is which workout.
// Shown once on first open (WorkoutScheduleGate) and from the workout hub.

import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/language_provider.dart';
import '../services/workout_schedule.dart';
import '../widgets/fg_card.dart';
import '../widgets/pro_feature_header.dart';

class _T {
  _T._();
  static bool get _en => LanguageProvider().isEnglish;
  static String get title => _en ? 'My routine' : 'Meri routine';
  static String get intro => _en
      ? 'Choose your workout days and rest days. You can change this anytime.'
      : 'Apne workout aur rest din chuno. Kabhi bhi badal sakte ho.';
  static String get weekStart =>
      _en ? 'Week starts on' : 'Hafta kis din se shuru hota hai';
  static String get perDay =>
      _en ? 'What do you train each day?' : 'Har din kya train karoge?';
  static String get proNote => _en
      ? 'On Pro, the AI coach suggests exercises for each of these days.'
      : 'Pro par AI coach in har din ke liye exercises suggest karta hai.';
  static String get done => _en ? 'Done' : 'Ho gaya';
  static String get skip => _en ? 'Skip' : 'Abhi nahi';
  static String get change => _en ? 'Change' : 'Badlo';
}

class WorkoutScheduleScreen extends StatefulWidget {
  final bool firstTime;

  const WorkoutScheduleScreen({super.key, this.firstTime = false});

  @override
  State<WorkoutScheduleScreen> createState() => _WorkoutScheduleScreenState();
}

class _WorkoutScheduleScreenState extends State<WorkoutScheduleScreen> {
  late int _weekStart = WorkoutSchedule.weekStart;
  late final Map<int, String> _days = WorkoutSchedule.days();

  List<int> get _order =>
      [for (var i = 0; i < 7; i++) ((_weekStart - 1 + i) % 7) + 1];

  Future<void> _pick(int weekday) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: FitGenieTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(FitGenieTheme.radiusXL)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final type in WorkoutSchedule.types)
              ListTile(
                minVerticalPadding: 14,
                title: Text(WorkoutSchedule.label(type)),
                trailing: _days[weekday] == type
                    ? const Icon(Icons.check, color: FitGenieTheme.primary)
                    : null,
                onTap: () => Navigator.pop(ctx, type),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _days[weekday] = chosen;
    });
  }

  Future<void> _done() async {
    await WorkoutSchedule.save(weekStart: _weekStart, days: _days);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _skip() async {
    await WorkoutSchedule.skip();
    if (!mounted) return;
    Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return PopScope(
      canPop: !widget.firstTime,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _skip(); // back = skip, do not ask again
      },
      child: Scaffold(
        backgroundColor: FitGenieTheme.bg,
        appBar: AppBar(
          title: Text(_T.title),
          actions: [
            if (widget.firstTime)
              TextButton(onPressed: _skip, child: Text(_T.skip)),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: FitGenieTheme.screenPadding),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: FitGenieTheme.spaceSM),
                      child: Text(
                        _T.intro,
                        style: t.bodyMedium
                            ?.copyWith(color: FitGenieTheme.textSecondary),
                      ),
                    ),
                    Text(_T.weekStart, style: t.labelSmall),
                    const SizedBox(height: FitGenieTheme.spaceSM),
                    Wrap(
                      spacing: FitGenieTheme.spaceSM,
                      children: [
                        for (final d in const [1, 6, 7])
                          ChoiceChip(
                            label: Text(WorkoutSchedule.dayName(d)),
                            selected: _weekStart == d,
                            onSelected: (_) {
                              setState(() {
                                _weekStart = d;
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: FitGenieTheme.spaceMD),
                    Text(_T.perDay, style: t.labelSmall),
                    const SizedBox(height: FitGenieTheme.spaceXS),
                    for (final wd in _order)
                      InkWell(
                        onTap: () => _pick(wd),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 56),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(color: FitGenieTheme.border),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(WorkoutSchedule.dayName(wd),
                                    style: t.titleMedium),
                              ),
                              Text(
                                WorkoutSchedule.label(_days[wd] ?? 'rest'),
                                style: t.bodyMedium?.copyWith(
                                  color: (_days[wd] ?? 'rest') == 'rest'
                                      ? FitGenieTheme.muted
                                      : FitGenieTheme.primary,
                                ),
                              ),
                              const SizedBox(width: FitGenieTheme.spaceSM),
                              const Icon(Icons.chevron_right_rounded,
                                  color: FitGenieTheme.muted),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: FitGenieTheme.spaceMD),
                    Row(
                      children: [
                        const ProTag(compact: true),
                        const SizedBox(width: FitGenieTheme.spaceSM),
                        Expanded(
                          child: Text(
                            _T.proNote,
                            style: t.bodySmall
                                ?.copyWith(color: FitGenieTheme.muted),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: FitGenieTheme.spaceMD),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(FitGenieTheme.screenPadding),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _done,
                    style: FilledButton.styleFrom(
                      backgroundColor: FitGenieTheme.primary,
                      foregroundColor: FitGenieTheme.onPrimary,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(_T.done),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Workout hub row: the whole week at a glance, tap to change.
class WorkoutScheduleRow extends StatefulWidget {
  final VoidCallback? onChanged;

  const WorkoutScheduleRow({super.key, this.onChanged});

  @override
  State<WorkoutScheduleRow> createState() => _WorkoutScheduleRowState();
}

class _WorkoutScheduleRowState extends State<WorkoutScheduleRow> {
  Future<void> _open() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const WorkoutScheduleScreen()),
    );
    if (!mounted) return;
    setState(() {});
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final days = WorkoutSchedule.days();
    final start = WorkoutSchedule.weekStart;
    final today = DateTime.now().weekday;
    final order = [for (var i = 0; i < 7; i++) ((start - 1 + i) % 7) + 1];

    return FGCard(
      onTap: _open,
      padding: const EdgeInsets.all(FitGenieTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(_T.title, style: t.titleMedium)),
              Text(
                _T.change,
                style: t.bodySmall?.copyWith(color: FitGenieTheme.primary),
              ),
            ],
          ),
          const SizedBox(height: FitGenieTheme.spaceSM),
          Row(
            children: [
              for (final wd in order)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      children: [
                        Text(
                          WorkoutSchedule.shortDay(wd),
                          style: t.labelSmall?.copyWith(
                            color: wd == today
                                ? FitGenieTheme.text
                                : FitGenieTheme.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(FitGenieTheme.radiusSM),
                            border: Border.all(
                              color: wd == today
                                  ? FitGenieTheme.primary
                                  : FitGenieTheme.border,
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              WorkoutSchedule.shortLabel(days[wd] ?? 'rest'),
                              style: TextStyle(
                                fontSize: 10,
                                color: (days[wd] ?? 'rest') == 'rest'
                                    ? FitGenieTheme.muted
                                    : FitGenieTheme.text,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens the routine screen once per user (first time on the dashboard).
class WorkoutScheduleGate {
  WorkoutScheduleGate._();

  static bool _running = false;

  static Future<void> maybeShow(BuildContext context) async {
    if (_running) return;
    _running = true;
    try {
      if (WorkoutSchedule.asked) return;
      await WorkoutSchedule.restoreFromCloud();
      if (WorkoutSchedule.asked) return;
      if (!context.mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const WorkoutScheduleScreen(firstTime: true),
        ),
      );
    } finally {
      _running = false;
    }
  }
}
