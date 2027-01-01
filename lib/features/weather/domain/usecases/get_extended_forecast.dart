import '../entities/weather_forecast.dart';
import '../repositories/extended_forecast_repository.dart';

class GetExtendedForecast {
  const GetExtendedForecast(this._repository);

  final ExtendedForecastRepository _repository;

  Future<List<DailyForecast>> call({
    required double latitude,
    required double longitude,
    required String timezone,
  }) =>
      _repository.getDailyForecast(
        latitude: latitude,
        longitude: longitude,
        timezone: timezone,
      );
}
