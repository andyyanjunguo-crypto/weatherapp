import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/weather_forecast.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_local_data_source.dart';
import '../datasources/weather_remote_data_source.dart';
import '../models/forecast_response_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl(this._remote, this._local);

  final WeatherRemoteDataSource _remote;
  final WeatherLocalDataSource _local;

  @override
  Future<WeatherForecast> getForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  }) async {
    try {
      final json = await _remote.getForecastJson(
        latitude: latitude,
        longitude: longitude,
        timezone: timezone,
      );
      // Parse first, so that only usable responses are saved.
      final forecast = _parse(json).toEntity();
      await _local.write(
        json,
        latitude: latitude,
        longitude: longitude,
        timezone: timezone,
      );
      return forecast;
    } on AppException {
      final saved = _readSaved(latitude, longitude, timezone);
      if (saved == null) rethrow;
      return saved;
    }
  }

  WeatherForecast? _readSaved(
    double latitude,
    double longitude,
    String timezone,
  ) {
    final json = _local.read(
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    );
    if (json == null) return null;
    try {
      return _parse(json).toEntity(isStale: true);
    } on ParseException {
      return null; // Saved by an older version of the app.
    }
  }

  ForecastResponseModel _parse(Map<String, dynamic> json) => parseOrThrow(
        what: 'forecast response',
        () => ForecastResponseModel.fromJson(json),
      );
}
