import 'package:carex_app/core/utils/date_formats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats clock time in a 12-hour format', () {
    expect(formatClockTime(DateTime(2026, 11, 22, 9, 14)), '09:14 AM');
    expect(formatClockTime(DateTime(2026, 11, 22, 0, 5)), '12:05 AM');
    expect(formatClockTime(DateTime(2026, 11, 22, 13, 0)), '01:00 PM');
  });

  test('formats dates as short month and day', () {
    expect(formatShortDate(DateTime(2026, 8, 28)), 'Aug 28');
    expect(formatShortDate(DateTime(2026, 3, 2)), 'Mar 2');
  });

  test('formats month, day and year', () {
    expect(formatMonthDayYear(DateTime(2027, 11, 14)), 'Nov 14, 2027');
  });

  test('greets according to the time of day', () {
    expect(greetingForTime(DateTime(2026, 11, 22, 8)), 'Good morning');
    expect(greetingForTime(DateTime(2026, 11, 22, 14)), 'Good afternoon');
    expect(greetingForTime(DateTime(2026, 11, 22, 20)), 'Good evening');
  });
}
