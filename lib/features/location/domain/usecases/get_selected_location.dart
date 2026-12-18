import '../entities/location.dart';
import '../repositories/saved_locations_repository.dart';

class GetSelectedLocation {
  const GetSelectedLocation(this._repository);

  final SavedLocationsRepository _repository;

  Location call() => _repository.getSelected() ?? Location.london;
}
