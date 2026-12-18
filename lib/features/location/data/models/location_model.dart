import '../../domain/entities/location.dart';

/// One entry of the `results` array returned by the Open-Meteo geocoding API.
/// Saved locations are stored in the same format.
class LocationModel {
  const LocationModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.admin1,
    this.country,
    this.isDevicePosition = false,
  });

  factory LocationModel.fromEntity(Location location) => LocationModel(
        name: location.name,
        latitude: location.latitude,
        longitude: location.longitude,
        admin1: location.region,
        country: location.country,
        isDevicePosition: location.isDevicePosition,
      );

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        admin1: json['admin1'] as String?,
        country: json['country'] as String?,
        isDevicePosition: json['is_device_position'] as bool? ?? false,
      );

  final String name;
  final double latitude;
  final double longitude;
  final String? admin1;
  final String? country;

  /// Only present in stored locations, never in API results.
  final bool isDevicePosition;

  Map<String, dynamic> toJson() => {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'admin1': admin1,
        'country': country,
        'is_device_position': isDevicePosition,
      };

  Location toEntity() => Location(
        name: name,
        latitude: latitude,
        longitude: longitude,
        region: admin1,
        country: country,
        isDevicePosition: isDevicePosition,
      );
}
