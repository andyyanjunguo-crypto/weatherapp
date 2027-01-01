import 'daylight.dart';
import 'precipitation_nowcast.dart';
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
    this.pressure,
    this.visibility,
    this.dewPoint,
    this.uvIndex,
    this.windGusts,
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

  // The API reports null for these where a weather model lacks them (for
  // example, the UV index during the polar night).

  /// Sea-level pressure in hPa.
  final double? pressure;

  /// Metres.
  final double? visibility;
  final double? dewPoint;
  final double? uvIndex;

  /// km/h. Null in forecasts saved by older versions of the app.
  final double? windGusts;
}

class HourlyForecast {
  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.precipitationProbability,
    required this.isDay,
    required this.condition,
    this.precipitation,
    this.windSpeed,
    this.windDirection,
    this.windGusts,
  });

  final DateTime time;
  final double temperature;

  /// Null when the API has no probability for that hour.
  final int? precipitationProbability;
  final bool isDay;
  final WeatherCondition condition;

  // Null when the API has no value, and in forecasts saved by older versions
  // of the app.

  /// mm in the preceding hour.
  final double? precipitation;

  /// km/h.
  final double? windSpeed;

  /// Degrees the wind is blowing from, 0–360 (0 = north).
  final int? windDirection;

  /// km/h.
  final double? windGusts;
}

class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.maxTemperature,
    required this.minTemperature,
    required this.precipitationProbability,
    required this.condition,
    this.daylight = const Daylight.unknown(),
    this.uvIndexMax,
    this.precipitationSum,
    this.windSpeedMax,
    this.windGustsMax,
    this.windDirectionDominant,
  });

  final DateTime date;
  final double maxTemperature;
  final double minTemperature;

  /// Null when the API has no probability for that day.
  final int? precipitationProbability;
  final WeatherCondition condition;
  final Daylight daylight;
  final double? uvIndexMax;
  final double? precipitationSum;
  final double? windSpeedMax;
  final double? windGustsMax;

  /// Degrees the wind mostly blows from, 0–360 (0 = north).
  final int? windDirectionDominant;
}

class WeatherForecast {
  const WeatherForecast({
    required this.timezone,
    required this.timezoneAbbreviation,
    required this.current,
    required this.daily,
    this.hourly = const [],
    this.yesterday,
    this.isStale = false,
    this.minutely = const [],
    this.utcOffset,
  });

  /// Resolved IANA timezone, e.g. `Europe/London` (never `auto`).
  final String timezone;

  /// E.g. `GMT` or `BST`.
  final String timezoneAbbreviation;
  final CurrentWeather current;

  /// Starts with today.
  final List<DailyForecast> daily;

  /// Every hour of every day in [daily], starting at 00:00 today.
  final List<HourlyForecast> hourly;
  final DailyForecast? yesterday;

  /// True when this is a saved copy, shown because the latest forecast could
  /// not be loaded.
  final bool isStale;

  /// Rain and snow in 15-minute steps for the next few hours, starting with
  /// the step in progress. Empty in forecasts saved by older versions.
  final List<MinutelyPrecipitation> minutely;

  /// How far the forecast's wall-clock times are ahead of UTC, for lining up
  /// data that comes in UTC. Null if unknown.
  final Duration? utcOffset;

  /// What the next two hours of [minutely] hold.
  PrecipitationNowcast get nowcast =>
      PrecipitationNowcast.from(minutely, now: current.time);

  /// The next [count] hours, starting with the one in progress.
  List<HourlyForecast> nextHours(int count) {
    final now = current.time;
    final thisHour = DateTime(now.year, now.month, now.day, now.hour);
    return hourly
        .where((h) => !h.time.isBefore(thisHour))
        .take(count)
        .toList();
  }

  List<HourlyForecast> hoursOf(DailyForecast day) =>
      hourly.where((h) => _isSameDay(h.time, day.date)).toList();

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
