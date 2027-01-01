import '../../../../core/network/api_client.dart';

class WeatherRemoteDataSource {
  const WeatherRemoteDataSource(this._api);

  static const host = 'api.open-meteo.com';
  static const path = '/v1/forecast';
  static const forecastDays = 7;

  /// Yesterday, for the "warmer than yesterday" comparison.
  static const pastDays = 1;

  static const currentFields = [
    'temperature_2m',
    'relative_humidity_2m',
    'apparent_temperature',
    'is_day',
    'precipitation',
    'weather_code',
    'wind_speed_10m',
    'wind_direction_10m',
    'pressure_msl',
    'visibility',
    'dew_point_2m',
    'uv_index',
    'wind_gusts_10m',
  ];

  static const hourlyFields = [
    'temperature_2m',
    'precipitation_probability',
    'weather_code',
    'is_day',
    'precipitation',
    'wind_speed_10m',
    'wind_direction_10m',
    'wind_gusts_10m',
  ];

  static const dailyFields = [
    'temperature_2m_max',
    'temperature_2m_min',
    'precipitation_probability_max',
    'weather_code',
    'sunrise',
    'sunset',
    'uv_index_max',
    'precipitation_sum',
    'wind_speed_10m_max',
    'wind_gusts_10m_max',
    'wind_direction_10m_dominant',
  ];

  static const minutelyFields = ['precipitation'];

  /// 15-minute steps from now: three hours, enough for a two-hour nowcast
  /// that is still useful a little while after loading.
  static const minutelySteps = 12;

  /// Open-Meteo's longest forecast.
  static const extendedForecastDays = 16;

  final ApiClient _api;

  /// Daily values only, for the long-range list. Kept apart from
  /// [getForecastJson] so the everyday request stays small.
  Future<Map<String, dynamic>> getExtendedForecastJson({
    required double latitude,
    required double longitude,
    required String timezone,
  }) =>
      _api.getJson(
        Uri.https(host, path, {
          'latitude': '$latitude',
          'longitude': '$longitude',
          'daily': dailyFields.join(','),
          'timezone': timezone,
          'forecast_days': '$extendedForecastDays',
        }),
      );

  /// The raw response, so that the repository can save exactly what it parsed.
  Future<Map<String, dynamic>> getForecastJson({
    required double latitude,
    required double longitude,
    required String timezone,
  }) =>
      _api.getJson(
        Uri.https(host, path, {
          'latitude': '$latitude',
          'longitude': '$longitude',
          'current': currentFields.join(','),
          'hourly': hourlyFields.join(','),
          'daily': dailyFields.join(','),
          'minutely_15': minutelyFields.join(','),
          'forecast_minutely_15': '$minutelySteps',
          'timezone': timezone,
          'forecast_days': '$forecastDays',
          'past_days': '$pastDays',
        }),
      );
}
