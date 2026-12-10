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
      expect(isQuietTime(12 * 60, quietStartMinutes: 0, quietEndMinutes: 0),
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

  group('server quota parsing', () {
    test('parses a 429 quota body', () {
      final q = ServerQuota.tryParse(
        429,
        '{"error":"quota","limit":3,"used":3,"period":"day",'
            '"resetAt":"2026-12-11T00:00:00.000Z","pro":true}',
      );
      expect(q, isNotNull);
      expect(q!.limit, 3);
      expect(q.period, 'day');
      expect(q.pro, isTrue);
      expect(q.resetAt, DateTime.parse('2026-12-11T00:00:00.000Z').toLocal());
    });

    test('ignores rate-limit and other statuses', () {
      expect(ServerQuota.tryParse(429, '{"error":"rate_limited"}'), isNull);
      expect(ServerQuota.tryParse(502, '{"error":"quota","limit":1}'), isNull);
      expect(ServerQuota.tryParse(429, 'not json'), isNull);
    });

    test('reset label is short and readable', () {
      expect(formatQuotaReset(DateTime(2026, 12, 11, 5, 0)),
          '11 Dec, 5:00 AM');
      expect(formatQuotaReset(DateTime(2026, 1, 2, 0, 5)),
          '2 Jan, 12:05 AM');
      expect(formatQuotaReset(DateTime(2026, 7, 9, 13, 30)),
          '9 Jul, 1:30 PM');
      expect(formatQuotaReset(null), '');
    });
  });
}
