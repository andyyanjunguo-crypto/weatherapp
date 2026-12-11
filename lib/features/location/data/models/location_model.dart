import '../../domain/entities/location.dart';

/// One entry of the `results` array returned by the Open-Meteo geocoding API.
class LocationModel {
  const LocationModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.admin1,
    this.country,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        admin1: json['admin1'] as String?,
        country: json['country'] as String?,
      );

  final String name;
  final double latitude;
  final double longitude;
  final String? admin1;
  final String? country;

  Location toEntity() => Location(
        name: name,
        latitude: latitude,
        longitude: longitude,
        region: admin1,
        country: country,
      );
}
