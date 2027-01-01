import '../../../../core/error/app_exception.dart';
import '../../domain/entities/weather_alert.dart';
import '../../domain/entities/weather_alerts.dart';
import '../../domain/repositories/alerts_repository.dart';
import '../datasources/alerts_remote_data_source.dart';
import '../models/alert_region.dart';

class AlertsRepositoryImpl implements AlertsRepository {
  const AlertsRepositoryImpl(this._remote);

  final AlertsRemoteDataSource _remote;

  @override
  Future<WeatherAlerts> getAlerts({
    required double latitude,
    required double longitude,
  }) async {
    // Each returns the alerts, or null if the place turned out not to be
    // covered after all.
    final requests = <Future<List<WeatherAlert>?>>[
      if (nwsRegions.any((r) => r.contains(latitude, longitude)))
        _nws(latitude, longitude),
      if (germanyRegion.contains(latitude, longitude))
        _remote.getGermanAlerts(latitude, longitude),
      for (final MapEntry(key: country, value: region)
          in meteoAlarmRegions.entries)
        if (region.contains(latitude, longitude))
          _remote.getMeteoAlarmAlerts(country, latitude, longitude),
    ];
    if (requests.isEmpty) return const WeatherAlerts.notCovered();

    final results = await Future.wait(
      requests.map(
        // One failing service shouldn't hide another's warnings. Bugs still
        // surface.
        (request) => request.then<Object?>(
          (v) => v,
          onError: (Object e) => e is AppException ? e : throw e,
        ),
      ),
    );
    final lists = results.whereType<List<WeatherAlert>>().toList();
    final errors = results.whereType<AppException>().toList();
    if (lists.isEmpty) {
      // Every service that covers the place failed.
      if (errors.isNotEmpty) throw errors.first;
      return const WeatherAlerts.notCovered();
    }
    return WeatherAlerts(
      isCovered: true,
      alerts: [for (final list in lists) ...list],
    );
  }

  /// The bounding boxes overlap Canada and Mexico, where the NWS turns the
  /// point down: that means "not covered", not a failure.
  Future<List<WeatherAlert>?> _nws(double latitude, double longitude) async {
    try {
      return await _remote.getNwsAlerts(latitude, longitude);
    } on ServerException catch (e) {
      if (e.statusCode case final code? when code >= 400 && code < 500) {
        return null;
      }
      rethrow;
    }
  }
}
