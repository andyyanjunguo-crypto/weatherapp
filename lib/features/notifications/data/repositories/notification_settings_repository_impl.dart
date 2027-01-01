import '../../domain/entities/notification_preferences.dart';
import '../../domain/repositories/notification_settings_repository.dart';
import '../datasources/notification_settings_local_data_source.dart';

class NotificationSettingsRepositoryImpl
    implements NotificationSettingsRepository {
  const NotificationSettingsRepositoryImpl(this._local);

  final NotificationSettingsLocalDataSource _local;

  @override
  NotificationPreferences getPreferences() => _local.readPreferences();

  @override
  Future<void> savePreferences(NotificationPreferences preferences) =>
      _local.writePreferences(preferences);

  @override
  NotificationHistory getHistory() => _local.readHistory();

  @override
  Future<void> saveHistory(NotificationHistory history) =>
      _local.writeHistory(history);
}
