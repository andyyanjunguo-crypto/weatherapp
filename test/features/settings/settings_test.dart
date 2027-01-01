import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/storage/storage_providers.dart';
import 'package:weather_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:weather_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:weather_app/features/settings/domain/entities/timezone_option.dart';
import 'package:weather_app/features/settings/domain/entities/unit_preferences.dart';
import 'package:weather_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:weather_app/features/settings/domain/usecases/save_timezone.dart';
import 'package:weather_app/features/settings/presentation/providers/settings_providers.dart';

class _FailingSettingsRepository implements SettingsRepository {
  @override
  String getTimezone() => TimezoneOption.defaultId;

  @override
  Future<void> saveTimezone(String timezoneId) =>
      Future.error(const StorageException('disk full'));

  @override
  UnitPreferences getUnits() => const UnitPreferences();

  @override
  Future<void> saveUnits(UnitPreferences units) =>
      Future.error(const StorageException('disk full'));
}

void main() {
  const key = SettingsLocalDataSource.timezoneKey;

  Future<SharedPreferences> prefsWith(Map<String, Object> values) {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  group('TimezoneOption', () {
    test('defaults to the location\'s local time', () {
      expect(TimezoneOption.defaultId, 'auto');
      expect(TimezoneOption.supported.first.id, 'auto');
    });

    test('has no duplicate IDs', () {
      final ids = TimezoneOption.supported.map((o) => o.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });
  });

  group('SettingsRepositoryImpl', () {
    test('returns auto when nothing is saved', () async {
      final repo = SettingsRepositoryImpl(
        SettingsLocalDataSource(await prefsWith({})),
      );
      expect(repo.getTimezone(), 'auto');
    });

    test('returns the saved timezone', () async {
      final repo = SettingsRepositoryImpl(
        SettingsLocalDataSource(await prefsWith({key: 'Asia/Tokyo'})),
      );
      expect(repo.getTimezone(), 'Asia/Tokyo');
    });

    test('persists a new timezone to shared preferences', () async {
      final prefs = await prefsWith({});
      await SettingsRepositoryImpl(SettingsLocalDataSource(prefs))
          .saveTimezone('UTC');

      expect(prefs.getString(key), 'UTC');
    });
  });

  group('SaveTimezone', () {
    test('rejects timezones the app does not offer', () async {
      final repo = SettingsRepositoryImpl(
        SettingsLocalDataSource(await prefsWith({})),
      );
      expect(() => SaveTimezone(repo)('Mars/Olympus'), throwsArgumentError);
    });
  });

  group('timezoneProvider', () {
    Future<ProviderContainer> containerWith(
      Map<String, Object> values, {
      SettingsRepository? repository,
    }) async {
      final prefs = await prefsWith(values);
      return ProviderContainer.test(overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        if (repository != null)
          settingsRepositoryProvider.overrideWithValue(repository),
      ]);
    }

    test('starts with the persisted value', () async {
      final container = await containerWith({key: 'Europe/Paris'});
      expect(container.read(timezoneProvider), 'Europe/Paris');
    });

    test('defaults to auto', () async {
      final container = await containerWith({});
      expect(container.read(timezoneProvider), 'auto');
    });

    test('setTimezone updates state and survives a restart', () async {
      final container = await containerWith({});
      await container.read(timezoneProvider.notifier).setTimezone('UTC');
      expect(container.read(timezoneProvider), 'UTC');

      // A fresh container reading the same storage = an app restart.
      final restarted = ProviderContainer.test(overrides: [
        sharedPreferencesProvider
            .overrideWithValue(await SharedPreferences.getInstance()),
      ]);
      expect(restarted.read(timezoneProvider), 'UTC');
    });

    test('keeps the old value when saving fails', () async {
      final container = await containerWith(
        {},
        repository: _FailingSettingsRepository(),
      );

      await expectLater(
        container.read(timezoneProvider.notifier).setTimezone('UTC'),
        throwsA(isA<StorageException>()),
      );
      expect(container.read(timezoneProvider), 'auto');
    });
  });

  group('unitsProvider', () {
    Future<ProviderContainer> container({SettingsRepository? repository}) async =>
        ProviderContainer.test(overrides: [
          sharedPreferencesProvider
              .overrideWithValue(await SharedPreferences.getInstance()),
          if (repository != null)
            settingsRepositoryProvider.overrideWithValue(repository),
        ]);

    const imperial = UnitPreferences(
      temperature: TemperatureUnit.fahrenheit,
      windSpeed: WindSpeedUnit.milesPerHour,
      timeFormat: TimeFormat.twelveHour,
      precipitation: PrecipitationUnit.inches,
      pressure: PressureUnit.inchesOfMercury,
    );

    test('defaults to metric and 24-hour time', () async {
      SharedPreferences.setMockInitialValues({});
      expect((await container()).read(unitsProvider), const UnitPreferences());
    });

    test('changes survive a restart', () async {
      SharedPreferences.setMockInitialValues({});
      await (await container()).read(unitsProvider.notifier).setUnits(imperial);
      expect((await container()).read(unitsProvider), imperial);
    });

    test('ignores an unknown saved value', () async {
      SharedPreferences.setMockInitialValues(
        {SettingsLocalDataSource.temperatureUnitKey: 'kelvin'},
      );
      expect((await container()).read(unitsProvider), const UnitPreferences());
    });

    test('keeps the old value when saving fails', () async {
      SharedPreferences.setMockInitialValues({});
      final c = await container(repository: _FailingSettingsRepository());
      await expectLater(
        c.read(unitsProvider.notifier).setUnits(imperial),
        throwsA(isA<StorageException>()),
      );
      expect(c.read(unitsProvider), const UnitPreferences());
    });
  });
}
