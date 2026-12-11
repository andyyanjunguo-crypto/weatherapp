import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/storage_providers.dart';
import '../../data/datasources/settings_local_data_source.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/get_timezone.dart';
import '../../domain/usecases/save_timezone.dart';

// --- Dependency wiring (this file is the feature's composition root) -------

final settingsLocalDataSourceProvider = Provider<SettingsLocalDataSource>(
  (ref) => SettingsLocalDataSource(ref.watch(sharedPreferencesProvider)),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(ref.watch(settingsLocalDataSourceProvider)),
);

final getTimezoneProvider = Provider<GetTimezone>(
  (ref) => GetTimezone(ref.watch(settingsRepositoryProvider)),
);

final saveTimezoneProvider = Provider<SaveTimezone>(
  (ref) => SaveTimezone(ref.watch(settingsRepositoryProvider)),
);

// --- State ------------------------------------------------------------------

/// The timezone forecasts are requested in. Other features watch this.
final timezoneProvider = NotifierProvider<TimezoneNotifier, String>(
  TimezoneNotifier.new,
);

class TimezoneNotifier extends Notifier<String> {
  @override
  String build() => ref.watch(getTimezoneProvider)();

  /// Persists first, then updates state, so the UI never shows a value that
  /// was not saved. Throws an `AppException` on failure.
  Future<void> setTimezone(String timezoneId) async {
    if (timezoneId == state) return;
    await ref.read(saveTimezoneProvider)(timezoneId);
    if (ref.mounted) state = timezoneId;
  }
}
