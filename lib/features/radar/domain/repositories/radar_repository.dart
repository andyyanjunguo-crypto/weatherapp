import '../entities/grid_area.dart';
import '../entities/radar_frame.dart';
import '../entities/weather_grid.dart';

abstract interface class RadarRepository {
  /// Recent radar images, oldest first. Throws an `AppException` on failure.
  Future<List<RadarFrame>> getRadarFrames();

  /// Forecasts for every point of [area], from the current hour to [hours]
  /// ahead. Throws an `AppException` on failure.
  Future<WeatherGrid> getWeatherGrid(GridArea area, {required int hours});
}
