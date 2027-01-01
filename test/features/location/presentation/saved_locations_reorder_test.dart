import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/storage/storage_providers.dart';
import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/location/presentation/providers/location_providers.dart';

import '../../../helpers/fakes.dart';

void main() {
  const rome = Location(name: 'Rome', latitude: 41.9, longitude: 12.5);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ProviderContainer> launch() async => ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider
              .overrideWithValue(await SharedPreferences.getInstance()),
        ],
      );

  test('a new order is saved and survives a restart', () async {
    final c = await launch();
    final saved = c.read(savedLocationsProvider.notifier);
    await saved.add(paris);
    await saved.add(Location.london);
    await saved.add(rome);

    await saved.reorder(from: 2, to: 0);
    expect(c.read(savedLocationsProvider), [rome, paris, Location.london]);

    await saved.reorder(from: 0, to: 2);
    expect(c.read(savedLocationsProvider), [paris, Location.london, rome]);

    expect(
      (await launch()).read(savedLocationsProvider),
      [paris, Location.london, rome],
    );
  });

  test('rejects an index outside the list', () async {
    final c = await launch();
    await c.read(savedLocationsProvider.notifier).add(paris);
    expect(
      () => c.read(reorderSavedLocationsProvider)(from: 0, to: 3),
      throwsRangeError,
    );
  });
}
