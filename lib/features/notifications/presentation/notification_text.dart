import '../../location/domain/entities/location.dart';
import '../../settings/domain/entities/unit_preferences.dart';
import '../../weather/presentation/weather_formatters.dart';
import '../domain/entities/planned_notification.dart';

/// IDs, so a new summary replaces yesterday's rather than piling up.
const dailySummaryNotificationId = 1;
const rainAlertNotificationId = 2;

/// The words of a notification.
({int id, String title, String body}) notificationText(
  PlannedNotification notification, {
  required Location location,
  required UnitPreferences units,
}) =>
    switch (notification) {
      DailySummaryNotification(:final today, :final current) => (
          id: dailySummaryNotificationId,
          title: '${location.name}: ${today.condition.description}',
          body: [
            'High ${formatTemperature(today.maxTemperature, units)}',
            'low ${formatTemperature(today.minTemperature, units)}',
            if (today.precipitationProbability case final chance? when chance > 0)
              '$chance% chance of rain',
            'now ${formatTemperature(current.temperature, units)}',
          ].join(' · '),
        ),
      RainAlertNotification(:final startsAt, :final stopsAt) => (
          id: rainAlertNotificationId,
          title: 'Rain starting around ${formatTime(startsAt, units)}',
          body: stopsAt == null
              ? 'In ${location.name}. It looks set to last a while.'
              : 'In ${location.name}, until about '
                  '${formatTime(stopsAt, units)}.',
        ),
    };
