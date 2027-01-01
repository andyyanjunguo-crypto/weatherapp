import 'package:material_ui/material_ui.dart';

import '../../settings/domain/entities/unit_preferences.dart';
import '../domain/entities/daylight.dart';
import '../domain/entities/moon_phase.dart';
import '../domain/entities/weather_forecast.dart';
import 'weather_formatters.dart';
import 'widgets/detail_grid.dart';

/// Details for the main screen. Values the API did not provide are left out.
List<Detail> currentDetails(
  CurrentWeather current,
  DailyForecast today,
  UnitPreferences units,
) =>
    [
      ..._sunDetails(today.daylight, units),
      if (current.uvIndex case final uv?)
        _uvDetail('UV index', uv, max: today.uvIndexMax),
      if (current.windGusts case final gusts?)
        (
          icon: Icons.wind_power,
          label: 'Wind gusts',
          value: formatWindSpeed(gusts, units),
          note: 'Wind from the ${compassDirection(current.windDirection)}',
        ),
      if (current.pressure case final pressure?)
        (
          icon: Icons.speed,
          label: 'Pressure',
          value: formatPressure(pressure, units),
          note: null,
        ),
      if (current.visibility case final visibility?)
        (
          icon: Icons.visibility_outlined,
          label: 'Visibility',
          value: formatVisibility(visibility, units),
          note: null,
        ),
      if (current.dewPoint case final dewPoint?)
        (
          icon: Icons.thermostat,
          label: 'Dew point',
          value: formatTemperature(dewPoint, units),
          note: null,
        ),
      _moonDetail(today.date),
    ];

/// Details for a single day. Values the API did not provide are left out.
List<Detail> dayDetails(DailyForecast day, UnitPreferences units) => [
      if (day.precipitationProbability case final probability?)
        (
          icon: Icons.umbrella_outlined,
          label: 'Chance of rain or snow',
          value: '$probability%',
          note: switch (day.precipitationSum) {
            final sum? => '${formatPrecipitation(sum, units)} in total',
            null => null,
          },
        ),
      if (day.windSpeedMax case final wind?)
        (
          icon: Icons.air,
          label: 'Strongest wind',
          value: formatWindSpeed(wind, units),
          note: [
            if (day.windGustsMax case final gusts?)
              'Gusts up to ${formatWindSpeed(gusts, units)}',
            if (day.windDirectionDominant case final direction?)
              'mostly from the ${compassDirection(direction)}',
          ].join(', ').capitalizedOrNull,
        ),
      ..._sunDetails(day.daylight, units),
      if (day.uvIndexMax case final uv?) _uvDetail('Highest UV index', uv),
      _moonDetail(day.date),
    ];

List<Detail> _sunDetails(Daylight daylight, UnitPreferences units) =>
    switch (daylight) {
      UnknownDaylight() => const [],
      PolarNight() => const [
          (
            icon: Icons.nightlight_outlined,
            label: 'Daylight',
            value: 'Polar night',
            note: 'The sun does not rise',
          ),
        ],
      MidnightSun() => const [
          (
            icon: Icons.wb_sunny_outlined,
            label: 'Daylight',
            value: 'Midnight sun',
            note: 'The sun does not set',
          ),
        ],
      SunTimes(:final sunrise, :final sunset, :final length) => [
          (
            icon: Icons.wb_sunny_outlined,
            label: 'Sunrise',
            value: formatTime(sunrise, units),
            note: '${formatDuration(length)} of daylight',
          ),
          (
            icon: Icons.wb_twilight,
            label: 'Sunset',
            value: formatTime(sunset, units),
            note: null,
          ),
        ],
    };

extension on String {
  /// Null for an empty string, so the detail shows no note at all.
  String? get capitalizedOrNull =>
      isEmpty ? null : '${this[0].toUpperCase()}${substring(1)}';
}

Detail _uvDetail(String label, double uv, {double? max}) => (
      icon: Icons.light_mode_outlined,
      label: label,
      value: '${uv.round()} · ${uvLevel(uv)}',
      note: max == null ? null : 'Up to ${max.round()} today',
    );

Detail _moonDetail(DateTime date) => (
      icon: Icons.dark_mode_outlined,
      label: 'Moon',
      value: MoonPhase.on(date).description,
      note: null,
    );
