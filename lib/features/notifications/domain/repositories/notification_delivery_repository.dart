/// The device's notification system and background scheduler.
abstract interface class NotificationDeliveryRepository {
  /// Asks the user, if needed. True if notifications may be shown.
  Future<bool> requestPermission();

  /// Best effort: never throws.
  Future<void> show({required int id, required String title, required String body});

  /// Turns the periodic background forecast check on or off. Best effort:
  /// never throws.
  Future<void> setBackgroundChecks({required bool enabled});
}
