import '../../domain/entities/weather_forecast.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_remote_data_source.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl(this._remote);

  final WeatherRemoteDataSource _remote;

  @override
  Future<WeatherForecast> getForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  }) async {
    final model = await _remote.getForecast(
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    );
    return model.toEntity();
  }
}
