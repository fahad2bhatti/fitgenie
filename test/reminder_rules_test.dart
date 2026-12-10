import 'package:fitgenie/domain/reminder_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('reminder rescheduling', () {
    test('does nothing on first run or when the plan did not change', () {
      expect(reminderActionsFor(previousPro: null, currentPro: true), isEmpty);
      expect(reminderActionsFor(previousPro: true, currentPro: true), isEmpty);
      expect(reminderActionsFor(previousPro: false, currentPro: false), isEmpty);
    });

    test('buying Pro reschedules meals and adds the weekly report', () {
      expect(reminderActionsFor(previousPro: false, currentPro: true), [
        ReminderAction.rescheduleMeals,
        ReminderAction.scheduleWeeklyReport,
      ]);
    });

    test('expiry reschedules meals and drops the weekly report', () {
      expect(reminderActionsFor(previousPro: true, currentPro: false), [
        ReminderAction.rescheduleMeals,
        ReminderAction.cancelWeeklyReport,
      ]);
    });
  });
}
