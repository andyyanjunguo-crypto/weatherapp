import '../../../../core/error/app_exception.dart';
import '../../domain/entities/weather_condition.dart';
import '../../domain/entities/weather_forecast.dart';

/// The Open-Meteo `/v1/forecast` response. Parsing failures surface as
/// `TypeError`/`FormatException` (or a [ParseException] for inconsistent
/// arrays); the data source wraps them via `parseOrThrow`.
class ForecastResponseModel {
  const ForecastResponseModel({
    required this.timezone,
    required this.timezoneAbbreviation,
    required this.current,
    required this.daily,
  });

  factory ForecastResponseModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;

    final dates = _list(daily, 'time');
    final maxTemps = _list(daily, 'temperature_2m_max');
    final minTemps = _list(daily, 'temperature_2m_min');
    final precip = _list(daily, 'precipitation_probability_max');
    final codes = _list(daily, 'weather_code');

    final lengths = {maxTemps.length, minTemps.length, precip.length, codes.length};
    if (lengths.length != 1 || lengths.single != dates.length) {
      throw const ParseException('Daily arrays have mismatched lengths');
    }

    return ForecastResponseModel(
      timezone: json['timezone'] as String,
      timezoneAbbreviation: json['timezone_abbreviation'] as String? ?? '',
      current: CurrentWeather(
        time: DateTime.parse(current['time'] as String),
        temperature: _double(current['temperature_2m']),
        apparentTemperature: _double(current['apparent_temperature']),
        relativeHumidity: (current['relative_humidity_2m'] as num).round(),
        precipitation: _double(current['precipitation']),
        windSpeed: _double(current['wind_speed_10m']),
        windDirection: (current['wind_direction_10m'] as num).round(),
        isDay: (current['is_day'] as num) == 1,
        condition:
            WeatherCondition.fromWmoCode((current['weather_code'] as num).toInt()),
      ),
      daily: [
        for (var i = 0; i < dates.length; i++)
          DailyForecast(
            date: DateTime.parse(dates[i] as String),
            maxTemperature: _double(maxTemps[i]),
            minTemperature: _double(minTemps[i]),
            precipitationProbability: (precip[i] as num?)?.round(),
            condition: WeatherCondition.fromWmoCode((codes[i] as num).toInt()),
          ),
      ],
    );
  }

  final String timezone;
  final String timezoneAbbreviation;
  final CurrentWeather current;
  final List<DailyForecast> daily;

  WeatherForecast toEntity() => WeatherForecast(
        timezone: timezone,
        timezoneAbbreviation: timezoneAbbreviation,
        current: current,
        daily: daily,
      );

  static List<dynamic> _list(Map<String, dynamic> json, String key) =>
      json[key] as List<dynamic>;

  static double _double(Object? value) => (value as num).toDouble();
}
