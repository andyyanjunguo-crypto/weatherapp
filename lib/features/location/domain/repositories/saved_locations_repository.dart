import '../entities/location.dart';

/// The user's locations, kept on the device.
abstract interface class SavedLocationsRepository {
  /// The location that was last shown, or null if there is none.
  Location? getSelected();

  /// Throws a `StorageException` if the value could not be persisted.
  Future<void> saveSelected(Location location);

  List<Location> getSaved();

  /// Throws a `StorageException` if the value could not be persisted.
  Future<void> saveSaved(List<Location> locations);
}
