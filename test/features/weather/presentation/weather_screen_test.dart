import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/app.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/storage/storage_providers.dart';
import 'package:weather_app/features/location/presentation/providers/location_providers.dart';
import 'package:weather_app/features/weather/presentation/providers/weather_providers.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeWeatherRepository weatherRepo;
  late FakeLocationRepository locationRepo;

  Future<void> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          weatherRepositoryProvider.overrideWithValue(weatherRepo),
          locationRepositoryProvider.overrideWithValue(locationRepo),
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
  });

  testWidgets('shows current weather and the 7-day forecast', (tester) async {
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
    expect(find.text('7-day forecast'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Sat'), findsOneWidget);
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

    await tester.tap(find.byTooltip('Search city'));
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
  });

  testWidgets('changing the timezone in Settings refetches the forecast',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paris'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(weatherRepo.requests.last.timezone, 'Europe/Paris');
    expect(find.textContaining('Europe/Paris'), findsOneWidget);
  });
}
