import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/notification_preferences.dart';

class NotificationSettingsLocalDataSource {
  const NotificationSettingsLocalDataSource(this._prefs);

  static const dailySummaryKey = 'notifications.dailySummary';
  static const summaryHourKey = 'notifications.summaryHour';
  static const rainAlertsKey = 'notifications.rainAlerts';
  static const lastSummaryDayKey = 'notifications.lastSummaryDay';
  static const lastRainAlertKey = 'notifications.lastRainAlert';

  final SharedPreferences _prefs;

  NotificationPreferences readPreferences() {
    const defaults = NotificationPreferences();
    final hour = _prefs.get(summaryHourKey);
    return NotificationPreferences(
      dailySummary: _readBool(dailySummaryKey) ?? defaults.dailySummary,
      summaryHour: hour is int && hour >= 0 && hour < 24
          ? hour
          : defaults.summaryHour,
      rainAlerts: _readBool(rainAlertsKey) ?? defaults.rainAlerts,
    );
  }

  Future<void> writePreferences(NotificationPreferences preferences) async {
    try {
      final ok = await _prefs.setBool(
            dailySummaryKey,
            preferences.dailySummary,
          ) &&
          await _prefs.setInt(summaryHourKey, preferences.summaryHour) &&
          await _prefs.setBool(rainAlertsKey, preferences.rainAlerts);
      if (!ok) throw const StorageException('Failed to save notifications');
    } on AppException {
      rethrow;
    } on Exception catch (e) {
      throw StorageException('Failed to save notifications', cause: e);
    }
  }

  NotificationHistory readHistory() => NotificationHistory(
        lastSummaryDay: _readTime(lastSummaryDayKey),
        lastRainAlert: _readTime(lastRainAlertKey),
      );

  Future<void> writeHistory(NotificationHistory history) async {
    try {
      for (final (key, time) in [
        (lastSummaryDayKey, history.lastSummaryDay),
        (lastRainAlertKey, history.lastRainAlert),
      ]) {
        if (time == null) {
          await _prefs.remove(key);
        } else {
          await _prefs.setString(key, time.toIso8601String());
        }
      }
    } on Exception {
      // Best effort: at worst a notification is repeated.
    }
  }

  bool? _readBool(String key) {
    final value = _prefs.get(key);
    return value is bool ? value : null;
  }

  DateTime? _readTime(String key) {
    final value = _prefs.get(key);
    return value is String ? DateTime.tryParse(value) : null;
  }
}
