abstract interface class SettingsRepository {
  /// The saved timezone ID, or the default (`Europe/London`) if none is saved.
  String getTimezone();

  /// Throws a `StorageException` if the value could not be persisted.
  Future<void> saveTimezone(String timezoneId);
}
