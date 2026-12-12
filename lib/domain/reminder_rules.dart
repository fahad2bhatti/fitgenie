// lib/domain/reminder_rules.dart
//
// Which reminders have to be touched when the Pro state changes. Kept pure so
// the behaviour can be unit-tested without the notification plugin.
//
//   meal reminders: free = fixed times, Pro = own times + quiet hours
//   weekly report reminder: Pro only

/// One thing the scheduler must do after a Pro state change.
enum ReminderAction {
  /// Re-schedule breakfast/lunch/dinner (times and quiet hours follow the plan).
  rescheduleMeals,

  /// The user lost Pro: the weekly report push must stop firing.
  cancelWeeklyReport,

  /// The user just got Pro mid-session: schedule the weekly report push now.
  scheduleWeeklyReport,
}

/// Actions needed to move the scheduled reminders to [currentPro].
///
/// [previousPro] is null on the first call, when the startup scheduling has
/// already run - so nothing is repeated.
List<ReminderAction> reminderActionsFor({
  required bool? previousPro,
  required bool currentPro,
}) {
  if (previousPro == null || previousPro == currentPro) return const [];
  return currentPro
      ? const [
          ReminderAction.rescheduleMeals,
          ReminderAction.scheduleWeeklyReport
        ]
      : const [
          ReminderAction.rescheduleMeals,
          ReminderAction.cancelWeeklyReport
        ];
}
