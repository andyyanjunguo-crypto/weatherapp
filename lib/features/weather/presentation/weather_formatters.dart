import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/entities/weather_condition.dart';

String formatTemperature(double celsius) => '${celsius.round()}°';

/// 16-point compass name for the direction the wind is blowing from.
String compassDirection(int degrees) {
  const points = [
    'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'SSE',
    'S', 'SSW', 'SW', 'WSW', 'W', 'WNW', 'NW', 'NNW',
  ];
  final index = ((degrees % 360) / 22.5).round() % points.length;
  return points[index];
}

/// "Today" when [date] falls on the same calendar day as [today], otherwise
/// the abbreviated weekday ("Mon").
String dayLabel(DateTime date, {required DateTime today}) {
  final sameDay = date.year == today.year &&
      date.month == today.month &&
      date.day == today.day;
  return sameDay ? 'Today' : DateFormat.E().format(date);
}

/// Times are wall-clock values in the forecast timezone; format them as-is.
String formatTime(DateTime time) => DateFormat.Hm().format(time);

IconData iconFor(WeatherCondition condition, {bool isDay = true}) =>
    switch (condition) {
      WeatherCondition.clear ||
      WeatherCondition.mainlyClear =>
        isDay ? Icons.wb_sunny : Icons.nightlight_round,
      WeatherCondition.partlyCloudy => Icons.wb_cloudy,
      WeatherCondition.overcast => Icons.cloud,
      WeatherCondition.fog => Icons.foggy,
      WeatherCondition.drizzle || WeatherCondition.freezingDrizzle => Icons.grain,
      WeatherCondition.rain || WeatherCondition.freezingRain => Icons.water_drop,
      WeatherCondition.rainShowers => Icons.umbrella,
      WeatherCondition.snow || WeatherCondition.snowGrains => Icons.ac_unit,
      WeatherCondition.snowShowers => Icons.cloudy_snowing,
      WeatherCondition.thunderstorm ||
      WeatherCondition.thunderstormWithHail =>
        Icons.thunderstorm,
      WeatherCondition.unknown => Icons.help_outline,
    };
