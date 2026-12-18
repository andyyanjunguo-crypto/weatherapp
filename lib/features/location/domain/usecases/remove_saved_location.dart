import '../entities/location.dart';
import '../repositories/saved_locations_repository.dart';

class RemoveSavedLocation {
  const RemoveSavedLocation(this._repository);

  final SavedLocationsRepository _repository;

  /// Returns the new list.
  Future<List<Location>> call(Location location) async {
    final updated =
        _repository.getSaved().where((l) => l != location).toList();
    await _repository.saveSaved(updated);
    return updated;
  }
}
