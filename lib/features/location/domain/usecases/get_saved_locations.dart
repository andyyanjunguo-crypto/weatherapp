import '../entities/location.dart';
import '../repositories/saved_locations_repository.dart';

class GetSavedLocations {
  const GetSavedLocations(this._repository);

  final SavedLocationsRepository _repository;

  List<Location> call() => _repository.getSaved();
}
