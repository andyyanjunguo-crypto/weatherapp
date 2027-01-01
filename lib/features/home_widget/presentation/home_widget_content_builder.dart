import '../../location/domain/entities/location.dart';
import '../../settings/domain/entities/unit_preferences.dart';
import '../../weather/domain/entities/weather_condition.dart';
import '../../weather/domain/entities/weather_forecast.dart';
import '../../weather/presentation/weather_formatters.dart';
import '../domain/entities/home_widget_content.dart';

HomeWidgetContent buildHomeWidgetContent(
  WeatherForecast forecast,
  Location location,
  UnitPreferences units,
) {
  final current = forecast.current;
  final today = forecast.daily.first;
  return HomeWidgetContent(
    location: location.name,
    temperature: formatTemperature(current.temperature, units),
    condition: current.condition.description,
    highLow: 'H ${formatTemperature(today.maxTemperature, units)} · '
        'L ${formatTemperature(today.minTemperature, units)}',
    updated: 'Updated ${formatTime(current.time, units)}',
    symbol: _symbol(current.condition, isDay: current.isDay),
  );
}

String _symbol(WeatherCondition condition, {required bool isDay}) =>
    switch (condition) {
      WeatherCondition.clear || WeatherCondition.mainlyClear =>
        isDay ? '☀️' : '🌙',
      WeatherCondition.partlyCloudy => isDay ? '⛅' : '☁️',
      WeatherCondition.overcast => '☁️',
      WeatherCondition.fog => '🌫️',
      WeatherCondition.drizzle ||
      WeatherCondition.freezingDrizzle ||
      WeatherCondition.rain ||
      WeatherCondition.freezingRain =>
        '🌧️',
      WeatherCondition.rainShowers => '🌦️',
      WeatherCondition.snow ||
      WeatherCondition.snowGrains ||
      WeatherCondition.snowShowers =>
        '🌨️',
      WeatherCondition.thunderstorm ||
      WeatherCondition.thunderstormWithHail =>
        '⛈️',
      WeatherCondition.unknown => '🌡️',
    };
