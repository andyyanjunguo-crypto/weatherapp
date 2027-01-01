import '../entities/location.dart';
import '../repositories/saved_locations_repository.dart';

class ReorderSavedLocations {
  const ReorderSavedLocations(this._repository);

  final SavedLocationsRepository _repository;

  /// Moves the city at [from] so that it ends up at [to], both indexes into
  /// the current list, and returns the new list. Out-of-range indexes are a
  /// programming error.
  Future<List<Location>> call({required int from, required int to}) async {
    final updated = [..._repository.getSaved()];
    RangeError.checkValidIndex(from, updated, 'from');
    RangeError.checkValidIndex(to, updated, 'to');
    if (from == to) return updated;
    updated.insert(to, updated.removeAt(from));
    await _repository.saveSaved(updated);
    return updated;
  }
}
