/// Weather conditions as defined by the WMO weather interpretation codes that
/// Open-Meteo returns in `weather_code`.
enum WeatherCondition {
  clear('Clear sky'),
  mainlyClear('Mainly clear'),
  partlyCloudy('Partly cloudy'),
  overcast('Overcast'),
  fog('Fog'),
  drizzle('Drizzle'),
  freezingDrizzle('Freezing drizzle'),
  rain('Rain'),
  freezingRain('Freezing rain'),
  snow('Snow'),
  snowGrains('Snow grains'),
  rainShowers('Rain showers'),
  snowShowers('Snow showers'),
  thunderstorm('Thunderstorm'),
  thunderstormWithHail('Thunderstorm with hail'),
  unknown('Unknown');

  const WeatherCondition(this.description);

  final String description;

  // Exhaustive, so a new condition has to be classified here.
  bool get isWet => switch (this) {
        drizzle ||
        freezingDrizzle ||
        rain ||
        freezingRain ||
        rainShowers ||
        snow ||
        snowGrains ||
        snowShowers ||
        thunderstorm ||
        thunderstormWithHail =>
          true,
        clear || mainlyClear || partlyCloudy || overcast || fog || unknown =>
          false,
      };

  bool get isSnowy => switch (this) {
        snow || snowGrains || snowShowers => true,
        _ => false,
      };

  static WeatherCondition fromWmoCode(int code) => switch (code) {
        0 => clear,
        1 => mainlyClear,
        2 => partlyCloudy,
        3 => overcast,
        45 || 48 => fog,
        51 || 53 || 55 => drizzle,
        56 || 57 => freezingDrizzle,
        61 || 63 || 65 => rain,
        66 || 67 => freezingRain,
        71 || 73 || 75 => snow,
        77 => snowGrains,
        80 || 81 || 82 => rainShowers,
        85 || 86 => snowShowers,
        95 => thunderstorm,
        96 || 99 => thunderstormWithHail,
        _ => unknown,
      };
}
