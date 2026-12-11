import '../entities/weather_forecast.dart';

abstract interface class WeatherRepository {
  /// Throws an `AppException` on failure.
  Future<WeatherForecast> getForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  });
}
