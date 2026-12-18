import '../entities/location.dart';
import '../repositories/saved_locations_repository.dart';

class SaveSelectedLocation {
  const SaveSelectedLocation(this._repository);

  final SavedLocationsRepository _repository;

  Future<void> call(Location location) => _repository.saveSelected(location);
}
