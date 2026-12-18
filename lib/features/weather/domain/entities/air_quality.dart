/// Current air quality. Concentrations are in μg/m³.
class AirQuality {
  const AirQuality({
    required this.europeanAqi,
    required this.pm25,
    required this.pm10,
    required this.ozone,
    required this.nitrogenDioxide,
  });

  /// European Air Quality Index: 0 is best, and above 100 is extremely poor.
  final int europeanAqi;
  final double pm25;
  final double pm10;
  final double ozone;
  final double nitrogenDioxide;

  AirQualityLevel get level => AirQualityLevel.fromEuropeanAqi(europeanAqi);
}

/// Bands of the European Air Quality Index.
enum AirQualityLevel {
  good('Good'),
  fair('Fair'),
  moderate('Moderate'),
  poor('Poor'),
  veryPoor('Very poor'),
  extremelyPoor('Extremely poor');

  const AirQualityLevel(this.description);

  final String description;

  static AirQualityLevel fromEuropeanAqi(int aqi) => switch (aqi) {
        <= 20 => good,
        <= 40 => fair,
        <= 60 => moderate,
        <= 80 => poor,
        <= 100 => veryPoor,
        _ => extremelyPoor,
      };
}
