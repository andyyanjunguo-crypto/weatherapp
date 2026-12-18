import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/storage/storage_providers.dart';
import 'package:weather_app/features/location/data/datasources/location_local_data_source.dart';
import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/location/presentation/providers/location_providers.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeDeviceLocationRepository device;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    device = FakeDeviceLocationRepository();
  });

  /// A new container reads the same storage, like an app restart.
  Future<ProviderContainer> launch() async => ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider
              .overrideWithValue(await SharedPreferences.getInstance()),
          deviceLocationRepositoryProvider.overrideWithValue(device),
        ],
      );

  group('selectedLocationProvider', () {
    test('defaults to London, without using the device position', () async {
      final c = await launch();
      expect(c.read(selectedLocationProvider), Location.london);
      await pumpEventQueue();
      expect(device.calls, isEmpty);
    });

    test('remembers the selected city after a restart', () async {
      final c = await launch();
      await c.read(selectedLocationProvider.notifier).select(paris);
      expect(c.read(selectedLocationProvider), paris);

      expect((await launch()).read(selectedLocationProvider), paris);
    });

    test('falls back to London when the saved data is unreadable', () async {
      for (final raw in ['nope', '[]', '{"name": 1}']) {
        SharedPreferences.setMockInitialValues(
          {LocationLocalDataSource.selectedKey: raw},
        );
        expect((await launch()).read(selectedLocationProvider), Location.london);
      }
    });

    test('follows the device after a restart, without prompting', () async {
      await (await launch())
          .read(selectedLocationProvider.notifier)
          .selectDevicePosition();
      expect(device.calls, [true]);

      device.location = const Location(
        name: 'York',
        latitude: 53.96,
        longitude: -1.08,
        isDevicePosition: true,
      );
      final restarted = await launch();
      expect(restarted.read(selectedLocationProvider), leeds);
      await pumpEventQueue();
      expect(restarted.read(selectedLocationProvider).name, 'York');
      expect(device.calls, [true, false]);
    });

    test('keeps the last known position when updating fails', () async {
      final c = await launch();
      final notifier = c.read(selectedLocationProvider.notifier);
      await notifier.selectDevicePosition();

      device.error = const DeviceLocationException(
        'timeout',
        DeviceLocationFailure.unavailable,
      );
      await notifier.updateDevicePosition();
      expect(c.read(selectedLocationProvider), leeds);
    });

    test('a late position never replaces a city picked meanwhile', () async {
      final c = await launch();
      final notifier = c.read(selectedLocationProvider.notifier);
      await notifier.selectDevicePosition();

      device.location = const Location(
        name: 'York',
        latitude: 53.96,
        longitude: -1.08,
        isDevicePosition: true,
      );
      final update = notifier.updateDevicePosition();
      await notifier.select(paris);
      await update;
      expect(c.read(selectedLocationProvider), paris);
    });

    test('keeps the current location when finding the device fails', () async {
      device.error = const DeviceLocationException(
        'denied',
        DeviceLocationFailure.permissionDenied,
      );
      final c = await launch();
      await expectLater(
        c.read(selectedLocationProvider.notifier).selectDevicePosition(),
        throwsA(isA<DeviceLocationException>()),
      );
      expect(c.read(selectedLocationProvider), Location.london);
    });
  });

  group('savedLocationsProvider', () {
    test('adds each city once, removes it, and survives a restart', () async {
      final c = await launch();
      final notifier = c.read(savedLocationsProvider.notifier);
      expect(c.read(savedLocationsProvider), isEmpty);

      await notifier.add(paris);
      await notifier.add(Location.london);
      await notifier.add(paris);
      expect(c.read(savedLocationsProvider), [paris, Location.london]);
      expect(
        (await launch()).read(savedLocationsProvider),
        [paris, Location.london],
      );

      await notifier.remove(paris);
      expect(c.read(savedLocationsProvider), [Location.london]);
      expect((await launch()).read(savedLocationsProvider), [Location.london]);
    });
  });
}
