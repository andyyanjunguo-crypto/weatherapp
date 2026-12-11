import '../../domain/entities/location.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/geocoding_remote_data_source.dart';

class LocationRepositoryImpl implements LocationRepository {
  const LocationRepositoryImpl(this._remote);

  final GeocodingRemoteDataSource _remote;

  @override
  Future<List<Location>> search(String query) async {
    final models = await _remote.search(query);
    return models.map((m) => m.toEntity()).toList();
  }
}
