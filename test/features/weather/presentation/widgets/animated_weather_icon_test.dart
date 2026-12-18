import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/presentation/widgets/animated_weather_icon.dart';

void main() {
  Widget app(WeatherCondition condition, {bool reduceMotion = false}) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(reduceMotion: reduceMotion),
          child: Center(
            child: AnimatedWeatherIcon(condition: condition, isDay: true),
          ),
        ),
      );

  testWidgets('floats continuously', (tester) async {
    await tester.pumpWidget(app(WeatherCondition.clear));
    final before = tester.getCenter(find.byIcon(Icons.wb_sunny).last);

    await tester.pump(const Duration(milliseconds: 1200));

    final after = tester.getCenter(find.byIcon(Icons.wb_sunny).last);
    expect(after.dy, lessThan(before.dy));
  });

  testWidgets('keeps floating after the condition changes', (tester) async {
    await tester.pumpWidget(app(WeatherCondition.clear));
    await tester.pumpWidget(app(WeatherCondition.rain));
    expect(find.byIcon(Icons.water_drop), findsWidgets);

    // Well past one full cycle.
    await tester.pump(const Duration(seconds: 10));
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('stops and resumes with the reduce motion setting', (
    tester,
  ) async {
    await tester.pumpWidget(app(WeatherCondition.clear));
    await tester.pumpWidget(app(WeatherCondition.clear, reduceMotion: true));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(app(WeatherCondition.clear));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue);
  });
}
