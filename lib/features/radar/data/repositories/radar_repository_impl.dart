import '../../domain/entities/grid_area.dart';
import '../../domain/entities/radar_frame.dart';
import '../../domain/entities/weather_grid.dart';
import '../../domain/repositories/radar_repository.dart';
import '../datasources/radar_remote_data_source.dart';

class RadarRepositoryImpl implements RadarRepository {
  const RadarRepositoryImpl(this._remote);

  final RadarRemoteDataSource _remote;

  @override
  Future<List<RadarFrame>> getRadarFrames() async =>
      (await _remote.getRadarMaps()).frames;

  @override
  Future<WeatherGrid> getWeatherGrid(GridArea area, {required int hours}) async =>
      (await _remote.getWeatherGrid(area, hours: hours)).grid;
}
