import '../entities/timezone_option.dart';
import '../repositories/settings_repository.dart';

class SaveTimezone {
  const SaveTimezone(this._repository);

  final SettingsRepository _repository;

  /// Throws an [ArgumentError] for a timezone the app does not offer. That is
  /// a programming error, not a runtime failure, so it is not an AppException.
  Future<void> call(String timezoneId) {
    if (!TimezoneOption.isSupported(timezoneId)) {
      throw ArgumentError.value(timezoneId, 'timezoneId', 'Unsupported');
    }
    return _repository.saveTimezone(timezoneId);
  }
}
