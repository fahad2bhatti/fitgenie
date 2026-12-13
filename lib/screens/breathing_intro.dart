// lib/screens/breathing_intro.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../app/fitgenie_theme.dart';
import '../core/app_strings.dart';
import '../core/hive_boxes.dart';

// ============================================================
// 🫁 BREATHING INTRO
// Guided workout se pehle: 4s andar, 4s bahar, 3 cycles.
// ============================================================

/// Hive settings for the breathing intro (on/off + once per day).
class BreathingIntroPrefs {
  static const String _enabledKey = 'breathing_intro_enabled';
  static const String _shownKey = 'breathing_shown_date';

  /// Settings box is opened in main(); open it here too if that failed.
  static Box? get _box {
    try {
      if (Hive.isBoxOpen('settings_box')) return HiveBoxes.settingsBox;
    } catch (e) {
      debugPrint('Breathing intro box error: $e');
    }
    return null;
  }

  static bool get enabled {
    try {
      final box = _box;
      if (box == null) return true; // default on
      return box.get(_enabledKey, defaultValue: true) as bool;
    } catch (e) {
      debugPrint('Breathing intro read error: $e');
      return true;
    }
  }

  static Future<void> setEnabled(bool value) async {
    try {
      await _box?.put(_enabledKey, value);
    } catch (e) {
      debugPrint('Breathing intro save error: $e');
    }
  }

  static String get _today {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static bool get shownToday {
    try {
      return _box?.get(_shownKey) == _today;
    } catch (e) {
      debugPrint('Breathing intro date read error: $e');
      return false;
    }
  }

  static Future<void> markShown() async {
    try {
      await _box?.put(_shownKey, _today);
    } catch (e) {
      debugPrint('Breathing intro date save error: $e');
    }
  }
}

class BreathingIntro extends StatefulWidget {
  const BreathingIntro({super.key, required this.onDone});

  /// Called once, on finish or on skip.
  final VoidCallback onDone;

  @override
  State<BreathingIntro> createState() => _BreathingIntroState();
}

class _BreathingIntroState extends State<BreathingIntro>
    with SingleTickerProviderStateMixin {
  static const int _cycles = 3;
  static const Duration _phase = Duration(seconds: 4);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _phase,
  );
  late final Animation<double> _fill =
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

  bool _breatheIn = true;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    for (var i = 0; i < _cycles; i++) {
      if (!mounted) return;
      setState(() => _breatheIn = true);
      HapticFeedback.lightImpact();
      await _controller.forward(from: 0);
      if (!mounted) return;
      setState(() => _breatheIn = false);
      HapticFeedback.lightImpact();
      await _controller.reverse();
    }
    if (mounted) _finish();
  }

  void _finish() {
    if (_done) return;
    _done = true;
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final radius = MediaQuery.of(context).size.width;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish();
      },
      child: Scaffold(
        backgroundColor: FitGenieTheme.background,
        body: Stack(
          children: [
            // Blue fill: rises on breathe in, falls on breathe out.
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedBuilder(
                animation: _fill,
                builder: (context, _) => FractionallySizedBox(
                  heightFactor: 0.22 + 0.43 * _fill.value,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: FitGenieTheme.primary,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.elliptical(radius, 90),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          0, 8, FitGenieTheme.screenPadding, 0),
                      child: TextButton(
                        onPressed: _finish,
                        child: Text(
                          AppStrings.get('skip'),
                          style: const TextStyle(
                            color: FitGenieTheme.textSecondary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      AppStrings.get(
                        _breatheIn ? 'breathe_in' : 'breathe_out',
                      ),
                      key: ValueKey<bool>(_breatheIn),
                      style: t.displaySmall?.copyWith(
                        color: FitGenieTheme.text,
                      ),
                    ),
                  ),
                  const Spacer(flex: 2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
