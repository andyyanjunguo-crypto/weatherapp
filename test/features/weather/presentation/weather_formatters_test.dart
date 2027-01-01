import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/settings/domain/entities/unit_preferences.dart';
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

  group('with US units', () {
    const us = UnitPreferences(
      temperature: TemperatureUnit.fahrenheit,
      windSpeed: WindSpeedUnit.milesPerHour,
      timeFormat: TimeFormat.twelveHour,
    );

    test('converts temperature, wind and distance', () {
      expect(formatTemperature(0, us), '32°');
      expect(formatTemperature(-40, us), '-40°');
      expect(formatWindSpeed(100, us), '62 mph');
      expect(formatVisibility(16093, us), '10 mi');
    });

    test('uses 12-hour time', () {
      expect(formatTime(DateTime(2026, 12, 11, 0, 5), us), '12:05 AM');
      expect(formatHour(DateTime(2026, 12, 11, 15), us), '3 PM');
    });

    test('compares with yesterday in the displayed unit', () {
      expect(
        compareWithYesterday(today: 10, yesterday: 5, units: us),
        '9° warmer than yesterday',
      );
    });
  });

  group('precipitation and pressure', () {
    const imperial = UnitPreferences(
      precipitation: PrecipitationUnit.inches,
      pressure: PressureUnit.inchesOfMercury,
    );

    test('default to mm with one decimal and whole hPa', () {
      expect(formatPrecipitation(4.25), '4.3 mm');
      expect(formatPressure(1020.7), '1021 hPa');
    });

    test('convert to inches and inches of mercury', () {
      expect(formatPrecipitation(25.4, imperial), '1.00 in');
      expect(formatPrecipitation(1.3, imperial), '0.05 in');
      expect(formatPressure(1013.25, imperial), '29.92 inHg');
    });

    test('convert to millimetres of mercury', () {
      const units = UnitPreferences(pressure: PressureUnit.millimetresOfMercury);
      expect(formatPressure(1013.25, units), '760 mmHg');
    });
  });

  test('formatVisibility shows a decimal only below 10', () {
    expect(formatVisibility(2540), '2.5 km');
    expect(formatVisibility(9960), '10 km');
    expect(formatVisibility(24140), '24 km');
  });

  test('compareWithYesterday matches the rounded temperatures', () {
    String compare(double today, double yesterday) =>
        compareWithYesterday(today: today, yesterday: yesterday);
    expect(compare(9, 7), '2° warmer than yesterday');
    expect(compare(6.6, 8.2), '1° cooler than yesterday');
    expect(compare(8.4, 7.6), 'About the same as yesterday');
  });

  test('uvLevel follows the WHO bands', () {
    expect(uvLevel(2.4), 'Low');
    expect(uvLevel(2.5), 'Moderate');
    expect(uvLevel(7), 'High');
    expect(uvLevel(10), 'Very high');
    expect(uvLevel(11), 'Extreme');
  });
}
