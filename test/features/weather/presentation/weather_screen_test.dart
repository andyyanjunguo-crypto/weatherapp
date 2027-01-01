import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/app.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/storage/storage_providers.dart';
import 'package:weather_app/features/location/presentation/providers/location_providers.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/presentation/providers/weather_providers.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeWeatherRepository weatherRepo;
  late FakeLocationRepository locationRepo;
  late FakeDeviceLocationRepository deviceRepo;
  late FakeAirQualityRepository airQualityRepo;

  /// Tall enough to show every card without scrolling.
  void useTallPhone(WidgetTester tester) {
    tester.view.physicalSize = const Size(430, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpApp(WidgetTester tester) async {
    // The weather icon floats forever, so pumpAndSettle would never return.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weatherRepositoryProvider.overrideWithValue(weatherRepo),
          locationRepositoryProvider.overrideWithValue(locationRepo),
          deviceLocationRepositoryProvider.overrideWithValue(deviceRepo),
          airQualityRepositoryProvider.overrideWithValue(airQualityRepo),
          ...backgroundFeatureOverrides(),
        ],
        retry: (_, _) => null,
        child: const WeatherApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    weatherRepo = FakeWeatherRepository();
    locationRepo = FakeLocationRepository(results: [paris]);
    deviceRepo = FakeDeviceLocationRepository();
    airQualityRepo = FakeAirQualityRepository();
  });

  testWidgets('shows current weather and the 7-day forecast', (tester) async {
    useTallPhone(tester);
    await pumpApp(tester);

    expect(find.text('London'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('current-temperature'))).data,
      '8°',
    );
    expect(find.text('Feels like 6°'), findsOneWidget);
    expect(find.text('81%'), findsOneWidget);
    expect(find.text('15 km/h SW'), findsOneWidget);
    expect(find.text('Updated 14:45 GMT (Europe/London)'), findsOneWidget);
    expect(find.text('What to wear'), findsOneWidget);
    expect(find.text('7-day forecast'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Sat'), findsOneWidget);
    expect(find.text('High 9°  ·  Low 3°'), findsOneWidget);
    expect(find.text('2° warmer than yesterday'), findsOneWidget);
    expect(find.textContaining('Couldn\'t update'), findsNothing);
  });

  testWidgets('shows the next 24 hours, starting now', (tester) async {
    useTallPhone(tester);
    await pumpApp(tester);

    final strip = find.byKey(const Key('hourly-strip'));
    Finder inStrip(String text) =>
        find.descendant(of: strip, matching: find.text(text));
    expect(inStrip('Now'), findsOneWidget);
    expect(inStrip('14:00'), findsNothing);
    expect(inStrip('15:00'), findsOneWidget);
    expect(inStrip('13:00'), findsOneWidget, reason: 'tomorrow');
  });

  testWidgets('shows sun, UV, pressure and air quality details',
      (tester) async {
    useTallPhone(tester);
    await pumpApp(tester);

    for (final text in [
      '07:58',
      '7 h 53 min of daylight',
      '15:51',
      '0 · Low',
      '1021 hPa',
      '11 km',
      'Waxing crescent',
      'Fair · 24',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('an air quality failure does not hide the weather',
      (tester) async {
    useTallPhone(tester);
    airQualityRepo.error = const ServerException('down', statusCode: 503);
    await pumpApp(tester);

    expect(find.text('Not available right now.'), findsOneWidget);
    expect(find.text('7-day forecast'), findsOneWidget);
  });

  testWidgets('says when a saved forecast is shown', (tester) async {
    weatherRepo.result = sampleForecast(isStale: true);
    await pumpApp(tester);

    expect(find.textContaining('saved forecast from Fri 14:45'), findsOneWidget);
  });

  testWidgets('tapping a day opens its details', (tester) async {
    useTallPhone(tester);
    await pumpApp(tester);

    await tester.tap(find.text('Sat'));
    await tester.pumpAndSettle();

    expect(find.text('Saturday 12 December'), findsOneWidget);
    expect(find.text('High 10°  ·  Low 4°'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('23:00'), findsOneWidget);
    expect(find.text('22 km/h'), findsOneWidget);
  });

  testWidgets('changing units updates the forecast without a new download',
      (tester) async {
    useTallPhone(tester);
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    for (final option in ['Fahrenheit (°F)', 'mph', '12-hour']) {
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
    }
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('current-temperature'))).data,
      '47°',
    );
    expect(find.text('9 mph SW'), findsOneWidget);
    expect(find.text('7:58 AM'), findsOneWidget);
    expect(find.text('3 PM'), findsOneWidget);
    expect(weatherRepo.requests, hasLength(1));
  });

  testWidgets('"Use my location" shows the weather where the device is',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Cities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();

    expect(find.text('Leeds'), findsOneWidget);
    expect(weatherRepo.requests.last.latitude, leeds.latitude);
  });

  testWidgets('explains why the location is unavailable', (tester) async {
    deviceRepo.error = const DeviceLocationException(
      'denied',
      DeviceLocationFailure.permissionDenied,
    );
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Cities'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Location access is off'), findsOneWidget);
    expect(find.text('Use my location'), findsOneWidget, reason: 'stays open');
  });

  testWidgets('shows an error with a working retry button', (tester) async {
    weatherRepo.error = const NetworkException('offline');
    await pumpApp(tester);

    expect(find.textContaining('No connection'), findsOneWidget);

    weatherRepo.error = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('7-day forecast'), findsOneWidget);
  });

  testWidgets('searching and picking a city loads its forecast',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Cities'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('search-field')), 'Pa');
    await tester.pump(const Duration(seconds: 1));
    expect(locationRepo.queries, isEmpty, reason: 'below 3 characters');
    expect(find.textContaining('at least 3 characters'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search-field')), 'Paris');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(locationRepo.queries, ['Paris']);

    await tester.tap(find.text('Île-de-France, France'));
    await tester.pumpAndSettle();

    expect(find.text('Paris'), findsOneWidget);
    expect(weatherRepo.requests.last.latitude, paris.latitude);

    // The city is saved, and can be removed again.
    await tester.tap(find.byTooltip('Cities'));
    await tester.pumpAndSettle();
    expect(find.text('Île-de-France, France'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove Paris'));
    await tester.pumpAndSettle();
    expect(find.text('Île-de-France, France'), findsNothing);
  });

  testWidgets('changing the timezone in Settings refetches the forecast',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Paris'), 100);
    // Settings has grown: make sure the whole row is on screen, not just
    // its top edge.
    await tester.ensureVisible(find.text('Paris'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paris'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(weatherRepo.requests.last.timezone, 'Europe/Paris');
    expect(find.textContaining('Europe/Paris'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    for (final condition in WeatherCondition.values) {
      for (final isDay in [true, false]) {
        testWidgets(
          'text is readable: ${condition.name}, isDay $isDay, '
          '${brightness.name} theme',
          (tester) async {
            useTallPhone(tester);
            tester.platformDispatcher.platformBrightnessTestValue = brightness;
            addTearDown(
              tester.platformDispatcher.clearPlatformBrightnessTestValue,
            );
            weatherRepo.result = sampleForecast(
              condition: condition,
              isDay: isDay,
            );
            await pumpApp(tester);

            await expectLater(tester, meetsGuideline(textContrastGuideline));
          },
        );
      }
    }
  }
}
