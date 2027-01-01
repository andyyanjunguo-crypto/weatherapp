import '../../../../core/error/app_exception.dart';
import '../../domain/entities/grid_area.dart';
import '../../domain/entities/map_layer.dart';
import '../../domain/entities/weather_grid.dart';

/// An Open-Meteo `/v1/forecast` response for many places at once: a JSON
/// array with one forecast per grid point, in the order they were asked for.
class WeatherGridModel {
  const WeatherGridModel._(this.grid);

  /// API field for each layer.
  static const fields = {
    MapLayer.precipitation: 'precipitation',
    MapLayer.temperature: 'temperature_2m',
    MapLayer.cloudCover: 'cloud_cover',
  };

  factory WeatherGridModel.fromJson(List<dynamic> json, GridArea area) {
    final points = area.rows * area.columns;
    if (json.length != points) {
      throw ParseException('Expected $points grid points, got ${json.length}');
    }
    final hourlies = [
      for (final point in json.cast<Map<String, dynamic>>())
        point['hourly'] as Map<String, dynamic>,
    ];
    final times = [
      // Asked for in GMT, so these are UTC.
      for (final t in hourlies.first['time'] as List<dynamic>)
        DateTime.parse('${t as String}Z'),
    ];

    final values = <MapLayer, List<List<double?>>>{};
    for (final MapEntry(key: layer, value: field) in fields.entries) {
      final columns = [
        for (final hourly in hourlies) hourly[field] as List<dynamic>,
      ];
      if (columns.any((c) => c.length != times.length)) {
        throw const ParseException('Grid arrays have mismatched lengths');
      }
      values[layer] = [
        for (var hour = 0; hour < times.length; hour++)
          [for (final column in columns) (column[hour] as num?)?.toDouble()],
      ];
    }
    return WeatherGridModel._(
      WeatherGrid(area: area, times: times, values: values),
    );
  }

  final WeatherGrid grid;
}
