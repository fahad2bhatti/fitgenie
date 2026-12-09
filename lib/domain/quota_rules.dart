// lib/domain/quota_rules.dart
//
// Small pure helpers shared by the quota services and the meal reminder
// scheduler. Kept dependency-free so they can be unit-tested.

/// Local `yyyy-MM-dd` key used by the quote/usage documents.
String dayKeyOf(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

/// ISO-8601 week key, e.g. `2026-W50`. Weeks start on Monday.
String weekKeyOf(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  // Thursday of the current ISO week decides the ISO year.
  final thursday = day.add(Duration(days: 4 - day.weekday));
  final firstThursday = DateTime(thursday.year, 1, 4);
  final firstWeekThursday = firstThursday
      .add(Duration(days: 4 - firstThursday.weekday));
  final week =
      1 + (thursday.difference(firstWeekThursday).inDays / 7).round();
  return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
}

/// Remaining uses for a short period, never negative.
int quotaRemaining(int limit, int used) {
  final left = limit - used;
  return left < 0 ? 0 : left;
}

/// A weekly quota can be used when nothing was used in the current week.
bool canUseWeeklyQuota(String? lastWeekKey, DateTime now) =>
    lastWeekKey != weekKeyOf(now);

/// The stored day key still belongs to today.
bool isTodayKey(String? storedDayKey, DateTime now) =>
    storedDayKey == dayKeyOf(now);

/// Next local midnight (when daily quotas reset).
DateTime nextQuotaReset(DateTime now) =>
    DateTime(now.year, now.month, now.day).add(const Duration(days: 1));

/// True when `minutesFromMidnight` falls inside the quiet window.
/// Windows may wrap over midnight (22:00 -> 07:00).
bool isQuietTime(
  int minutesFromMidnight, {
  required int quietStartMinutes,
  required int quietEndMinutes,
}) {
  if (quietStartMinutes == quietEndMinutes) return false;
  if (quietStartMinutes < quietEndMinutes) {
    return minutesFromMidnight >= quietStartMinutes &&
        minutesFromMidnight < quietEndMinutes;
  }
  return minutesFromMidnight >= quietStartMinutes ||
      minutesFromMidnight < quietEndMinutes;
}

/// Drops meal reminder times that land inside quiet hours.
List<({int hour, int minute})> filterQuietHours(
  List<({int hour, int minute})> times, {
  required int quietStartMinutes,
  required int quietEndMinutes,
}) {
  if (quietStartMinutes == quietEndMinutes) return times;
  return times
      .where((t) => !isQuietTime(
            t.hour * 60 + t.minute,
            quietStartMinutes: quietStartMinutes,
            quietEndMinutes: quietEndMinutes,
          ))
      .toList();
}
