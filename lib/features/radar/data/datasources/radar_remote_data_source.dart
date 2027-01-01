import '../../../../core/network/api_client.dart';
import '../../domain/entities/grid_area.dart';
import '../models/radar_maps_model.dart';
import '../models/weather_grid_model.dart';

/// Past radar from RainViewer and gridded forecasts from Open-Meteo. Both
/// are free and need no key.
class RadarRemoteDataSource {
  const RadarRemoteDataSource(this._api);

  static const radarHost = 'api.rainviewer.com';
  static const radarPath = '/public/weather-maps.json';
  static const forecastHost = 'api.open-meteo.com';
  static const forecastPath = '/v1/forecast';

  final ApiClient _api;

  Future<RadarMapsModel> getRadarMaps() async {
    final json = await _api.getJson(Uri.https(radarHost, radarPath));
    return parseOrThrow(
      what: 'radar index',
      () => RadarMapsModel.fromJson(json),
    );
  }

  Future<WeatherGridModel> getWeatherGrid(
    GridArea area, {
    required int hours,
  }) async {
    final latitudes = <String>[];
    final longitudes = <String>[];
    for (var row = 0; row < area.rows; row++) {
      for (var column = 0; column < area.columns; column++) {
        latitudes.add(area.latitudeAt(row).toStringAsFixed(3));
        longitudes.add(area.longitudeAt(column).toStringAsFixed(3));
      }
    }
    final json = await _api.getJsonList(
      Uri.https(forecastHost, forecastPath, {
        'latitude': latitudes.join(','),
        'longitude': longitudes.join(','),
        'hourly': WeatherGridModel.fields.values.join(','),
        // The current hour, then [hours] more.
        'forecast_hours': '${hours + 1}',
        'timezone': 'GMT',
      }),
    );
    return parseOrThrow(
      what: 'weather grid',
      () => WeatherGridModel.fromJson(json, area),
    );
  }
}
