import '../../domain/entities/pollen.dart';
import '../../domain/repositories/pollen_repository.dart';
import '../datasources/pollen_remote_data_source.dart';

class PollenRepositoryImpl implements PollenRepository {
  const PollenRepositoryImpl(this._remote);

  final PollenRemoteDataSource _remote;

  @override
  Future<Pollen> getCurrent({
    required double latitude,
    required double longitude,
  }) async =>
      (await _remote.getCurrent(latitude: latitude, longitude: longitude))
          .toEntity();
}
