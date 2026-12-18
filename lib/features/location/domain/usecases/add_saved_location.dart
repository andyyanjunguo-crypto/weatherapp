import '../entities/location.dart';
import '../repositories/saved_locations_repository.dart';

class AddSavedLocation {
  const AddSavedLocation(this._repository);

  final SavedLocationsRepository _repository;

  /// Returns the new list. Adding a city twice has no effect.
  Future<List<Location>> call(Location location) async {
    final current = _repository.getSaved();
    if (current.contains(location)) return current;
    final updated = [...current, location];
    await _repository.saveSaved(updated);
    return updated;
  }
}
