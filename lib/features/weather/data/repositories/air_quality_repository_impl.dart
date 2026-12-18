import '../../domain/entities/air_quality.dart';
import '../../domain/repositories/air_quality_repository.dart';
import '../datasources/air_quality_remote_data_source.dart';

class AirQualityRepositoryImpl implements AirQualityRepository {
  const AirQualityRepositoryImpl(this._remote);

  final AirQualityRemoteDataSource _remote;

  @override
  Future<AirQuality> getCurrent({
    required double latitude,
    required double longitude,
  }) async {
    final model = await _remote.getCurrent(
      latitude: latitude,
      longitude: longitude,
    );
    return model.toEntity();
  }
}
