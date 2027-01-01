import '../../../../core/network/api_client.dart';
import '../../domain/entities/weather_alert.dart';
import '../models/alert_models.dart';

/// Free warning services that need no key: the US National Weather Service,
/// Bright Sky (for Germany's Deutscher Wetterdienst) and MeteoAlarm.
class AlertsRemoteDataSource {
  const AlertsRemoteDataSource(this._api);

  /// The NWS asks every client to identify itself.
  static const _nwsHeaders = {
    'User-Agent': 'weather_app/1.0 (Flutter weather app)',
    'Accept': 'application/geo+json',
  };

  final ApiClient _api;

  Future<List<WeatherAlert>> getNwsAlerts(double latitude, double longitude) async {
    final json = await _api.getJson(
      Uri.https('api.weather.gov', '/alerts/active', {
        'point': '${latitude.toStringAsFixed(4)},'
            '${longitude.toStringAsFixed(4)}',
      }),
      headers: _nwsHeaders,
    );
    return parseOrThrow(what: 'NWS alerts', () => parseNwsAlerts(json));
  }

  /// Null when the place turns out to be outside Germany.
  Future<List<WeatherAlert>?> getGermanAlerts(
    double latitude,
    double longitude,
  ) async {
    final json = await _api.getJson(
      Uri.https('api.brightsky.dev', '/alerts', {
        'lat': '$latitude',
        'lon': '$longitude',
      }),
    );
    return parseOrThrow(
      what: 'Bright Sky alerts',
      () => parseBrightSkyAlerts(json),
    );
  }

  Future<List<WeatherAlert>> getMeteoAlarmAlerts(
    String country,
    double latitude,
    double longitude,
  ) async {
    final json = await _api.getJson(
      Uri.https(
        'feeds.meteoalarm.org',
        '/api/v1/warnings/feeds-$country',
      ),
    );
    return parseOrThrow(
      what: 'MeteoAlarm feed',
      () => parseMeteoAlarmAlerts(
        json,
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }
}
