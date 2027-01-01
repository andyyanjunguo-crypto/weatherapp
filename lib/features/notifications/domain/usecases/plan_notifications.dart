import '../../../weather/domain/entities/precipitation_nowcast.dart';
import '../../../weather/domain/entities/weather_forecast.dart';
import '../entities/notification_preferences.dart';
import '../entities/planned_notification.dart';

/// Decides which notifications are due, from a fresh forecast. Pure logic,
/// run by the background refresh.
class PlanNotifications {
  const PlanNotifications();

  /// The summary is a morning message: after this long it is stale, and is
  /// skipped for the day.
  static const summaryWindow = Duration(hours: 4);

  /// Warn about rain starting within this time.
  static const rainLeadTime = Duration(minutes: 60);

  /// At most one rain alert in this time, so a showery day isn't noisy.
  static const rainAlertGap = Duration(hours: 3);

  List<PlannedNotification> call({
    required NotificationPreferences preferences,
    required NotificationHistory history,
    required WeatherForecast forecast,
  }) {
    // An old saved copy could announce weather that has already passed.
    if (forecast.isStale) return const [];
    final now = forecast.current.time;
    final today = DateTime(now.year, now.month, now.day);
    final planned = <PlannedNotification>[];

    if (preferences.dailySummary) {
      final from = today.add(Duration(hours: preferences.summaryHour));
      final sentToday = history.lastSummaryDay == today;
      if (!sentToday &&
          !now.isBefore(from) &&
          now.isBefore(from.add(summaryWindow))) {
        planned.add(
          DailySummaryNotification(forecast.daily.first, forecast.current),
        );
      }
    }

    if (preferences.rainAlerts) {
      final last = history.lastRainAlert;
      final recentlyAlerted =
          last != null && now.difference(last) < rainAlertGap;
      if (forecast.nowcast case NowcastRainExpected(
            :final startsAt,
            :final stopsAt,
          ) when !recentlyAlerted &&
              startsAt.difference(now) <= rainLeadTime) {
        planned.add(RainAlertNotification(startsAt: startsAt, stopsAt: stopsAt));
      }
    }
    return planned;
  }
}
