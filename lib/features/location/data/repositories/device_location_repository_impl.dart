import '../../domain/entities/location.dart';
import '../../domain/repositories/device_location_repository.dart';
import '../datasources/device_location_data_source.dart';

class DeviceLocationRepositoryImpl implements DeviceLocationRepository {
  const DeviceLocationRepositoryImpl(this._device);

  static const fallbackName = 'Current location';

  final DeviceLocationDataSource _device;

  @override
  Future<Location> getCurrent({bool askPermission = true}) async {
    final position = await _device.getPosition(askPermission: askPermission);
    // About 1 km. Precise enough for weather, it avoids sending the user's
    // exact position to the weather service, and small movements don't
    // trigger a new download.
    final latitude = _round(position.latitude);
    final longitude = _round(position.longitude);
    final place = await _device.describe(latitude, longitude);

    final name = [
      place?.locality,
      place?.subAdministrativeArea,
      place?.administrativeArea,
    ].whereType<String>().where((s) => s.isNotEmpty).firstOrNull;
    final region = place?.administrativeArea;

    return Location(
      name: name ?? fallbackName,
      latitude: latitude,
      longitude: longitude,
      region: region == name ? null : region,
      country: place?.country,
      isDevicePosition: true,
    );
  }

  static double _round(double degrees) => (degrees * 100).round() / 100;
}
