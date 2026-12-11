import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/datasources/geocoding_remote_data_source.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../domain/entities/location.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/usecases/search_locations.dart';

// --- Dependency wiring (this file is the feature's composition root) -------

final geocodingRemoteDataSourceProvider = Provider<GeocodingRemoteDataSource>(
  (ref) => GeocodingRemoteDataSource(ref.watch(apiClientProvider)),
);

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => LocationRepositoryImpl(ref.watch(geocodingRemoteDataSourceProvider)),
);

final searchLocationsProvider = Provider<SearchLocations>(
  (ref) => SearchLocations(ref.watch(locationRepositoryProvider)),
);

/// How long the user must stop typing before a search is sent.
final searchDebounceProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 400),
);

// --- State ------------------------------------------------------------------

/// The location whose weather is shown. Other features watch this.
final selectedLocationProvider =
    NotifierProvider<SelectedLocationNotifier, Location>(
  SelectedLocationNotifier.new,
);

class SelectedLocationNotifier extends Notifier<Location> {
  @override
  Location build() => Location.london;

  void select(Location location) => state = location;
}

/// Results for the search screen. Disposed when the screen closes.
final locationSearchProvider = NotifierProvider.autoDispose<
    LocationSearchNotifier, AsyncValue<List<Location>>>(
  LocationSearchNotifier.new,
);

class LocationSearchNotifier extends Notifier<AsyncValue<List<Location>>> {
  Timer? _debounce;

  /// Incremented for every new query, so a slow response for an old query
  /// can never overwrite results for a newer one.
  int _generation = 0;

  @override
  AsyncValue<List<Location>> build() {
    ref.onDispose(() => _debounce?.cancel());
    return const AsyncData([]);
  }

  void onQueryChanged(String query) {
    _debounce?.cancel();
    final generation = ++_generation;

    if (!SearchLocations.isSearchable(query)) {
      state = const AsyncData([]);
      return;
    }

    _debounce = Timer(
      ref.read(searchDebounceProvider),
      () => _search(query, generation),
    );
  }

  Future<void> _search(String query, int generation) async {
    state = const AsyncLoading();
    final result =
        await AsyncValue.guard(() => ref.read(searchLocationsProvider)(query));
    if (!ref.mounted || generation != _generation) return;
    state = result;
  }
}
