import '../entities/unit_preferences.dart';

abstract interface class SettingsRepository {
  /// The saved timezone ID, or the default (`auto`) if none is saved.
  String getTimezone();

  /// Throws a `StorageException` if the value could not be persisted.
  Future<void> saveTimezone(String timezoneId);

  /// The saved units, with defaults for any that were never saved.
  UnitPreferences getUnits();

  /// Throws a `StorageException` if the value could not be persisted.
  Future<void> saveUnits(UnitPreferences units);
}
