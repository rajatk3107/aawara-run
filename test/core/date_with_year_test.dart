import 'package:aawara_run/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 28);

  test('this year reads as before; other years add the year', () {
    expect(Fmt.dateWithYear(DateTime(2026, 11, 27), now: now), 'Fri, Nov 27');
    expect(
      Fmt.dateWithYear(DateTime(2019, 6, 8), now: now),
      'Sat, Jun 8, 2019',
    );
  });
}
