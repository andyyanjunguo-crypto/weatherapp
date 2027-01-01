import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../settings/domain/entities/unit_preferences.dart';
import '../domain/entities/weather_condition.dart';

/// The whole number shown for a temperature, in the user's unit.
int displayTemperature(
  double celsius, [
  UnitPreferences units = const UnitPreferences(),
]) =>
    units.temperature.fromCelsius(celsius).round();

String formatTemperature(
  double celsius, [
  UnitPreferences units = const UnitPreferences(),
]) =>
    '${displayTemperature(celsius, units)}°';

String formatWindSpeed(
  double kmPerHour, [
  UnitPreferences units = const UnitPreferences(),
]) =>
    '${units.windSpeed.fromKilometres(kmPerHour).round()} '
    '${units.windSpeed.symbol}';

/// "1.2 mm" or "0.05 in".
String formatPrecipitation(
  double millimetres, [
  UnitPreferences units = const UnitPreferences(),
]) {
  final unit = units.precipitation;
  return '${unit.fromMillimetres(millimetres).toStringAsFixed(unit.decimals)} '
      '${unit.symbol}';
}

/// "1021 hPa", "30.14 inHg" or "766 mmHg".
String formatPressure(
  double hPa, [
  UnitPreferences units = const UnitPreferences(),
]) {
  final unit = units.pressure;
  return '${unit.fromHectopascals(hPa).toStringAsFixed(unit.decimals)} '
      '${unit.symbol}';
}

/// One decimal below 10 ("2.5 km"), whole numbers above ("24 km").
String formatVisibility(
  double metres, [
  UnitPreferences units = const UnitPreferences(),
]) {
  final distance = units.windSpeed.fromKilometres(metres / 1000);
  return '${distance.toStringAsFixed(distance < 9.95 ? 1 : 0)} '
      '${units.windSpeed.distanceSymbol}';
}

/// "7 h 51 min".
String formatDuration(Duration duration) =>
    '${duration.inHours} h ${duration.inMinutes % 60} min';

/// The World Health Organization's name for a UV index value.
String uvLevel(double index) => switch (index.round()) {
      <= 2 => 'Low',
      <= 5 => 'Moderate',
      <= 7 => 'High',
      <= 10 => 'Very high',
      _ => 'Extreme',
    };

/// Compares the two highs as displayed, so that the text always matches the
/// numbers the user can see.
String compareWithYesterday({
  required double today,
  required double yesterday,
  UnitPreferences units = const UnitPreferences(),
}) {
  final difference = displayTemperature(today, units) -
      displayTemperature(yesterday, units);
  return switch (difference) {
    0 => 'About the same as yesterday',
    > 0 => '$difference° warmer than yesterday',
    _ => '${-difference}° cooler than yesterday',
  };
}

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
String formatTime(
  DateTime time, [
  UnitPreferences units = const UnitPreferences(),
]) =>
    switch (units.timeFormat) {
      TimeFormat.twentyFourHour => DateFormat('HH:mm').format(time),
      TimeFormat.twelveHour => DateFormat('h:mm a').format(time),
    };

/// Like [formatTime], but shorter for times on the hour ("3 PM").
String formatHour(
  DateTime time, [
  UnitPreferences units = const UnitPreferences(),
]) =>
    switch (units.timeFormat) {
      TimeFormat.twentyFourHour => DateFormat('HH:mm').format(time),
      TimeFormat.twelveHour => DateFormat('h a').format(time),
    };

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
