// lib/screens/top_lifts_screen.dart
// top-lifts-v1
//
// Easy wizard: pick your top 3 exercises (search + body part chips).
// Also holds the hub row (TopLiftsRow).

import 'package:flutter/material.dart';

import '../app/fitgenie_theme.dart';
import '../core/language_provider.dart';
import '../data/exercise_data.dart';
import '../data/workout_plans_data.dart';
import '../services/top_lifts.dart';
import '../widgets/fg_card.dart';
import 'workout_screen.dart' show ActiveWorkoutScreen;

class _T {
  _T._();
  static bool get _en => LanguageProvider().isEnglish;
  static String get title => _en ? 'My top 3' : 'Meri top 3';
  static String get rowSub => _en
      ? 'Pick the 3 exercises you care about most'
      : 'Apni 3 sabse khaas exercises chuno';
  static String get choose => _en ? 'Choose' : 'Chuno';
  static String get change => _en ? 'Change' : 'Badlo';
  static String get start => _en ? 'Start' : 'Shuru karo';
  static String get search => _en ? 'Search exercises' : 'Exercise dhundo';
  static String get all => _en ? 'All' : 'Sab';
  static String get done => _en ? 'Done' : 'Ho gaya';
  static String get pickHint => _en ? 'Pick up to 3' : 'Zyada se zyada 3 chuno';
}

String _cap(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

class TopLiftsScreen extends StatefulWidget {
  const TopLiftsScreen({super.key});

  @override
  State<TopLiftsScreen> createState() => _TopLiftsScreenState();
}

class _TopLiftsScreenState extends State<TopLiftsScreen> {
  late final List<Exercise> _all = ExerciseData.getAllExercises();
  late final List<String> _parts = {for (final e in _all) e.bodyPart}.toList();
  final List<String> _picked = TopLifts.ids();
  String _part = '';
  String _query = '';

  String? _nameOf(String id) {
    for (final e in _all) {
      if (e.id == id) return e.name;
    }
    return null;
  }

  void _toggle(String id) {
    setState(() {
      if (_picked.contains(id)) {
        _picked.remove(id);
      } else if (_picked.length < TopLifts.max) {
        _picked.add(id);
      }
    });
  }

  Future<void> _finish() async {
    await TopLifts.save(_picked);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Widget _slot(int i, TextTheme t) {
    final has = i < _picked.length;
    final name = has ? _nameOf(_picked[i]) : null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(FitGenieTheme.radiusMD),
      side: BorderSide(
        color: has ? FitGenieTheme.primary : FitGenieTheme.border,
      ),
    );
    return Material(
      color: has
          ? FitGenieTheme.primary.withValues(alpha: 0.08)
          : FitGenieTheme.card,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: has
            ? () {
                setState(() {
                  _picked.removeAt(i);
                });
              }
            : null,
        child: SizedBox(
          height: 76,
          child: Padding(
            padding: const EdgeInsets.all(FitGenieTheme.spaceSM),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${i + 1}',
                  style: t.headlineSmall?.copyWith(
                    color: has ? FitGenieTheme.primary : FitGenieTheme.muted,
                  ),
                ),
                Text(
                  name ?? '—',
                  style: t.bodySmall?.copyWith(
                    color: has ? FitGenieTheme.text : FitGenieTheme.muted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final q = _query.trim().toLowerCase();
    final list = _all
        .where((e) =>
            (_part.isEmpty || e.bodyPart == _part) &&
            (q.isEmpty || e.name.toLowerCase().contains(q)))
        .toList();

    return Scaffold(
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
                FitGenieTheme.spaceSM,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < TopLifts.max; i++) ...[
                        if (i > 0) const SizedBox(width: FitGenieTheme.spaceSM),
                        Expanded(child: _slot(i, t)),
                      ],
                    ],
                  ),
                  const SizedBox(height: FitGenieTheme.spaceSM),
                  Text(
                    _T.pickHint,
                    style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                  ),
                  const SizedBox(height: FitGenieTheme.spaceSM),
                  TextField(
                    onChanged: (v) {
                      setState(() {
                        _query = v;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: _T.search,
                      prefixIcon: const Icon(Icons.search_rounded),
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: FitGenieTheme.screenPadding),
                children: [
                  for (final part in ['', ..._parts])
                    Padding(
                      padding:
                          const EdgeInsets.only(right: FitGenieTheme.spaceSM),
                      child: ChoiceChip(
                        label: Text(part.isEmpty ? _T.all : _cap(part)),
                        selected: _part == part,
                        onSelected: (_) {
                          setState(() {
                            _part = part;
                          });
                        },
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                    horizontal: FitGenieTheme.screenPadding),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final e = list[i];
                  final selected = _picked.contains(e.id);
                  return InkWell(
                    onTap: () => _toggle(e.id),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  e.name,
                                  style: t.titleMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${_cap(e.bodyPart)} · ${_cap(e.equipment)}',
                                  style: t.bodySmall
                                      ?.copyWith(color: FitGenieTheme.muted),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(FitGenieTheme.screenPadding),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _picked.isEmpty ? null : _finish,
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
    );
  }
}

/// Hub row: your top 3 with Change / Start.
class TopLiftsRow extends StatefulWidget {
  final String userId;

  const TopLiftsRow({super.key, required this.userId});

  @override
  State<TopLiftsRow> createState() => _TopLiftsRowState();
}

class _TopLiftsRowState extends State<TopLiftsRow> {
  Future<void> _edit() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TopLiftsScreen()),
    );
    if (!mounted) return;
    setState(() {});
  }

  WorkoutPlan _planOf(List<Exercise> lifts) {
    final muscles = <String>{for (final e in lifts) ...e.musclesWorked};
    return WorkoutPlan(
      id: 'top3_custom',
      name: _T.title,
      subtitle: lifts.map((e) => e.name).join(' · '),
      emoji: '',
      color: 0xFF6B6BFF,
      difficulty: 'intermediate',
      estimatedMinutes: lifts.length * 10,
      description: '',
      exercises: [
        for (final e in lifts)
          PlanExercise(
            exerciseId: e.id,
            sets: 3,
            reps: '8-10',
            restSeconds: 90,
          ),
      ],
      targetMuscles: muscles.toList(),
      category: 'full_body',
    );
  }

  void _start(List<Exercise> lifts) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ActiveWorkoutScreen(
          userId: widget.userId,
          workoutType: 'full_body',
          workoutTitle: _T.title,
          plan: _planOf(lifts),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final lifts = TopLifts.exercises();

    if (lifts.isEmpty) {
      return FGCard(
        padding: const EdgeInsets.all(FitGenieTheme.spaceMD),
        onTap: _edit,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_T.title, style: t.headlineSmall),
                  const SizedBox(height: FitGenieTheme.spaceXS),
                  Text(
                    _T.rowSub,
                    style: t.bodySmall?.copyWith(color: FitGenieTheme.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: FitGenieTheme.spaceSM),
            FilledButton(
              onPressed: _edit,
              style: FilledButton.styleFrom(
                backgroundColor: FitGenieTheme.primary,
                foregroundColor: FitGenieTheme.onPrimary,
                minimumSize: const Size(0, 48),
              ),
              child: Text(_T.choose),
            ),
          ],
        ),
      );
    }

    return FGCard(
      padding: const EdgeInsets.all(FitGenieTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_T.title, style: t.headlineSmall),
          const SizedBox(height: FitGenieTheme.spaceSM),
          for (var i = 0; i < lifts.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      '${i + 1}',
                      style:
                          t.titleMedium?.copyWith(color: FitGenieTheme.primary),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      lifts[i].name,
                      style: t.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: FitGenieTheme.spaceSM),
          Row(
            children: [
              TextButton(
                onPressed: _edit,
                style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                child: Text(_T.change),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _start(lifts),
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                style: FilledButton.styleFrom(
                  backgroundColor: FitGenieTheme.primary,
                  foregroundColor: FitGenieTheme.onPrimary,
                  minimumSize: const Size(0, 48),
                ),
                label: Text(_T.start),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
