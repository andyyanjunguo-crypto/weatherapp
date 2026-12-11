import 'weather_condition.dart';

/// Units follow Open-Meteo's defaults: °C, km/h, mm, %.
///
/// All [DateTime]s are wall-clock times in the forecast's [WeatherForecast.timezone]
/// (they carry no offset), so they should be formatted as-is and never
/// converted with `toLocal()`.
class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.apparentTemperature,
    required this.relativeHumidity,
    required this.precipitation,
    required this.windSpeed,
    required this.windDirection,
    required this.isDay,
    required this.condition,
  });

  final DateTime time;
  final double temperature;
  final double apparentTemperature;
  final int relativeHumidity;
  final double precipitation;
  final double windSpeed;

  /// Degrees the wind is blowing from, 0–360 (0 = north).
  final int windDirection;
  final bool isDay;
  final WeatherCondition condition;
}

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.maxTemperature,
    required this.minTemperature,
    required this.precipitationProbability,
    required this.condition,
  });

  final DateTime date;
  final double maxTemperature;
  final double minTemperature;

  /// Null when the API has no probability for that day.
  final int? precipitationProbability;
  final WeatherCondition condition;
}

class WeatherForecast {
  const WeatherForecast({
    required this.timezone,
    required this.timezoneAbbreviation,
    required this.current,
    required this.daily,
  });

  /// Resolved IANA timezone, e.g. `Europe/London` (never `auto`).
  final String timezone;

  /// E.g. `GMT` or `BST`.
  final String timezoneAbbreviation;
  final CurrentWeather current;
  final List<DailyForecast> daily;
}
