import 'package:fitgenie/domain/quota_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('day keys', () {
    test('pads month and day', () {
      expect(dayKeyOf(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('isTodayKey compares the same local day', () {
      final now = DateTime(2026, 12, 10, 23, 59);
      expect(isTodayKey('2026-12-10', now), isTrue);
      expect(isTodayKey('2026-12-09', now), isFalse);
      expect(isTodayKey(null, now), isFalse);
    });

    test('next reset is local midnight', () {
      expect(nextQuotaReset(DateTime(2026, 12, 10, 22, 30)),
          DateTime(2026, 12, 11));
    });
  });

  group('week keys', () {
    test('ISO week numbers', () {
      expect(weekKeyOf(DateTime(2026, 1, 1)), '2026-W01');
      expect(weekKeyOf(DateTime(2026, 12, 10)), '2026-W50');
    });

    test('weekly quota reusable only in a new week', () {
      final now = DateTime(2026, 12, 10);
      expect(canUseWeeklyQuota(null, now), isTrue);
      expect(canUseWeeklyQuota('2026-W49', now), isTrue);
      expect(canUseWeeklyQuota('2026-W50', now), isFalse);
    });
  });

  group('quota math', () {
    test('remaining never goes negative', () {
      expect(quotaRemaining(5, 2), 3);
      expect(quotaRemaining(5, 5), 0);
      expect(quotaRemaining(5, 9), 0);
    });
  });

  group('quiet hours', () {
    test('window inside the same day', () {
      expect(
          isQuietTime(7 * 60,
              quietStartMinutes: 6 * 60, quietEndMinutes: 8 * 60),
          isTrue);
    });

    test('window wrapping midnight', () {
      expect(
          isQuietTime(23 * 60,
              quietStartMinutes: 22 * 60, quietEndMinutes: 7 * 60),
          isTrue);
      expect(
          isQuietTime(6 * 60,
              quietStartMinutes: 22 * 60, quietEndMinutes: 7 * 60),
          isTrue);
      expect(
          isQuietTime(12 * 60,
              quietStartMinutes: 22 * 60, quietEndMinutes: 7 * 60),
          isFalse);
    });

    test('empty window disables quiet hours', () {
      expect(
          isQuietTime(12 * 60,
              quietStartMinutes: 0, quietEndMinutes: 0),
          isFalse);
    });

    test('meal times inside quiet hours are dropped', () {
      final times = [
        (hour: 9, minute: 0),
        (hour: 13, minute: 30),
        (hour: 23, minute: 0),
      ];
      final kept = filterQuietHours(times,
          quietStartMinutes: 22 * 60, quietEndMinutes: 7 * 60);
      expect(kept.length, 2);
      expect(kept.any((t) => t.hour == 23), isFalse);
    });
  });
}
