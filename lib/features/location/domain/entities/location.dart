class Location {
  const Location({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.region,
    this.country,
    this.isDevicePosition = false,
  });

  final String name;
  final double latitude;
  final double longitude;

  /// First-level administrative area, e.g. "England" or "California".
  final String? region;
  final String? country;

  /// True when this is where the device is, rather than a city the user chose.
  /// It is updated as the device moves.
  final bool isDevicePosition;

  /// Shown until the user picks a location.
  static const london = Location(
    name: 'London',
    latitude: 51.50853,
    longitude: -0.12574,
    region: 'England',
    country: 'United Kingdom',
  );

  /// "England, United Kingdom", skipping missing parts.
  String get subtitle =>
      [region, country].whereType<String>().where((s) => s.isNotEmpty).join(', ');

  @override
  bool operator ==(Object other) =>
      other is Location &&
      other.name == name &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.region == region &&
      other.country == country &&
      other.isDevicePosition == isDevicePosition;

  @override
  int get hashCode => Object.hash(
      name, latitude, longitude, region, country, isDevicePosition);

  @override
  String toString() => 'Location($name, $latitude, $longitude)';
}
