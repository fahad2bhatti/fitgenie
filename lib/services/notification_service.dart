// lib/services/notification_service.dart

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import '../core/app_strings.dart';
import '../core/hive_boxes.dart';
import '../core/app_navigator.dart';
import '../domain/quota_rules.dart';
import '../domain/reminder_rules.dart';
import 'pro_service.dart';
import '../screens/meal_plan_screen.dart';
import '../screens/weekly_report_screen.dart';

class NotificationService with WidgetsBindingObserver {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Motivation quotes live in AppStrings as push_quote_1 .. push_quote_10
  // (English + Roman Urdu). Each day gets a DIFFERENT quote.
  static const int _quoteCount = 10;
  static const int _motivationBaseId = 100; // IDs 100 .. 100+_motivationDays-1
  static const int _motivationDays = 30; // pre-schedule 30 days ahead
  static const String _customPrefsKey = 'notif_custom_settings';

  // Reminders follow the Pro state: scheduled at startup, re-scheduled when
  // the entitlement flips mid-session and re-checked on every app resume.
  bool _proListenerAttached = false;
  bool? _lastKnownPro;

  /// Call once after [initialize] (startup) - safe to call twice.
  void startProAwareReminders() {
    if (_proListenerAttached) return;
    _proListenerAttached = true;
    _lastKnownPro = ProService.instance.isPro;
    ProService.instance.addListener(_onProChanged);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // The entitlement may have expired while the app was in the background
    // (RevenueCat refresh / webhook), so re-apply the current plan's setup.
    _lastKnownPro = ProService.instance.isPro;
    unawaited(_applyReminderActions(const [
      ReminderAction.rescheduleMeals,
      ReminderAction.cancelWeeklyReport,
      ReminderAction.scheduleWeeklyReport,
    ]));
  }

  void _onProChanged() {
    final pro = ProService.instance.isPro;
    final actions =
        reminderActionsFor(previousPro: _lastKnownPro, currentPro: pro);
    if (actions.isEmpty) return;
    _lastKnownPro = pro;
    unawaited(_applyReminderActions(actions));
  }

  Future<void> _applyReminderActions(List<ReminderAction> actions) async {
    if (actions.contains(ReminderAction.rescheduleMeals)) {
      await scheduleMealReminders();
    }
    if (actions.contains(ReminderAction.cancelWeeklyReport)) {
      await cancelWeeklyReportReminder();
    }
    if (actions.contains(ReminderAction.scheduleWeeklyReport)) {
      await scheduleWeeklyReportReminder();
    }
  }

  Future<void> cancelWeeklyReportReminder() async {
    await _notifications.cancel(_weeklyReportId);
  }

  // ============ INITIALIZE ============
  Future<void> initialize() async {
    // Initialize timezone
    tz_data.initializeTimeZones();
    try {
      final tzName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Karachi'));
    }

    // Android settings
    const androidSettings =
        AndroidInitializationSettings('@drawable/ic_stat_fitgenie');

    // iOS settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Initialize
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();
  }

  // ============ REQUEST PERMISSIONS ============
  Future<void> _requestPermissions() async {
    // Request notification permission (Android 13+)
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  }

  // ============ ON NOTIFICATION TAPPED ============
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    _routeFromPayload(response.payload);
  }

  /// Tapping a meal reminder opens today's meal plan; the weekly report
  /// opens the report screen. Anything else just opens the app.
  Future<void> _routeFromPayload(String? payload) async {
    if (payload == null || payload.isEmpty) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final navigator = appNavigatorKey.currentState;
    if (navigator == null) return;
    switch (payload) {
      case 'meal_plan':
        await navigator.push(MaterialPageRoute(
          builder: (_) => MealPlanScreen(userId: uid),
        ));
      case 'weekly_report':
        await navigator.push(MaterialPageRoute(
          builder: (_) => WeeklyReportScreen(userId: uid),
        ));
    }
  }

  // ============ NOTIFICATION DETAILS ============
  NotificationDetails _getNotificationDetails({
    required String channelId,
    required String channelName,
    required String channelDescription,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@drawable/ic_stat_fitgenie',
        color: const Color(0xFF00E676),
        enableLights: true,
        enableVibration: true,
        playSound: true,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  // ============ SCHEDULE ALL DAILY NOTIFICATIONS ============
  Future<void> scheduleAllDailyNotifications() async {
    // Cancel existing notifications first
    await cancelAllNotifications();

    // 1. Morning Workout Reminder - 7:00 AM
    await _scheduleDailyNotification(
      id: 1,
      title: AppStrings.get('push_morning_title'),
      body: AppStrings.get('push_morning_body'),
      hour: 7,
      minute: 0,
      channelId: 'workout_reminder',
      channelName: AppStrings.get('push_workout_channel'),
      channelDescription: AppStrings.get('push_workout_channel_desc'),
    );

    // 2. Water Reminders - Every 2 hours (9 AM to 9 PM)
    await _scheduleWaterReminders();

    // 3. Lunch Calorie Log - 2:00 PM
    await _scheduleDailyNotification(
      id: 20,
      title: AppStrings.get('push_lunch_title'),
      body: AppStrings.get('push_lunch_body'),
      hour: 14,
      minute: 0,
      channelId: 'calorie_reminder',
      channelName: AppStrings.get('push_calorie_channel'),
      channelDescription: AppStrings.get('push_calorie_channel_desc'),
    );

    // 4. Daily Motivation - 6:00 PM
    await _scheduleMotivationNotifications(hour: 18, minute: 0);

    // 5. Evening Calorie Reminder - 8:00 PM
    await _scheduleDailyNotification(
      id: 22,
      title: AppStrings.get('push_evening_title'),
      body: AppStrings.get('push_evening_body'),
      hour: 20,
      minute: 0,
      channelId: 'calorie_reminder',
      channelName: AppStrings.get('push_calorie_channel'),
      channelDescription: AppStrings.get('push_calorie_channel_desc'),
    );

    debugPrint('✅ All notifications scheduled successfully!');
  }

  // ============ SCHEDULE WATER REMINDERS ============
  Future<void> _scheduleWaterReminders() async {
    // Water reminders every 2 hours: 9 AM, 11 AM, 1 PM, 3 PM, 5 PM, 7 PM, 9 PM
    final waterTimes = [9, 11, 13, 15, 17, 19, 21];

    for (int i = 0; i < waterTimes.length; i++) {
      await _scheduleDailyNotification(
        id: 10 + i, // IDs: 10, 11, 12, 13, 14, 15, 16
        title: AppStrings.get('push_water_title'),
        body: AppStrings.get('push_water_body'),
        hour: waterTimes[i],
        minute: 0,
        channelId: 'water_reminder',
        channelName: AppStrings.get('push_water_channel'),
        channelDescription: AppStrings.get('push_water_channel_desc'),
      );
    }
  }

  // ============ SCHEDULE MOTIVATION (NEW QUOTE EVERY DAY) ============
  Future<void> _scheduleMotivationNotifications({
    required int hour,
    required int minute,
  }) async {
    // Random starting point so users don't always begin with quote #1,
    // then walk through all quotes in order (no repeats until all 10 are used).
    final start = Random().nextInt(_quoteCount);

    for (int i = 0; i < _motivationDays; i++) {
      final quoteNo = ((start + i) % _quoteCount) + 1;
      await _scheduleDailyNotification(
        id: _motivationBaseId + i,
        title: AppStrings.get('push_motivation_title'),
        body: AppStrings.get('push_quote_$quoteNo'),
        hour: hour,
        minute: minute,
        channelId: 'motivation',
        channelName: AppStrings.get('push_motivation_channel'),
        channelDescription: AppStrings.get('push_motivation_channel_desc'),
        repeatDaily: false,
        dayOffset: i,
      );
    }
  }

  // ============ SCHEDULE DAILY NOTIFICATION ============
  Future<void> _scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    required String channelDescription,
    bool repeatDaily = true,
    int dayOffset = 0,
    String? payload,
  }) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (repeatDaily) {
        // If time has passed today, schedule for tomorrow
        if (scheduledDate.isBefore(now)) {
          scheduledDate = scheduledDate.add(const Duration(days: 1));
        }
      } else {
        // One-off notification on a specific day (today + dayOffset)
        scheduledDate = scheduledDate.add(Duration(days: dayOffset));
        if (scheduledDate.isBefore(now)) return; // today's slot already passed
      }

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        _getNotificationDetails(
          channelId: channelId,
          channelName: channelName,
          channelDescription: channelDescription,
        ),
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: repeatDaily
            ? DateTimeComponents.time
            : null, // Repeat daily or one-off
      );

      debugPrint('📅 Scheduled: $title at $hour:$minute');
    } catch (e) {
      debugPrint('❌ Error scheduling notification: $e');
    }
  }

  // ============ SCHEDULE FROM SAVED SETTINGS (OR DEFAULTS) ============
  Future<void> scheduleFromSavedOrDefault() async {
    try {
      final raw = HiveBoxes.settingsBox.get(_customPrefsKey);
      if (raw is Map) {
        final m = Map<String, dynamic>.from(raw);
        await scheduleCustomNotifications(
          workoutEnabled: m['workoutEnabled'] ?? true,
          workoutHour: m['workoutHour'] ?? 7,
          workoutMinute: m['workoutMinute'] ?? 0,
          waterEnabled: m['waterEnabled'] ?? true,
          waterIntervalHours: m['waterIntervalHours'] ?? 2,
          lunchEnabled: m['lunchEnabled'] ?? true,
          lunchHour: m['lunchHour'] ?? 14,
          lunchMinute: m['lunchMinute'] ?? 0,
          motivationEnabled: m['motivationEnabled'] ?? true,
          motivationHour: m['motivationHour'] ?? 18,
          motivationMinute: m['motivationMinute'] ?? 0,
          eveningEnabled: m['eveningEnabled'] ?? true,
          eveningHour: m['eveningHour'] ?? 20,
          eveningMinute: m['eveningMinute'] ?? 0,
        );
        return;
      }
    } catch (e) {
      debugPrint('Saved notification prefs unavailable, using defaults: $e');
    }
    await scheduleAllDailyNotifications();
  }

  // ============ SHOW INSTANT NOTIFICATION ============
  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title,
      body,
      _getNotificationDetails(
        channelId: 'instant',
        channelName: AppStrings.get('push_instant_channel'),
        channelDescription: AppStrings.get('push_instant_channel_desc'),
      ),
    );
  }

  // ============ SHOW GOAL ACHIEVED NOTIFICATION ============
  Future<void> showGoalAchievedNotification(String goalName) async {
    await showInstantNotification(
      title: AppStrings.get('push_goal_title'),
      body: AppStrings.get('push_goal_body', params: {'goal': goalName}),
    );
  }

  // ============ SHOW WORKOUT COMPLETED NOTIFICATION ============
  Future<void> showWorkoutCompletedNotification() async {
    await showInstantNotification(
      title: AppStrings.get('push_done_title'),
      body: AppStrings.get('push_done_body'),
    );
  }

  // ============ CANCEL ALL NOTIFICATIONS ============
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    debugPrint('🗑️ All notifications cancelled');
  }

  // ============ CANCEL SPECIFIC NOTIFICATION ============
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  // ============ CHECK PENDING NOTIFICATIONS ============
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // ============ SCHEDULE CUSTOM NOTIFICATIONS ============
  Future<void> scheduleCustomNotifications({
    required bool workoutEnabled,
    required int workoutHour,
    required int workoutMinute,
    required bool waterEnabled,
    required int waterIntervalHours,
    required bool lunchEnabled,
    required int lunchHour,
    required int lunchMinute,
    required bool motivationEnabled,
    required int motivationHour,
    required int motivationMinute,
    required bool eveningEnabled,
    required int eveningHour,
    required int eveningMinute,
  }) async {
    // Persist locally so app launch can re-apply the user's custom settings
    try {
      await HiveBoxes.settingsBox.put(_customPrefsKey, {
        'workoutEnabled': workoutEnabled,
        'workoutHour': workoutHour,
        'workoutMinute': workoutMinute,
        'waterEnabled': waterEnabled,
        'waterIntervalHours': waterIntervalHours,
        'lunchEnabled': lunchEnabled,
        'lunchHour': lunchHour,
        'lunchMinute': lunchMinute,
        'motivationEnabled': motivationEnabled,
        'motivationHour': motivationHour,
        'motivationMinute': motivationMinute,
        'eveningEnabled': eveningEnabled,
        'eveningHour': eveningHour,
        'eveningMinute': eveningMinute,
      });
    } catch (e) {
      debugPrint('Could not save notification prefs locally: $e');
    }

    // Cancel all existing notifications first
    await cancelAllNotifications();

    // 1. Workout Reminder
    if (workoutEnabled) {
      await _scheduleDailyNotification(
        id: 1,
        title: AppStrings.get('push_morning_title'),
        body: AppStrings.get('push_morning_body'),
        hour: workoutHour,
        minute: workoutMinute,
        channelId: 'workout_reminder',
        channelName: AppStrings.get('push_workout_channel'),
        channelDescription: AppStrings.get('push_workout_channel_desc'),
      );
    }

    // 2. Water Reminders
    if (waterEnabled) {
      await _scheduleCustomWaterReminders(waterIntervalHours);
    }

    // 3. Lunch Reminder
    if (lunchEnabled) {
      await _scheduleDailyNotification(
        id: 20,
        title: AppStrings.get('push_lunch_title'),
        body: AppStrings.get('push_lunch_body'),
        hour: lunchHour,
        minute: lunchMinute,
        channelId: 'calorie_reminder',
        channelName: AppStrings.get('push_calorie_channel'),
        channelDescription: AppStrings.get('push_calorie_channel_desc'),
      );
    }

    // 4. Motivation
    if (motivationEnabled) {
      await _scheduleMotivationNotifications(
        hour: motivationHour,
        minute: motivationMinute,
      );
    }

    // 5. Evening Reminder
    if (eveningEnabled) {
      await _scheduleDailyNotification(
        id: 22,
        title: AppStrings.get('push_evening_title'),
        body: AppStrings.get('push_evening_body'),
        hour: eveningHour,
        minute: eveningMinute,
        channelId: 'calorie_reminder',
        channelName: AppStrings.get('push_calorie_channel'),
        channelDescription: AppStrings.get('push_calorie_channel_desc'),
      );
    }

    debugPrint('✅ Custom notifications scheduled!');
  }

// ============ SCHEDULE CUSTOM WATER REMINDERS ============
  Future<void> _scheduleCustomWaterReminders(int intervalHours) async {
    int id = 10;
    for (int hour = 9; hour <= 21; hour += intervalHours) {
      await _scheduleDailyNotification(
        id: id++,
        title: AppStrings.get('push_water_title'),
        body: AppStrings.get('push_water_body'),
        hour: hour,
        minute: 0,
        channelId: 'water_reminder',
        channelName: AppStrings.get('push_water_channel'),
        channelDescription: AppStrings.get('push_water_channel_desc'),
      );
    }
  }

  // ============ MEAL REMINDERS (PRO: CUSTOM + QUIET HOURS) ============
  static const String _mealPrefsKey = 'meal_reminder_settings';
  static const int _mealReminderBaseId = 40;
  static const int _weeklyReportId = 50;

  static const Map<String, dynamic> _defaultMealReminders = {
    'enabled': true,
    'breakfastHour': 9,
    'breakfastMinute': 0,
    'lunchHour': 13,
    'lunchMinute': 30,
    'dinnerHour': 20,
    'dinnerMinute': 0,
    'quietStartHour': 22,
    'quietStartMinute': 0,
    'quietEndHour': 7,
    'quietEndMinute': 0,
  };

  /// Free users always get these fixed times.
  static const int _freeBreakfastHour = 9;
  static const int _freeBreakfastMinute = 0;
  static const int _freeLunchHour = 13;
  static const int _freeLunchMinute = 30;
  static const int _freeDinnerHour = 20;
  static const int _freeDinnerMinute = 0;

  int _intPref(dynamic value, int fallback) =>
      value is num ? value.toInt() : fallback;

  /// Saved meal reminder settings with defaults filled in.
  Map<String, dynamic> mealReminderSettings() {
    final result = Map<String, dynamic>.from(_defaultMealReminders);
    try {
      final raw = HiveBoxes.settingsBox.get(_mealPrefsKey);
      if (raw is Map) result.addAll(Map<String, dynamic>.from(raw));
    } catch (e) {
      debugPrint('Meal reminder prefs read failed: $e');
    }
    return result;
  }

  Future<void> saveMealReminderSettings(Map<String, dynamic> updates) async {
    final merged = mealReminderSettings()..addAll(updates);
    try {
      await HiveBoxes.settingsBox.put(_mealPrefsKey, merged);
    } catch (e) {
      debugPrint('Meal reminder prefs save failed: $e');
    }
    await scheduleMealReminders();
  }

  Future<void> cancelMealReminders() async {
    for (var i = 0; i < 3; i++) {
      await _notifications.cancel(_mealReminderBaseId + i);
    }
  }

  /// Schedules breakfast/lunch/dinner. Free = fixed times, no quiet hours.
  /// Pro = own times, and reminders inside quiet hours are skipped.
  Future<void> scheduleMealReminders() async {
    await cancelMealReminders();
    final settings = mealReminderSettings();
    if (settings['enabled'] != true) return;

    final isPro = ProService.instance.isPro;
    final quietStart = isPro
        ? _intPref(settings['quietStartHour'], 22) * 60 +
            _intPref(settings['quietStartMinute'], 0)
        : 0;
    final quietEnd = isPro
        ? _intPref(settings['quietEndHour'], 7) * 60 +
            _intPref(settings['quietEndMinute'], 0)
        : 0;

    final slots = <({int hour, int minute, String body})>[
      (
        hour:
            isPro ? _intPref(settings['breakfastHour'], 9) : _freeBreakfastHour,
        minute: isPro
            ? _intPref(settings['breakfastMinute'], 0)
            : _freeBreakfastMinute,
        body: AppStrings.get('meal_notif_body_breakfast'),
      ),
      (
        hour: isPro ? _intPref(settings['lunchHour'], 13) : _freeLunchHour,
        minute:
            isPro ? _intPref(settings['lunchMinute'], 30) : _freeLunchMinute,
        body: AppStrings.get('meal_notif_body_lunch'),
      ),
      (
        hour: isPro ? _intPref(settings['dinnerHour'], 20) : _freeDinnerHour,
        minute:
            isPro ? _intPref(settings['dinnerMinute'], 0) : _freeDinnerMinute,
        body: AppStrings.get('meal_notif_body_dinner'),
      ),
    ];

    for (var i = 0; i < slots.length; i++) {
      final slot = slots[i];
      if (isPro &&
          isQuietTime(slot.hour * 60 + slot.minute,
              quietStartMinutes: quietStart, quietEndMinutes: quietEnd)) {
        continue;
      }
      await _scheduleDailyNotification(
        id: _mealReminderBaseId + i,
        title: AppStrings.get('meal_notif_title'),
        body: slot.body,
        hour: slot.hour,
        minute: slot.minute,
        channelId: 'meal_reminders',
        channelName: AppStrings.get('meal_push_channel'),
        channelDescription: AppStrings.get('meal_push_channel_desc'),
        payload: 'meal_plan',
      );
    }
  }

  /// Sunday-evening weekly report reminder. Pro only (re-locks on expiry).
  Future<void> scheduleWeeklyReportReminder() async {
    await _notifications.cancel(_weeklyReportId);
    if (!ProService.instance.isPro) return;
    try {
      final now = tz.TZDateTime.now(tz.local);
      var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, 19, 0);
      while (next.weekday != DateTime.sunday || next.isBefore(now)) {
        next = next.add(const Duration(days: 1));
      }
      await _notifications.zonedSchedule(
        _weeklyReportId,
        AppStrings.get('push_report_title'),
        AppStrings.get('push_report_body'),
        next,
        _getNotificationDetails(
          channelId: 'weekly_report',
          channelName: AppStrings.get('push_report_channel'),
          channelDescription: AppStrings.get('push_report_channel_desc'),
        ),
        payload: 'weekly_report',
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (e) {
      debugPrint('Weekly report reminder failed: $e');
    }
  }
}
