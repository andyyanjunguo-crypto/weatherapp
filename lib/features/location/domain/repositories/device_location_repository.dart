import '../entities/location.dart';

abstract interface class DeviceLocationRepository {
  /// Where the device is now. Throws a `DeviceLocationException` on failure.
  ///
  /// Asks the user for permission if needed, unless [askPermission] is false.
  Future<Location> getCurrent({bool askPermission = true});
}
