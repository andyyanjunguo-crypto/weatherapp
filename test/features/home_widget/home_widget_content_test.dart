import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/home_widget/presentation/home_widget_content_builder.dart';
import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/settings/domain/entities/unit_preferences.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';

import '../../helpers/fakes.dart';

void main() {
  test('words the widget in the user\'s units', () {
    final content = buildHomeWidgetContent(
      sampleForecast(condition: WeatherCondition.clear, isDay: false),
      Location.london,
      const UnitPreferences(
        temperature: TemperatureUnit.fahrenheit,
        timeFormat: TimeFormat.twelveHour,
      ),
    );
    expect(content.location, 'London');
    expect(content.temperature, '47°');
    expect(content.highLow, 'H 48° · L 37°');
    expect(content.updated, 'Updated 2:45 PM');
    expect(content.symbol, '🌙');
  });
}
