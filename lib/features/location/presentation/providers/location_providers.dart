import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/network_providers.dart';
import '../../../../core/storage/storage_providers.dart';
import '../../data/datasources/device_location_data_source.dart';
import '../../data/datasources/geocoding_remote_data_source.dart';
import '../../data/datasources/location_local_data_source.dart';
import '../../data/repositories/device_location_repository_impl.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../data/repositories/saved_locations_repository_impl.dart';
import '../../domain/entities/location.dart';
import '../../domain/repositories/device_location_repository.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/repositories/saved_locations_repository.dart';
import '../../domain/usecases/add_saved_location.dart';
import '../../domain/usecases/get_device_location.dart';
import '../../domain/usecases/get_saved_locations.dart';
import '../../domain/usecases/get_selected_location.dart';
import '../../domain/usecases/remove_saved_location.dart';
import '../../domain/usecases/reorder_saved_locations.dart';
import '../../domain/usecases/save_selected_location.dart';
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

final locationLocalDataSourceProvider = Provider<LocationLocalDataSource>(
  (ref) => LocationLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

final savedLocationsRepositoryProvider = Provider<SavedLocationsRepository>(
  (ref) => SavedLocationsRepositoryImpl(
    ref.watch(locationLocalDataSourceProvider),
  ),
);

final deviceLocationRepositoryProvider = Provider<DeviceLocationRepository>(
  (ref) => const DeviceLocationRepositoryImpl(DeviceLocationDataSource()),
);

final getSelectedLocationProvider = Provider<GetSelectedLocation>(
  (ref) => GetSelectedLocation(ref.watch(savedLocationsRepositoryProvider)),
);

final saveSelectedLocationProvider = Provider<SaveSelectedLocation>(
  (ref) => SaveSelectedLocation(ref.watch(savedLocationsRepositoryProvider)),
);

final getSavedLocationsProvider = Provider<GetSavedLocations>(
  (ref) => GetSavedLocations(ref.watch(savedLocationsRepositoryProvider)),
);

final addSavedLocationProvider = Provider<AddSavedLocation>(
  (ref) => AddSavedLocation(ref.watch(savedLocationsRepositoryProvider)),
);

final removeSavedLocationProvider = Provider<RemoveSavedLocation>(
  (ref) => RemoveSavedLocation(ref.watch(savedLocationsRepositoryProvider)),
);

final reorderSavedLocationsProvider = Provider<ReorderSavedLocations>(
  (ref) => ReorderSavedLocations(ref.watch(savedLocationsRepositoryProvider)),
);

final getDeviceLocationProvider = Provider<GetDeviceLocation>(
  (ref) => GetDeviceLocation(ref.watch(deviceLocationRepositoryProvider)),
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
  Location build() {
    final location = ref.watch(getSelectedLocationProvider)();
    // Show the last known position right away, then catch up with the device.
    if (location.isDevicePosition) Future.microtask(updateDevicePosition);
    return location;
  }

  /// Shows [location] immediately, then remembers it for the next launch.
  /// Throws an `AppException` if it could not be remembered.
  Future<void> select(Location location) async {
    state = location;
    await ref.read(saveSelectedLocationProvider)(location);
  }

  /// Finds the device, asking for permission if needed, and follows it from
  /// now on. Throws an `AppException` on failure.
  Future<void> selectDevicePosition() async {
    final location = await ref.read(getDeviceLocationProvider)();
    if (ref.mounted) await select(location);
  }

  /// If the device's position is being shown, updates it. On failure the last
  /// known position stays.
  Future<void> updateDevicePosition() async {
    if (!ref.mounted || !state.isDevicePosition) return;
    try {
      final location =
          await ref.read(getDeviceLocationProvider)(askPermission: false);
      // The user may have picked a city in the meantime.
      if (!ref.mounted || !state.isDevicePosition) return;
      final moved = location.latitude != state.latitude ||
          location.longitude != state.longitude;
      if (moved) await select(location);
    } on AppException {
      // Nothing to do: the last known position is still shown.
    }
  }
}

/// The user's cities, in the order they were added or arranged.
final savedLocationsProvider =
    NotifierProvider<SavedLocationsNotifier, List<Location>>(
  SavedLocationsNotifier.new,
);

class SavedLocationsNotifier extends Notifier<List<Location>> {
  @override
  List<Location> build() => ref.watch(getSavedLocationsProvider)();

  /// Throws an `AppException` on failure.
  Future<void> add(Location location) async {
    final updated = await ref.read(addSavedLocationProvider)(location);
    if (ref.mounted) state = updated;
  }

  /// Throws an `AppException` on failure.
  Future<void> remove(Location location) async {
    final updated = await ref.read(removeSavedLocationProvider)(location);
    if (ref.mounted) state = updated;
  }

  /// Moves the city at [from] to [to]. Shows the new order straight away,
  /// and puts the old one back if it could not be saved. Throws an
  /// `AppException` on failure.
  Future<void> reorder({required int from, required int to}) async {
    final previous = state;
    final moved = [...previous];
    moved.insert(to, moved.removeAt(from));
    state = moved;
    try {
      final updated =
          await ref.read(reorderSavedLocationsProvider)(from: from, to: to);
      if (ref.mounted) state = updated;
    } on Exception {
      if (ref.mounted) state = previous;
      rethrow;
    }
  }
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
