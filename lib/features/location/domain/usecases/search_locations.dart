import '../entities/location.dart';
import '../repositories/location_repository.dart';

class SearchLocations {
  const SearchLocations(this._repository);

  /// Queries shorter than this (after trimming) are not sent to the API.
  static const minQueryLength = 3;

  final LocationRepository _repository;

  static bool isSearchable(String query) =>
      query.trim().length >= minQueryLength;

  Future<List<Location>> call(String query) async {
    final trimmed = query.trim();
    if (!isSearchable(trimmed)) return const [];
    return _repository.search(trimmed);
  }
}
