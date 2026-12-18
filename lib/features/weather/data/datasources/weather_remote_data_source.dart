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
  ];

  static const hourlyFields = [
    'temperature_2m',
    'precipitation_probability',
    'weather_code',
    'is_day',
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
  ];

  final ApiClient _api;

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
          'timezone': timezone,
          'forecast_days': '$forecastDays',
          'past_days': '$pastDays',
        }),
      );
}
