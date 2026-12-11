import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/storage/storage_providers.dart';
import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/location/presentation/providers/location_providers.dart';
import 'package:weather_app/features/settings/presentation/providers/settings_providers.dart';
import 'package:weather_app/features/weather/presentation/providers/weather_providers.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeWeatherRepository repo;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    repo = FakeWeatherRepository();
    container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        weatherRepositoryProvider.overrideWithValue(repo),
      ],
      retry: (_, _) => null,
    );
  });

  test('loads London in UK time by default', () async {
    final forecast = await container.read(weatherForecastProvider.future);

    expect(repo.requests.single, (
      latitude: Location.london.latitude,
      longitude: Location.london.longitude,
      timezone: 'Europe/London',
    ));
    expect(forecast.timezone, 'Europe/London');
  });

  test('refetches when the selected location changes', () async {
    container.listen(weatherForecastProvider, (_, _) {});
    await container.read(weatherForecastProvider.future);

    container.read(selectedLocationProvider.notifier).select(paris);
    await container.read(weatherForecastProvider.future);

    expect(repo.requests, hasLength(2));
    expect(repo.requests.last.latitude, paris.latitude);
    expect(repo.requests.last.longitude, paris.longitude);
  });

  test('refetches in the new timezone when the setting changes', () async {
    container.listen(weatherForecastProvider, (_, _) {});
    await container.read(weatherForecastProvider.future);

    await container
        .read(timezoneProvider.notifier)
        .setTimezone('America/New_York');
    final forecast = await container.read(weatherForecastProvider.future);

    expect(repo.requests.last.timezone, 'America/New_York');
    expect(forecast.timezone, 'America/New_York');
  });

  test('exposes repository failures as AsyncError', () async {
    repo.error = const NetworkException('offline');
    container.listen(weatherForecastProvider, (_, _) {});

    await expectLater(
      container.read(weatherForecastProvider.future),
      throwsA(isA<NetworkException>()),
    );
    expect(
      container.read(weatherForecastProvider),
      isA<AsyncError<Object?>>()
          .having((s) => s.error, 'error', isA<NetworkException>()),
    );
  });

  test('refresh recovers after a failure', () async {
    repo.error = const NetworkException('offline');
    container.listen(weatherForecastProvider, (_, _) {});
    await expectLater(
      container.read(weatherForecastProvider.future),
      throwsA(isA<NetworkException>()),
    );

    repo.error = null;
    await container.read(weatherForecastProvider.notifier).refresh();

    expect(container.read(weatherForecastProvider).hasValue, isTrue);
    expect(repo.requests, hasLength(2));
  });
}
