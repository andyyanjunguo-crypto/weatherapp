import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/datasources/weather_remote_data_source.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/entities/weather_forecast.dart';
import '../../domain/repositories/weather_repository.dart';
import '../../domain/usecases/get_weather_forecast.dart';

// --- Dependency wiring (this file is the feature's composition root) -------

final weatherRemoteDataSourceProvider = Provider<WeatherRemoteDataSource>(
  (ref) => WeatherRemoteDataSource(ref.watch(apiClientProvider)),
);

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepositoryImpl(ref.watch(weatherRemoteDataSourceProvider)),
);

final getWeatherForecastProvider = Provider<GetWeatherForecast>(
  (ref) => GetWeatherForecast(ref.watch(weatherRepositoryProvider)),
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
