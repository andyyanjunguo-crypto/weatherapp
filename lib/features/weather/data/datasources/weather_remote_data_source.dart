import '../../../../core/network/api_client.dart';
import '../models/forecast_response_model.dart';

class WeatherRemoteDataSource {
  const WeatherRemoteDataSource(this._api);

  static const host = 'api.open-meteo.com';
  static const path = '/v1/forecast';
  static const forecastDays = 7;

  static const currentFields = [
    'temperature_2m',
    'relative_humidity_2m',
    'apparent_temperature',
    'is_day',
    'precipitation',
    'weather_code',
    'wind_speed_10m',
    'wind_direction_10m',
  ];

  static const dailyFields = [
    'temperature_2m_max',
    'temperature_2m_min',
    'precipitation_probability_max',
    'weather_code',
  ];

  final ApiClient _api;

  Future<ForecastResponseModel> getForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  }) async {
    final uri = Uri.https(host, path, {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': currentFields.join(','),
      'daily': dailyFields.join(','),
      'timezone': timezone,
      'forecast_days': '$forecastDays',
    });
    final json = await _api.getJson(uri);
    return parseOrThrow(
      what: 'forecast response',
      () => ForecastResponseModel.fromJson(json),
    );
  }
}
