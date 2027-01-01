import '../entities/notification_preferences.dart';

abstract interface class NotificationSettingsRepository {
  NotificationPreferences getPreferences();

  /// Throws a `StorageException` if the value could not be persisted.
  Future<void> savePreferences(NotificationPreferences preferences);

  NotificationHistory getHistory();

  /// Best effort: never throws.
  Future<void> saveHistory(NotificationHistory history);
}
