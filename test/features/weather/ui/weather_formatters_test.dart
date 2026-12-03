import 'package:atmos_weather/features/weather/ui/weather_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Built from local times, so the expectations hold in any time zone.
  group('formatClockTime', () {
    test('uses a 12-hour clock with AM/PM', () {
      expect(formatClockTime(DateTime(2026, 12, 2, 17, 39).toUtc()), '5:39 PM');
      expect(formatClockTime(DateTime(2026, 12, 2, 9, 5).toUtc()), '9:05 AM');
    });

    test('handles midnight and noon', () {
      expect(formatClockTime(DateTime(2026, 12, 2).toUtc()), '12:00 AM');
      expect(formatClockTime(DateTime(2026, 12, 2, 12).toUtc()), '12:00 PM');
    });
  });

  test('formatLongDate gives weekday, month and day', () {
    expect(
      formatLongDate(DateTime(2026, 12, 2, 12).toUtc()),
      'Wednesday, Dec 2',
    );
    expect(formatLongDate(DateTime(2027, 1, 31, 12).toUtc()), 'Sunday, Jan 31');
  });
}
