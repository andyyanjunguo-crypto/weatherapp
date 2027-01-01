import 'grid_area.dart';
import 'map_layer.dart';

/// Hourly forecasts at every point of a [GridArea].
class WeatherGrid {
  WeatherGrid({
    required this.area,
    required this.times,
    required this.values,
  }) {
    final points = area.rows * area.columns;
    for (final MapEntry(key: layer, value: frames) in values.entries) {
      if (frames.length != times.length ||
          frames.any((frame) => frame.length != points)) {
        throw ArgumentError('$layer values do not match the grid');
      }
    }
  }

  final GridArea area;

  /// The start of each forecast hour, in UTC.
  final List<DateTime> times;

  /// For each layer and hour, one value per point, row by row from the
  /// south-west corner. Units: mm per hour, °C and % cloud cover. Null where
  /// the model has no value.
  final Map<MapLayer, List<List<double?>>> values;

  double? valueAtPoint(MapLayer layer, int hour, int row, int column) =>
      values[layer]?[hour][row * area.columns + column];

  /// Interpolates between the four surrounding points. Null outside the
  /// area, or next to a point without a value.
  double? valueAt(MapLayer layer, int hour, double latitude, double longitude) {
    if (!area.contains(latitude, longitude)) return null;
    final y = (latitude - area.south) /
        (area.north - area.south) *
        (area.rows - 1);
    final x = (longitude - area.west) /
        (area.east - area.west) *
        (area.columns - 1);
    final row = y.floor().clamp(0, area.rows - 2);
    final column = x.floor().clamp(0, area.columns - 2);
    final fy = y - row;
    final fx = x - column;
    final sw = valueAtPoint(layer, hour, row, column);
    final se = valueAtPoint(layer, hour, row, column + 1);
    final nw = valueAtPoint(layer, hour, row + 1, column);
    final ne = valueAtPoint(layer, hour, row + 1, column + 1);
    if (sw == null || se == null || nw == null || ne == null) return null;
    final south = sw + (se - sw) * fx;
    final north = nw + (ne - nw) * fx;
    return south + (north - south) * fy;
  }
}
