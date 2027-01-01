import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/entities/unit_preferences.dart';

class SettingsLocalDataSource {
  const SettingsLocalDataSource(this._prefs);

  static const timezoneKey = 'settings.timezone';
  static const temperatureUnitKey = 'settings.temperatureUnit';
  static const windSpeedUnitKey = 'settings.windSpeedUnit';
  static const timeFormatKey = 'settings.timeFormat';
  static const precipitationUnitKey = 'settings.precipitationUnit';
  static const pressureUnitKey = 'settings.pressureUnit';

  final SharedPreferences _prefs;

  String? readTimezone() => _prefs.getString(timezoneKey);

  Future<void> writeTimezone(String timezoneId) =>
      _write(timezoneKey, timezoneId);

  UnitPreferences readUnits() {
    const defaults = UnitPreferences();
    return UnitPreferences(
      temperature: _readEnum(
        temperatureUnitKey,
        TemperatureUnit.values,
        defaults.temperature,
      ),
      windSpeed: _readEnum(
        windSpeedUnitKey,
        WindSpeedUnit.values,
        defaults.windSpeed,
      ),
      timeFormat: _readEnum(
        timeFormatKey,
        TimeFormat.values,
        defaults.timeFormat,
      ),
      precipitation: _readEnum(
        precipitationUnitKey,
        PrecipitationUnit.values,
        defaults.precipitation,
      ),
      pressure: _readEnum(
        pressureUnitKey,
        PressureUnit.values,
        defaults.pressure,
      ),
    );
  }

  Future<void> writeUnits(UnitPreferences units) async {
    await _write(temperatureUnitKey, units.temperature.name);
    await _write(windSpeedUnitKey, units.windSpeed.name);
    await _write(timeFormatKey, units.timeFormat.name);
    await _write(precipitationUnitKey, units.precipitation.name);
    await _write(pressureUnitKey, units.pressure.name);
  }

  T _readEnum<T extends Enum>(String key, List<T> values, T fallback) =>
      values.asNameMap()[_prefs.getString(key)] ?? fallback;

  Future<void> _write(String key, String value) async {
    final bool ok;
    try {
      ok = await _prefs.setString(key, value);
    } on Exception catch (e) {
      throw StorageException('Failed to save $key', cause: e);
    }
    if (!ok) throw StorageException('Failed to save $key');
  }
}
