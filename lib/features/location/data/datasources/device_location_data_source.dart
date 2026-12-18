import 'dart:async';

import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/app_exception.dart';

/// Wraps the platform's location and reverse-geocoding services.
class DeviceLocationDataSource {
  const DeviceLocationDataSource();

  /// A city-level fix is enough for weather, and is quick and battery-friendly.
  static const _settings = LocationSettings(
    accuracy: LocationAccuracy.low,
    timeLimit: Duration(seconds: 10),
  );

  Future<({double latitude, double longitude})> getPosition({
    required bool askPermission,
  }) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const DeviceLocationException(
          'Location services are off',
          DeviceLocationFailure.servicesDisabled,
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && askPermission) {
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        throw DeviceLocationException(
          'Location permission is $permission',
          DeviceLocationFailure.permissionDenied,
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: _settings,
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      // Timeouts and the plugin's many platform-specific exceptions.
      throw DeviceLocationException(
        'Could not get a position',
        DeviceLocationFailure.unavailable,
        cause: e,
      );
    }
  }

  /// The place at these coordinates, or null if the platform can't name it.
  /// The weather can still be shown without a name, so this is not an error.
  Future<geocoding.Placemark?> describe(
    double latitude,
    double longitude,
  ) async {
    try {
      final places = await geocoding.Geocoding()
          .placemarkFromCoordinates(latitude, longitude)
          .timeout(const Duration(seconds: 5));
      return places.firstOrNull;
    } on Exception {
      return null;
    }
  }
}
