import '../../../../core/error/app_exception.dart';
import '../../domain/entities/daylight.dart';
import '../../domain/entities/precipitation_nowcast.dart';
import '../../domain/entities/weather_condition.dart';
import '../../domain/entities/weather_forecast.dart';

/// The Open-Meteo `/v1/forecast` response. Parsing failures surface as
/// `TypeError`/`FormatException` (or a [ParseException] for inconsistent
/// arrays); the data sources wrap them via `parseOrThrow`.
class ForecastResponseModel {
  const ForecastResponseModel({
    required this.timezone,
    required this.timezoneAbbreviation,
    required this.current,
    required this.daily,
    required this.hourly,
    required this.yesterday,
    this.minutely = const [],
    this.utcOffset,
  });

  factory ForecastResponseModel.fromJson(Map<String, dynamic> json) {
    final current = _current(json['current'] as Map<String, dynamic>);
    final now = current.time;
    final today = DateTime(now.year, now.month, now.day);

    // The request includes one past day, so split it off.
    final days = _daily(json['daily'] as Map<String, dynamic>);
    final past = days.where((d) => d.date.isBefore(today));
    final upcoming = days.where((d) => !d.date.isBefore(today)).toList();
    if (upcoming.isEmpty) {
      throw const ParseException('The forecast does not include today');
    }

    return ForecastResponseModel(
      timezone: json['timezone'] as String,
      timezoneAbbreviation: json['timezone_abbreviation'] as String? ?? '',
      current: current,
      daily: upcoming,
      hourly: _hourly(json['hourly'] as Map<String, dynamic>)
          .where((h) => !h.time.isBefore(today))
          .toList(),
      yesterday: past.isEmpty ? null : past.last,
      minutely: switch (json['minutely_15']) {
        final Map<String, dynamic> minutely => _minutely(minutely),
        // Saved by an older version of the app, which didn't ask for it.
        _ => const [],
      },
      utcOffset: switch (json['utc_offset_seconds']) {
        final num seconds => Duration(seconds: seconds.toInt()),
        _ => null,
      },
    );
  }

  final String timezone;
  final String timezoneAbbreviation;
  final CurrentWeather current;

  /// Starts with today.
  final List<DailyForecast> daily;

  /// Starts at 00:00 today.
  final List<HourlyForecast> hourly;
  final DailyForecast? yesterday;
  final List<MinutelyPrecipitation> minutely;
  final Duration? utcOffset;

  WeatherForecast toEntity({bool isStale = false}) => WeatherForecast(
        timezone: timezone,
        timezoneAbbreviation: timezoneAbbreviation,
        current: current,
        daily: daily,
        hourly: hourly,
        yesterday: yesterday,
        isStale: isStale,
        minutely: minutely,
        utcOffset: utcOffset,
      );

  static CurrentWeather _current(Map<String, dynamic> json) => CurrentWeather(
        time: DateTime.parse(json['time'] as String),
        temperature: _double(json['temperature_2m']),
        apparentTemperature: _double(json['apparent_temperature']),
        relativeHumidity: (json['relative_humidity_2m'] as num).round(),
        precipitation: _double(json['precipitation']),
        windSpeed: _double(json['wind_speed_10m']),
        windDirection: (json['wind_direction_10m'] as num).round(),
        isDay: (json['is_day'] as num) == 1,
        condition: _condition(json['weather_code']),
        pressure: _doubleOrNull(json['pressure_msl']),
        visibility: _doubleOrNull(json['visibility']),
        dewPoint: _doubleOrNull(json['dew_point_2m']),
        uvIndex: _doubleOrNull(json['uv_index']),
        windGusts: _doubleOrNull(json['wind_gusts_10m']),
      );

  /// Daily forecasts from a `daily` block. Also used for the 16-day forecast.
  static List<DailyForecast> parseDaily(Map<String, dynamic> json) =>
      _daily(json);

  static List<DailyForecast> _daily(Map<String, dynamic> json) {
    final column = _columns(json, what: 'Daily');
    final optionalColumn = _optionalColumns(json, what: 'Daily');
    final dates = column('time');
    final maxTemps = column('temperature_2m_max');
    final minTemps = column('temperature_2m_min');
    final precip = column('precipitation_probability_max');
    final codes = column('weather_code');
    final sunrises = column('sunrise');
    final sunsets = column('sunset');
    final uv = column('uv_index_max');
    final precipSums = column('precipitation_sum');
    final winds = column('wind_speed_10m_max');
    final gusts = optionalColumn('wind_gusts_10m_max');
    final directions = optionalColumn('wind_direction_10m_dominant');

    return [
      for (var i = 0; i < dates.length; i++)
        DailyForecast(
          date: DateTime.parse(dates[i] as String),
          maxTemperature: _double(maxTemps[i]),
          minTemperature: _double(minTemps[i]),
          precipitationProbability: (precip[i] as num?)?.round(),
          condition: _condition(codes[i]),
          daylight: _daylight(sunrises[i], sunsets[i]),
          uvIndexMax: _doubleOrNull(uv[i]),
          precipitationSum: _doubleOrNull(precipSums[i]),
          windSpeedMax: _doubleOrNull(winds[i]),
          windGustsMax: _doubleOrNull(gusts[i]),
          windDirectionDominant: (directions[i] as num?)?.round(),
        ),
    ];
  }

  static List<HourlyForecast> _hourly(Map<String, dynamic> json) {
    final column = _columns(json, what: 'Hourly');
    final times = column('time');
    final temps = column('temperature_2m');
    final precip = column('precipitation_probability');
    final codes = column('weather_code');
    final isDay = column('is_day');
    final optionalColumn = _optionalColumns(json, what: 'Hourly');
    final amounts = optionalColumn('precipitation');
    final winds = optionalColumn('wind_speed_10m');
    final directions = optionalColumn('wind_direction_10m');
    final gusts = optionalColumn('wind_gusts_10m');

    return [
      for (var i = 0; i < times.length; i++)
        HourlyForecast(
          time: DateTime.parse(times[i] as String),
          temperature: _double(temps[i]),
          precipitationProbability: (precip[i] as num?)?.round(),
          isDay: (isDay[i] as num) == 1,
          condition: _condition(codes[i]),
          precipitation: _doubleOrNull(amounts[i]),
          windSpeed: _doubleOrNull(winds[i]),
          windDirection: (directions[i] as num?)?.round(),
          windGusts: _doubleOrNull(gusts[i]),
        ),
    ];
  }

  static List<MinutelyPrecipitation> _minutely(Map<String, dynamic> json) {
    final column = _columns(json, what: 'Minutely');
    final times = column('time');
    final amounts = column('precipitation');
    return [
      for (var i = 0; i < times.length; i++)
        // A step without a value says nothing either way, so skip it.
        if (amounts[i] case final num amount)
          MinutelyPrecipitation(
            time: DateTime.parse(times[i] as String),
            precipitation: amount.toDouble(),
          ),
    ];
  }

  /// Reads the API's parallel arrays, checking that each one is as long as
  /// `time`.
  static List<dynamic> Function(String key) _columns(
    Map<String, dynamic> json, {
    required String what,
  }) {
    final length = (json['time'] as List<dynamic>).length;
    return (key) {
      final values = json[key] as List<dynamic>;
      if (values.length != length) {
        throw ParseException('$what arrays have mismatched lengths');
      }
      return values;
    };
  }

  /// Like [_columns], for fields added in later versions of the app: a
  /// missing array reads as all nulls, so older saved forecasts still parse.
  static List<dynamic> Function(String key) _optionalColumns(
    Map<String, dynamic> json, {
    required String what,
  }) {
    final column = _columns(json, what: what);
    final length = (json['time'] as List<dynamic>).length;
    return (key) => json.containsKey(key)
        ? column(key)
        : List<dynamic>.filled(length, null);
  }

  static Daylight _daylight(Object? sunrise, Object? sunset) =>
      sunrise == null || sunset == null
          ? const Daylight.unknown()
          : Daylight.between(
              DateTime.parse(sunrise as String),
              DateTime.parse(sunset as String),
            );

  static WeatherCondition _condition(Object? code) =>
      WeatherCondition.fromWmoCode((code as num).toInt());

  static double _double(Object? value) => (value as num).toDouble();

  static double? _doubleOrNull(Object? value) => (value as num?)?.toDouble();
}
