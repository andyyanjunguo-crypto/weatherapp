import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/domain/entities/daylight.dart';
import 'package:weather_app/features/weather/domain/entities/moon_phase.dart';

void main() {
  group('Daylight.between', () {
    final midnight = DateTime.utc(2026, 12, 14);

    test('a normal day has a length', () {
      final daylight = Daylight.between(
        DateTime.utc(2026, 12, 14, 7, 58),
        DateTime.utc(2026, 12, 14, 15, 51),
      );
      expect(
        (daylight as SunTimes).length,
        const Duration(hours: 7, minutes: 53),
      );
    });

    test('a sunrise on the previous date is still a normal day', () {
      // Tokyo, displayed in London time.
      final daylight = Daylight.between(
        DateTime.utc(2026, 12, 13, 21, 42),
        DateTime.utc(2026, 12, 14, 7, 28),
      );
      expect(daylight, isA<SunTimes>());
    });

    test('equal times mean polar night', () {
      expect(Daylight.between(midnight, midnight), isA<PolarNight>());
    });

    test('midnight to midnight means the sun never sets', () {
      final daylight =
          Daylight.between(midnight, midnight.add(const Duration(days: 1)));
      expect(daylight, isA<MidnightSun>());
    });
  });

  // Dates from published astronomical tables.
  for (final (date, phase) in [
    (DateTime(2024, 4, 8), MoonPhase.newMoon), // Total solar eclipse
    (DateTime(2025, 3, 14), MoonPhase.fullMoon), // Total lunar eclipse
    (DateTime(2025, 9, 7), MoonPhase.fullMoon), // Total lunar eclipse
    (DateTime(2026, 8, 12), MoonPhase.newMoon), // Total solar eclipse
  ]) {
    test('moon phase on $date is ${phase.name}', () {
      expect(MoonPhase.on(date), phase);
    });
  }

  test('moon phases run through all eight in order', () {
    final phases = <MoonPhase>[];
    for (var day = 0; day < 30; day++) {
      final phase = MoonPhase.on(DateTime(2026, 8, 12 + day));
      if (phases.isEmpty || phases.last != phase) phases.add(phase);
    }
    expect(phases, [...MoonPhase.values, MoonPhase.newMoon]);
  });

  for (final (aqi, level) in [
    (0, AirQualityLevel.good),
    (20, AirQualityLevel.good),
    (21, AirQualityLevel.fair),
    (60, AirQualityLevel.moderate),
    (80, AirQualityLevel.poor),
    (100, AirQualityLevel.veryPoor),
    (101, AirQualityLevel.extremelyPoor),
  ]) {
    test('European AQI $aqi is ${level.name}', () {
      expect(AirQualityLevel.fromEuropeanAqi(aqi), level);
    });
  }
}
