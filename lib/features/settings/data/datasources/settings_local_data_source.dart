import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/app_exception.dart';

class SettingsLocalDataSource {
  const SettingsLocalDataSource(this._prefs);

  static const timezoneKey = 'settings.timezone';

  final SharedPreferences _prefs;

  String? readTimezone() => _prefs.getString(timezoneKey);

  Future<void> writeTimezone(String timezoneId) async {
    final bool ok;
    try {
      ok = await _prefs.setString(timezoneKey, timezoneId);
    } on Exception catch (e) {
      throw StorageException('Failed to save timezone', cause: e);
    }
    if (!ok) throw const StorageException('Failed to save timezone');
  }
}
