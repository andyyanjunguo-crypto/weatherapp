import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/storage_providers.dart';
import '../../data/datasources/notification_platform_data_source.dart';
import '../../data/datasources/notification_settings_local_data_source.dart';
import '../../data/repositories/notification_delivery_repository_impl.dart';
import '../../data/repositories/notification_settings_repository_impl.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/repositories/notification_delivery_repository.dart';
import '../../domain/repositories/notification_settings_repository.dart';

// --- Dependency wiring (this file is the feature's composition root) -------

final notificationSettingsRepositoryProvider =
    Provider<NotificationSettingsRepository>(
  (ref) => NotificationSettingsRepositoryImpl(
    NotificationSettingsLocalDataSource(ref.watch(sharedPreferencesProvider)),
  ),
);

final notificationDeliveryRepositoryProvider =
    Provider<NotificationDeliveryRepository>(
  (ref) => NotificationDeliveryRepositoryImpl(NotificationPlatformDataSource()),
);

// --- State ------------------------------------------------------------------

final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesNotifier, NotificationPreferences>(
  NotificationPreferencesNotifier.new,
);

class NotificationPreferencesNotifier
    extends Notifier<NotificationPreferences> {
  @override
  NotificationPreferences build() =>
      ref.watch(notificationSettingsRepositoryProvider).getPreferences();

  /// Asks for permission when a notification is turned on, then saves and
  /// turns background checks on or off to match. Returns false, changing
  /// nothing, if permission was refused. Throws an `AppException` if the
  /// choice could not be saved.
  Future<bool> set(NotificationPreferences preferences) async {
    if (preferences == state) return true;
    final delivery = ref.read(notificationDeliveryRepositoryProvider);
    final turningOn = (preferences.dailySummary && !state.dailySummary) ||
        (preferences.rainAlerts && !state.rainAlerts);
    if (turningOn && !await delivery.requestPermission()) return false;

    await ref
        .read(notificationSettingsRepositoryProvider)
        .savePreferences(preferences);
    if (!ref.mounted) return true;
    state = preferences;
    await delivery.setBackgroundChecks(enabled: preferences.anyEnabled);
    return true;
  }
}
