/// When the sun is up on a given day. Near the poles it may not rise or set.
sealed class Daylight {
  const Daylight();

  const factory Daylight.unknown() = UnknownDaylight;

  /// Open-Meteo has no explicit polar flag. It sends equal times when the sun
  /// never rises, and times a full day apart when it never sets.
  factory Daylight.between(DateTime sunrise, DateTime sunset) {
    final length = sunset.difference(sunrise);
    if (length <= Duration.zero) return const PolarNight();
    // 23 hours covers a midnight-to-midnight day shortened by a DST change.
    if (length >= const Duration(hours: 23) &&
        sunrise.hour == 0 &&
        sunrise.minute == 0) {
      return const MidnightSun();
    }
    return SunTimes(sunrise: sunrise, sunset: sunset);
  }
}

final class UnknownDaylight extends Daylight {
  const UnknownDaylight();
}

/// The sun stays below the horizon all day.
final class PolarNight extends Daylight {
  const PolarNight();
}

/// The sun stays above the horizon all day.
final class MidnightSun extends Daylight {
  const MidnightSun();
}

final class SunTimes extends Daylight {
  const SunTimes({required this.sunrise, required this.sunset});

  final DateTime sunrise;
  final DateTime sunset;

  Duration get length => sunset.difference(sunrise);
}
