import '../entities/grid_area.dart';
import '../entities/weather_grid.dart';
import '../repositories/radar_repository.dart';

class GetWeatherGrid {
  const GetWeatherGrid(this._repository);

  final RadarRepository _repository;

  /// The map's forecast animation covers the next six hours.
  static const forecastHours = 6;

  Future<WeatherGrid> call(GridArea area) =>
      _repository.getWeatherGrid(area, hours: forecastHours);
}
