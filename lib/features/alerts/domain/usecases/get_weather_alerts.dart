import '../entities/weather_alerts.dart';
import '../repositories/alerts_repository.dart';

class GetWeatherAlerts {
  const GetWeatherAlerts(this._repository, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final AlertsRepository _repository;
  final DateTime Function() _now;

  /// Leaves out warnings that have already ended and duplicates, and puts
  /// the most severe first, soonest first within a level.
  Future<WeatherAlerts> call({
    required double latitude,
    required double longitude,
  }) async {
    final result = await _repository.getAlerts(
      latitude: latitude,
      longitude: longitude,
    );
    final now = _now();
    final seen = <String>{};
    final alerts = [
      for (final alert in result.alerts)
        if (!alert.isExpiredAt(now) && seen.add(alert.id)) alert,
    ]..sort((a, b) {
        final bySeverity = b.severity.index.compareTo(a.severity.index);
        if (bySeverity != 0) return bySeverity;
        final aStart = a.onset ?? now;
        final bStart = b.onset ?? now;
        return aStart.compareTo(bStart);
      });
    return WeatherAlerts(isCovered: result.isCovered, alerts: alerts);
  }
}
