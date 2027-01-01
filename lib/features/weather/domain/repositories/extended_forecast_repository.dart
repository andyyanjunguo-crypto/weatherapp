import '../entities/weather_forecast.dart';

/// The long-range daily forecast, loaded only when asked for.
abstract interface class ExtendedForecastRepository {
  /// Days starting with today. Throws an `AppException` on failure.
  Future<List<DailyForecast>> getDailyForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  });
}
