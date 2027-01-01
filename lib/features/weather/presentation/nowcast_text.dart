import '../../settings/domain/entities/unit_preferences.dart';
import '../domain/entities/precipitation_nowcast.dart';
import '../domain/entities/weather_forecast.dart';
import 'weather_formatters.dart';

/// Chance at or above which an hour counts as "likely" to be wet.
const likelyChance = 50;

/// How far ahead the hourly fallback looks.
const _fallbackHours = 12;

/// One sentence about rain or snow soon: "Rain likely around 00:00".
///
/// Uses the 15-minute nowcast when there is one, and the hourly chance of
/// rain otherwise. Null when there is nothing worth saying, or the forecast
/// is an old saved copy.
String? describeUpcomingPrecipitation(
  WeatherForecast forecast,
  UnitPreferences units,
) {
  if (forecast.isStale) return null;
  // Below freezing it falls as snow.
  final word = forecast.current.temperature <= 0 ? 'Snow' : 'Rain';
  String at(DateTime time) => formatTime(time, units);

  switch (forecast.nowcast) {
    case NowcastDry():
      return 'No ${word.toLowerCase()} expected in the next 2 hours';
    case NowcastRaining(:final stopsAt):
      return stopsAt == null
          ? '$word for at least the next 2 hours'
          : '$word stopping around ${at(stopsAt)}';
    case NowcastRainExpected(:final startsAt, :final stopsAt):
      return stopsAt == null
          ? '$word starting around ${at(startsAt)}'
          : '$word from around ${at(startsAt)} to ${at(stopsAt)}';
    case NowcastUnavailable():
      final next = forecast.nextHours(_fallbackHours).skip(1).where(
            (h) => (h.precipitationProbability ?? 0) >= likelyChance,
          );
      return next.isEmpty
          ? null
          : '$word likely around ${formatHour(next.first.time, units)}';
  }
}
