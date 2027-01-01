import 'dart:math' as math;

/// A rectangle of evenly spaced points that forecasts are sampled at, to
/// draw a weather layer over the map.
class GridArea {
  const GridArea({
    required this.south,
    required this.north,
    required this.west,
    required this.east,
    this.rows = defaultSize,
    this.columns = defaultSize,
  });

  /// About the area a phone shows at regional zoom, centred on a place.
  ///
  /// The centre is rounded to half a degree, so nearby places share a grid
  /// and small moves of the map don't trigger a new download.
  factory GridArea.around(double latitude, double longitude) {
    double round(double v) => (v * 2).round() / 2;
    final lat = round(latitude).clamp(-80.0, 80.0);
    final lon = round(longitude);
    // Degrees of longitude shrink towards the poles.
    final lonSpan = math.min(
      maxLongitudeSpan,
      latitudeSpan / math.cos(lat * math.pi / 180),
    );
    return GridArea(
      south: lat - latitudeSpan / 2,
      north: lat + latitudeSpan / 2,
      west: lon - lonSpan / 2,
      east: lon + lonSpan / 2,
    );
  }

  /// 9 × 9 = 81 points: smooth enough once interpolated, and well within
  /// Open-Meteo's free limits.
  static const defaultSize = 9;
  static const latitudeSpan = 6.0;
  static const maxLongitudeSpan = 16.0;

  final double south;
  final double north;
  final double west;
  final double east;
  final int rows;
  final int columns;

  double get centerLatitude => (south + north) / 2;
  double get centerLongitude => (west + east) / 2;

  /// Latitude of [row], from south to north.
  double latitudeAt(int row) => south + (north - south) * row / (rows - 1);

  /// Longitude of [column], from west to east.
  double longitudeAt(int column) =>
      west + (east - west) * column / (columns - 1);

  bool contains(double latitude, double longitude) =>
      latitude >= south &&
      latitude <= north &&
      longitude >= west &&
      longitude <= east;

  /// True when the point is in the middle half of the area, where the layer
  /// still fills the view around it.
  bool isWellInside(double latitude, double longitude) {
    final latMargin = (north - south) / 4;
    final lonMargin = (east - west) / 4;
    return latitude >= south + latMargin &&
        latitude <= north - latMargin &&
        longitude >= west + lonMargin &&
        longitude <= east - lonMargin;
  }

  @override
  bool operator ==(Object other) =>
      other is GridArea &&
      other.south == south &&
      other.north == north &&
      other.west == west &&
      other.east == east &&
      other.rows == rows &&
      other.columns == columns;

  @override
  int get hashCode => Object.hash(south, north, west, east, rows, columns);
}
