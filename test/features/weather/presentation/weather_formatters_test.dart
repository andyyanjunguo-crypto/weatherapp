import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/presentation/weather_formatters.dart';

void main() {
  test('formatTemperature rounds to whole degrees', () {
    expect(formatTemperature(8.4), '8°');
    expect(formatTemperature(8.5), '9°');
    expect(formatTemperature(-0.4), '0°');
    expect(formatTemperature(-2.6), '-3°');
  });

  test('compassDirection maps degrees to 16 compass points', () {
    expect(compassDirection(0), 'N');
    expect(compassDirection(360), 'N');
    expect(compassDirection(11), 'N');
    expect(compassDirection(12), 'NNE');
    expect(compassDirection(90), 'E');
    expect(compassDirection(225), 'SW');
    expect(compassDirection(349), 'N');
  });

  test('dayLabel says Today for the same date, weekday otherwise', () {
    final today = DateTime(2026, 12, 11, 14, 45); // A Friday.
    expect(dayLabel(DateTime(2026, 12, 11), today: today), 'Today');
    expect(dayLabel(DateTime(2026, 12, 12), today: today), 'Sat');
    expect(dayLabel(DateTime(2026, 12, 14), today: today), 'Mon');
  });

  test('formatTime uses 24-hour wall-clock time', () {
    expect(formatTime(DateTime(2026, 12, 11, 9, 5)), '09:05');
  });
}
