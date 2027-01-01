import 'weather_alert.dart';

/// The warnings in force at a place.
class WeatherAlerts {
  const WeatherAlerts({required this.isCovered, this.alerts = const []});

  /// No free warning service covers the place.
  const WeatherAlerts.notCovered() : this(isCovered: false);

  /// False where no free warning service covers the place, in which case
  /// [alerts] being empty says nothing about the weather.
  final bool isCovered;

  /// Most severe first.
  final List<WeatherAlert> alerts;
}
