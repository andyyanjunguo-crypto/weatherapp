import '../entities/weather_forecast.dart';
import '../repositories/weather_repository.dart';

class GetWeatherForecast {
  const GetWeatherForecast(this._repository);

  final WeatherRepository _repository;

  Future<WeatherForecast> call({
    required double latitude,
    required double longitude,
    required String timezone,
  }) =>
      _repository.getForecast(
        latitude: latitude,
        longitude: longitude,
        timezone: timezone,
      );
}
