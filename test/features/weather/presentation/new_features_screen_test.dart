import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/app.dart';
import 'package:weather_app/core/storage/storage_providers.dart';
import 'package:weather_app/features/alerts/domain/entities/weather_alert.dart';
import 'package:weather_app/features/alerts/domain/entities/weather_alerts.dart';
import 'package:weather_app/features/location/data/datasources/location_local_data_source.dart';
import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/location/presentation/providers/location_providers.dart';
import 'package:weather_app/features/weather/domain/entities/pollen.dart';
import 'package:weather_app/features/weather/domain/entities/precipitation_nowcast.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/domain/entities/weather_forecast.dart';
import 'package:weather_app/features/weather/domain/repositories/extended_forecast_repository.dart';
import 'package:weather_app/features/weather/presentation/providers/weather_providers.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeWeatherRepository weatherRepo;
  late FakePollenRepository pollenRepo;
  late FakeAlertsRepository alertsRepo;
  late FakeRadarRepository radarRepo;

  setUp(() {
    weatherRepo = FakeWeatherRepository();
    pollenRepo = FakePollenRepository();
    alertsRepo = FakeAlertsRepository();
    radarRepo = FakeRadarRepository();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
  }) async {
    tester.view.physicalSize = const Size(430, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    SharedPreferences.setMockInitialValues(prefs);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider
              .overrideWithValue(await SharedPreferences.getInstance()),
          weatherRepositoryProvider.overrideWithValue(weatherRepo),
          locationRepositoryProvider
              .overrideWithValue(FakeLocationRepository()),
          deviceLocationRepositoryProvider
              .overrideWithValue(FakeDeviceLocationRepository()),
          airQualityRepositoryProvider
              .overrideWithValue(FakeAirQualityRepository()),
          extendedForecastRepositoryProvider
              .overrideWithValue(_FakeExtendedForecastRepository()),
          ...backgroundFeatureOverrides(
            pollen: pollenRepo,
            alerts: alertsRepo,
            radar: radarRepo,
          ),
        ],
        retry: (_, _) => null,
        child: const WeatherApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the radar card for the selected place', (tester) async {
    await pumpApp(tester);

    expect(find.text('Radar'), findsOneWidget);
    expect(find.text('6-hour forecast'), findsOneWidget);
    expect(find.byTooltip('Temperature'), findsOneWidget);
    expect(radarRepo.areas.single.contains(51.5, -0.13), isTrue);
  });

  testWidgets('says when rain is coming, from the 15-minute forecast',
      (tester) async {
    final base = sampleForecast();
    weatherRepo.result = WeatherForecast(
      timezone: base.timezone,
      timezoneAbbreviation: base.timezoneAbbreviation,
      current: base.current,
      daily: base.daily,
      hourly: base.hourly,
      minutely: [
        for (var i = 0; i < 8; i++)
          MinutelyPrecipitation(
            time: DateTime(2026, 12, 11, 14, 45).add(Duration(minutes: 15 * i)),
            precipitation: i >= 2 && i < 4 ? 0.5 : 0,
          ),
      ],
    );
    await pumpApp(tester);

    expect(find.text('Rain from around 15:15 to 15:45'), findsOneWidget);
  });

  testWidgets('shows a warning banner that opens the full warning',
      (tester) async {
    alertsRepo.result = WeatherAlerts(
      isCovered: true,
      alerts: [
        WeatherAlert(
          id: '1',
          event: 'Yellow wind warning',
          severity: AlertSeverity.moderate,
          source: 'UK Met Office',
          description: 'Strong winds may cause disruption.',
          instruction: 'Secure loose objects.',
          onset: DateTime.utc(2027, 1, 2, 9),
          expires: DateTime.utc(2099, 1, 2, 21),
        ),
      ],
    );
    await pumpApp(tester);

    expect(find.text('Yellow wind warning'), findsOneWidget);
    await tester.tap(find.text('Yellow wind warning'));
    await tester.pumpAndSettle();

    expect(find.text('Weather warnings'), findsOneWidget);
    expect(find.text('Secure loose objects.'), findsOneWidget);
    expect(find.text('Issued by UK Met Office'), findsOneWidget);
  });

  testWidgets('shows no banner and no pollen where there is nothing to show',
      (tester) async {
    await pumpApp(tester);

    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
    expect(find.text('Pollen'), findsNothing);
  });

  testWidgets('shows pollen levels where they are available', (tester) async {
    pollenRepo.result = const Pollen({
      PollenType.birch: 120,
      PollenType.grass: 0,
    });
    await pumpApp(tester);

    expect(find.text('Pollen'), findsOneWidget);
    expect(find.text('High overall'), findsOneWidget);
    expect(find.text('Birch'), findsOneWidget);
    expect(find.text('Grass'), findsNothing, reason: 'none in the air');
  });

  testWidgets('opens the 16-day forecast', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('16-day forecast'));
    await tester.pumpAndSettle();

    expect(find.text('16-day forecast'), findsOneWidget);
    expect(find.textContaining('less certain'), findsOneWidget);
  });

  testWidgets('switches chart between temperature, rain and wind',
      (tester) async {
    await pumpApp(tester);

    expect(find.bySemanticsLabel(RegExp('^Temperature chart')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('chart-rain')));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Rain chart: chance of rain up to 40%'),
        findsOneWidget);
    // The sample forecast has no hourly wind, like an older saved copy.
    expect(find.byKey(const ValueKey('chart-wind')), findsNothing);
  });

  testWidgets('swiping moves between saved cities', (tester) async {
    Map<String, Object?> json(Location l) => {
          'name': l.name,
          'latitude': l.latitude,
          'longitude': l.longitude,
          'admin1': l.region,
          'country': l.country,
          'is_device_position': false,
        };
    await pumpApp(
      tester,
      prefs: {
        LocationLocalDataSource.savedKey:
            jsonEncode([json(Location.london), json(paris)]),
        LocationLocalDataSource.selectedKey: jsonEncode(json(Location.london)),
      },
    );
    expect(find.bySemanticsLabel(RegExp('^City 1 of 2')), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 2000);
    await tester.pumpAndSettle();

    expect(find.text('Paris'), findsOneWidget);
    expect(weatherRepo.requests.last.latitude, paris.latitude);
    expect(find.bySemanticsLabel(RegExp('^City 2 of 2')), findsOneWidget);
  });
}

class _FakeExtendedForecastRepository implements ExtendedForecastRepository {
  @override
  Future<List<DailyForecast>> getDailyForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  }) async =>
      [
        for (var i = 0; i < 16; i++)
          DailyForecast(
            date: DateTime(2026, 12, 11 + i),
            maxTemperature: 9,
            minTemperature: 3,
            precipitationProbability: 10,
            condition: WeatherCondition.overcast,
          ),
      ];
}
