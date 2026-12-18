import '../entities/air_quality.dart';
import '../repositories/air_quality_repository.dart';

class GetAirQuality {
  const GetAirQuality(this._repository);

  final AirQualityRepository _repository;

  Future<AirQuality> call({
    required double latitude,
    required double longitude,
  }) =>
      _repository.getCurrent(latitude: latitude, longitude: longitude);
}
