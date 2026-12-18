import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/domain/entities/weather_forecast.dart';
import 'package:weather_app/features/weather/presentation/widgets/clothing_advice_card.dart';

CurrentWeather _weather({
  double feelsLike = 15,
  double precipitation = 0,
  double windSpeed = 5,
  WeatherCondition condition = WeatherCondition.overcast,
}) => CurrentWeather(
  time: DateTime(2026, 12, 11, 14, 45),
  temperature: 15,
  apparentTemperature: feelsLike,
  relativeHumidity: 60,
  precipitation: precipitation,
  windSpeed: windSpeed,
  windDirection: 0,
  isDay: true,
  condition: condition,
);

void main() {
  for (final (feelsLike, start) in [
    (28.0, "It's hot"),
    (27.9, 'Mild'),
    (20.0, 'Mild'),
    (19.9, 'Cool'),
    (12.0, 'Cool'),
    (11.9, 'Cold'),
    (5.0, 'Cold'),
    (4.9, 'Freezing'),
  ]) {
    test('feels like $feelsLike° starts with "$start"', () {
      final advice = clothingAdvice(_weather(feelsLike: feelsLike));
      expect(advice.summary, startsWith(start));
      expect(advice.icon, Icons.checkroom_outlined);
    });
  }

  for (final condition in [
    WeatherCondition.drizzle,
    WeatherCondition.freezingDrizzle,
    WeatherCondition.rain,
    WeatherCondition.freezingRain,
    WeatherCondition.rainShowers,
    WeatherCondition.thunderstorm,
    WeatherCondition.thunderstormWithHail,
  ]) {
    test('suggests an umbrella for ${condition.name}', () {
      final advice = clothingAdvice(_weather(condition: condition));
      expect(advice.summary, contains('umbrella'));
      expect(advice.icon, Icons.umbrella_outlined);
    });
  }

  for (final condition in [
    WeatherCondition.snow,
    WeatherCondition.snowGrains,
    WeatherCondition.snowShowers,
  ]) {
    test('suggests boots for ${condition.name}', () {
      final advice = clothingAdvice(_weather(condition: condition));
      expect(advice.summary, contains('waterproof boots'));
    });
  }

  test('measured precipitation counts as wet whatever the condition', () {
    final advice = clothingAdvice(_weather(precipitation: 0.2));
    expect(advice.summary, contains('umbrella'));
  });

  test('suggests a windproof layer from 30 km/h when dry', () {
    expect(
      clothingAdvice(_weather(windSpeed: 30)).summary,
      contains('windproof'),
    );
    expect(
      clothingAdvice(_weather(windSpeed: 29)).summary,
      isNot(contains('windproof')),
    );
  });

  group('rain on the way', () {
    List<HourlyForecast> hours(
      int probability, {
      WeatherCondition condition = WeatherCondition.rain,
    }) => [
      for (final (hour, percent) in [(14, 100), (15, 10), (18, probability)])
        HourlyForecast(
          time: DateTime(2026, 12, 11, hour),
          temperature: 10,
          precipitationProbability: percent,
          isDay: true,
          condition: condition,
        ),
    ];

    test('is mentioned when it is dry now', () {
      final advice = clothingAdvice(_weather(), hours(50));
      expect(advice.summary, contains('Rain is likely around 18:00'));
      expect(advice.icon, Icons.umbrella_outlined);
    });

    test('is not mentioned below 50%', () {
      final advice = clothingAdvice(_weather(), hours(49));
      expect(advice.summary, isNot(contains('likely')));
    });

    test('is not mentioned when it is already raining', () {
      final advice = clothingAdvice(_weather(precipitation: 1), hours(90));
      expect(advice.summary, isNot(contains('likely')));
    });

    test('suggests boots when it will be snow', () {
      final advice = clothingAdvice(
        _weather(),
        hours(80, condition: WeatherCondition.snow),
      );
      expect(advice.summary, contains('Snow is likely around 18:00'));
    });

    test('does not replace the wind advice', () {
      final advice = clothingAdvice(_weather(windSpeed: 40), hours(80));
      expect(advice.summary, contains('umbrella'));
      expect(advice.summary, contains('windproof'));
    });
  });
}
