import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../data/datasources/alerts_remote_data_source.dart';
import '../../data/repositories/alerts_repository_impl.dart';
import '../../domain/entities/weather_alerts.dart';
import '../../domain/repositories/alerts_repository.dart';
import '../../domain/usecases/get_weather_alerts.dart';

// --- Dependency wiring (this file is the feature's composition root) -------

final alertsRemoteDataSourceProvider = Provider<AlertsRemoteDataSource>(
  (ref) => AlertsRemoteDataSource(ref.watch(apiClientProvider)),
);

final alertsRepositoryProvider = Provider<AlertsRepository>(
  (ref) => AlertsRepositoryImpl(ref.watch(alertsRemoteDataSourceProvider)),
);

final getWeatherAlertsProvider = Provider<GetWeatherAlerts>(
  (ref) => GetWeatherAlerts(ref.watch(alertsRepositoryProvider)),
);

// --- State ------------------------------------------------------------------

/// Warnings for the selected location. Separate from the forecast, so a
/// failure here never hides the weather.
final weatherAlertsProvider = FutureProvider<WeatherAlerts>((ref) {
  final location = ref.watch(selectedLocationProvider);
  return ref.watch(getWeatherAlertsProvider)(
    latitude: location.latitude,
    longitude: location.longitude,
  );
});
