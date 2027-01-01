import 'dart:ui' show DartPluginRegistrant;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../core/error/app_exception.dart';
import '../core/network/api_client.dart';
import '../features/home_widget/data/datasources/home_widget_data_source.dart';
import '../features/home_widget/data/repositories/home_widget_repository_impl.dart';
import '../features/home_widget/presentation/home_widget_content_builder.dart';
import '../features/location/data/datasources/location_local_data_source.dart';
import '../features/location/data/repositories/saved_locations_repository_impl.dart';
import '../features/location/domain/usecases/get_selected_location.dart';
import '../features/notifications/data/datasources/notification_platform_data_source.dart';
import '../features/notifications/data/datasources/notification_settings_local_data_source.dart';
import '../features/notifications/data/repositories/notification_delivery_repository_impl.dart';
import '../features/notifications/data/repositories/notification_settings_repository_impl.dart';
import '../features/notifications/domain/entities/notification_preferences.dart';
import '../features/notifications/domain/entities/planned_notification.dart';
import '../features/notifications/domain/usecases/plan_notifications.dart';
import '../features/notifications/presentation/notification_text.dart';
import '../features/settings/data/datasources/settings_local_data_source.dart';
import '../features/settings/data/repositories/settings_repository_impl.dart';
import '../features/weather/data/datasources/weather_local_data_source.dart';
import '../features/weather/data/datasources/weather_remote_data_source.dart';
import '../features/weather/data/repositories/weather_repository_impl.dart';

/// Runs in a background isolate, started by the OS through `workmanager`.
/// The name and annotation keep it from being stripped from release builds.
@pragma('vm:entry-point')
void backgroundDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await refreshInBackground();
    } on AppException {
      // Offline or the API is down: try again next time.
    }
    // Always "success": a retry storm would only drain the battery.
    return true;
  });
}

/// Fetches the forecast for the place shown in the app, sends any
/// notifications that are due, and updates the home-screen widget.
///
/// Riverpod isn't running here, so this is a small composition root of its
/// own, built from the same repositories and use cases as the app.
Future<void> refreshInBackground() async {
  DartPluginRegistrant.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // The app may have changed settings since this isolate last ran.
  await prefs.reload();

  final client = http.Client();
  try {
    final location = GetSelectedLocation(
      SavedLocationsRepositoryImpl(LocationLocalDataSource(prefs)),
    )();
    final settings = SettingsRepositoryImpl(SettingsLocalDataSource(prefs));
    final units = settings.getUnits();
    final forecast = await WeatherRepositoryImpl(
      WeatherRemoteDataSource(ApiClient(client)),
      WeatherLocalDataSource(prefs),
    ).getForecast(
      latitude: location.latitude,
      longitude: location.longitude,
      timezone: settings.getTimezone(),
    );

    if (!forecast.isStale) {
      await const HomeWidgetRepositoryImpl(HomeWidgetDataSource())
          .update(buildHomeWidgetContent(forecast, location, units));
    }

    final notificationSettings = NotificationSettingsRepositoryImpl(
      NotificationSettingsLocalDataSource(prefs),
    );
    final history = notificationSettings.getHistory();
    final due = const PlanNotifications()(
      preferences: notificationSettings.getPreferences(),
      history: history,
      forecast: forecast,
    );
    if (due.isEmpty) return;

    final delivery =
        NotificationDeliveryRepositoryImpl(NotificationPlatformDataSource());
    for (final notification in due) {
      final text =
          notificationText(notification, location: location, units: units);
      await delivery.show(id: text.id, title: text.title, body: text.body);
    }
    final now = forecast.current.time;
    await notificationSettings.saveHistory(
      NotificationHistory(
        lastSummaryDay: due.any((n) => n is DailySummaryNotification)
            ? DateTime(now.year, now.month, now.day)
            : history.lastSummaryDay,
        lastRainAlert: due.any((n) => n is RainAlertNotification)
            ? now
            : history.lastRainAlert,
      ),
    );
  } finally {
    client.close();
  }
}
