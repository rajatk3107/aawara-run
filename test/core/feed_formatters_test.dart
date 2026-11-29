import 'package:aawara_run/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 29, 16, 46);

  test('feed dates read like a feed', () {
    expect(
      Fmt.feedDate(DateTime(2026, 11, 29, 7, 11), now: now),
      'Today at 7:11 AM',
    );
    expect(
      Fmt.feedDate(DateTime(2026, 11, 28, 7, 21), now: now),
      'Yesterday at 7:21 AM',
    );
    expect(
      Fmt.feedDate(DateTime(2026, 11, 27, 19, 39), now: now),
      'November 27 at 7:39 PM',
    );
    expect(
      Fmt.feedDate(DateTime(2025, 1, 2, 6), now: now),
      'January 2, 2025 at 6:00 AM',
    );
  });

  test('short durations', () {
    expect(
      Fmt.durationShort(const Duration(hours: 1, minutes: 44, seconds: 9)),
      '1h 44m',
    );
    expect(
      Fmt.durationShort(const Duration(minutes: 32, seconds: 10)),
      '32m 10s',
    );
    expect(Fmt.durationShort(const Duration(seconds: 45)), '45s');
  });

  test('thousands separators', () {
    expect(Fmt.thousands(3582.5), '3,582');
    expect(Fmt.thousands(999), '999');
    expect(Fmt.thousands(1234567), '1,234,567');
    expect(Fmt.thousands(0), '0');
  });
}
