import '../../../core/presentation/wall_clock.dart';
import '../../settings/domain/entities/unit_preferences.dart';
import '../../weather/presentation/weather_formatters.dart';

/// Map data comes in UTC. The rest of the app shows wall-clock time in the
/// forecast's timezone, so shift by its offset when known.
String formatMapTime(
  DateTime utc,
  Duration? utcOffset,
  UnitPreferences units,
) =>
    formatTime(wallClock(utc, utcOffset), units);
