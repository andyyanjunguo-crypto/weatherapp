import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/weather_forecast.dart';
import '../../domain/repositories/extended_forecast_repository.dart';
import '../datasources/weather_remote_data_source.dart';
import '../models/forecast_response_model.dart';

class ExtendedForecastRepositoryImpl implements ExtendedForecastRepository {
  const ExtendedForecastRepositoryImpl(this._remote);

  final WeatherRemoteDataSource _remote;

  @override
  Future<List<DailyForecast>> getDailyForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  }) async {
    final json = await _remote.getExtendedForecastJson(
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    );
    final days = parseOrThrow(
      what: 'extended forecast response',
      () => ForecastResponseModel.parseDaily(
        json['daily'] as Map<String, dynamic>,
      ),
    );
    if (days.isEmpty) {
      throw const ParseException('The extended forecast has no days');
    }
    return days;
  }
}
