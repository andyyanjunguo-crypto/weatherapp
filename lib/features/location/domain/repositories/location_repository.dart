import '../entities/location.dart';

abstract interface class LocationRepository {
  /// Throws an `AppException` on failure. Returns an empty list when nothing
  /// matches.
  Future<List<Location>> search(String query);
}
