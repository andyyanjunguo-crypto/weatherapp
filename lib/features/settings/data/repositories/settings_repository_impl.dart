import '../../domain/entities/timezone_option.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._local);

  final SettingsLocalDataSource _local;

  @override
  String getTimezone() => _local.readTimezone() ?? TimezoneOption.defaultId;

  @override
  Future<void> saveTimezone(String timezoneId) =>
      _local.writeTimezone(timezoneId);
}
