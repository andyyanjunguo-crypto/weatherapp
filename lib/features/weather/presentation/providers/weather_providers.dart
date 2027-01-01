import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../../core/storage/storage_providers.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/datasources/air_quality_remote_data_source.dart';
import '../../data/datasources/pollen_remote_data_source.dart';
import '../../data/datasources/weather_local_data_source.dart';
import '../../data/datasources/weather_remote_data_source.dart';
import '../../data/repositories/air_quality_repository_impl.dart';
import '../../data/repositories/extended_forecast_repository_impl.dart';
import '../../data/repositories/pollen_repository_impl.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/entities/air_quality.dart';
import '../../domain/entities/pollen.dart';
import '../../domain/entities/weather_forecast.dart';
import '../../domain/repositories/air_quality_repository.dart';
import '../../domain/repositories/extended_forecast_repository.dart';
import '../../domain/repositories/pollen_repository.dart';
import '../../domain/repositories/weather_repository.dart';
import '../../domain/usecases/get_air_quality.dart';
import '../../domain/usecases/get_extended_forecast.dart';
import '../../domain/usecases/get_pollen.dart';
import '../../domain/usecases/get_weather_forecast.dart';

// --- Dependency wiring (this file is the feature's composition root) -------

final weatherRemoteDataSourceProvider = Provider<WeatherRemoteDataSource>(
  (ref) => WeatherRemoteDataSource(ref.watch(apiClientProvider)),
);

final weatherLocalDataSourceProvider = Provider<WeatherLocalDataSource>(
  (ref) => WeatherLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepositoryImpl(
    ref.watch(weatherRemoteDataSourceProvider),
    ref.watch(weatherLocalDataSourceProvider),
  ),
);

final getWeatherForecastProvider = Provider<GetWeatherForecast>(
  (ref) => GetWeatherForecast(ref.watch(weatherRepositoryProvider)),
);

final extendedForecastRepositoryProvider =
    Provider<ExtendedForecastRepository>(
  (ref) =>
      ExtendedForecastRepositoryImpl(ref.watch(weatherRemoteDataSourceProvider)),
);

final getExtendedForecastProvider = Provider<GetExtendedForecast>(
  (ref) => GetExtendedForecast(ref.watch(extendedForecastRepositoryProvider)),
);

final airQualityRemoteDataSourceProvider = Provider<AirQualityRemoteDataSource>(
  (ref) => AirQualityRemoteDataSource(ref.watch(apiClientProvider)),
);

final airQualityRepositoryProvider = Provider<AirQualityRepository>(
  (ref) =>
      AirQualityRepositoryImpl(ref.watch(airQualityRemoteDataSourceProvider)),
);

final getAirQualityProvider = Provider<GetAirQuality>(
  (ref) => GetAirQuality(ref.watch(airQualityRepositoryProvider)),
);

final pollenRemoteDataSourceProvider = Provider<PollenRemoteDataSource>(
  (ref) => PollenRemoteDataSource(ref.watch(apiClientProvider)),
);

final pollenRepositoryProvider = Provider<PollenRepository>(
  (ref) => PollenRepositoryImpl(ref.watch(pollenRemoteDataSourceProvider)),
);

final getPollenProvider = Provider<GetPollen>(
  (ref) => GetPollen(ref.watch(pollenRepositoryProvider)),
);

// --- State ------------------------------------------------------------------

/// Forecast for the selected location, in the selected timezone. Refetches
/// automatically when either changes.
final weatherForecastProvider =
    AsyncNotifierProvider<WeatherForecastNotifier, WeatherForecast>(
  WeatherForecastNotifier.new,
);

class WeatherForecastNotifier extends AsyncNotifier<WeatherForecast> {
  @override
  Future<WeatherForecast> build() {
    final location = ref.watch(selectedLocationProvider);
    final timezone = ref.watch(timezoneProvider);
    return ref.watch(getWeatherForecastProvider)(
      latitude: location.latitude,
      longitude: location.longitude,
      timezone: timezone,
    );
  }

  /// Refetches, keeping the previous forecast on screen while loading.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Exception {
      // The error is exposed through `state`; nothing to do here.
    }
  }
}

/// Air quality for the selected location. Separate from the forecast, so a
/// failure here never hides the weather.
final airQualityProvider =
    AsyncNotifierProvider<AirQualityNotifier, AirQuality>(
  AirQualityNotifier.new,
);

class AirQualityNotifier extends AsyncNotifier<AirQuality> {
  @override
  Future<AirQuality> build() {
    final location = ref.watch(selectedLocationProvider);
    return ref.watch(getAirQualityProvider)(
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }
}

/// The 16-day forecast for the selected location. Loaded only while its
/// screen is open.
final extendedForecastProvider =
    FutureProvider.autoDispose<List<DailyForecast>>((ref) {
  final location = ref.watch(selectedLocationProvider);
  final timezone = ref.watch(timezoneProvider);
  return ref.watch(getExtendedForecastProvider)(
    latitude: location.latitude,
    longitude: location.longitude,
    timezone: timezone,
  );
});

/// Pollen for the selected location. Separate, like air quality, so a failure
/// here never hides the weather.
final pollenProvider = FutureProvider<Pollen>((ref) {
  final location = ref.watch(selectedLocationProvider);
  return ref.watch(getPollenProvider)(
    latitude: location.latitude,
    longitude: location.longitude,
  );
});
