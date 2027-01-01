import '../entities/weather_alerts.dart';

abstract interface class AlertsRepository {
  /// Throws an `AppException` if every service that covers the place failed.
  Future<WeatherAlerts> getAlerts({
    required double latitude,
    required double longitude,
  });
}
