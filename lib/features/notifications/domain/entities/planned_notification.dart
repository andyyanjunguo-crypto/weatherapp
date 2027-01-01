import '../../../weather/domain/entities/weather_forecast.dart';

/// A notification that is due. The wording is left to the presentation
/// layer, which knows the user's units.
sealed class PlannedNotification {
  const PlannedNotification();
}

class DailySummaryNotification extends PlannedNotification {
  const DailySummaryNotification(this.today, this.current);

  final DailyForecast today;
  final CurrentWeather current;
}

class RainAlertNotification extends PlannedNotification {
  const RainAlertNotification({required this.startsAt, this.stopsAt});

  final DateTime startsAt;
  final DateTime? stopsAt;
}
