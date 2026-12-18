import '../entities/weather_forecast.dart';

abstract interface class WeatherRepository {
  /// Falls back to a recently saved forecast (with `isStale` set) when the
  /// latest one cannot be loaded. Throws an `AppException` if there is none.
  Future<WeatherForecast> getForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  });
}
