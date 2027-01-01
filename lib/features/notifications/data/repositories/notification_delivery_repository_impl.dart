import '../../domain/repositories/notification_delivery_repository.dart';
import '../datasources/notification_platform_data_source.dart';

class NotificationDeliveryRepositoryImpl
    implements NotificationDeliveryRepository {
  const NotificationDeliveryRepositoryImpl(this._platform);

  final NotificationPlatformDataSource _platform;

  @override
  Future<bool> requestPermission() => _platform.requestPermission();

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) =>
      _platform.show(id: id, title: title, body: body);

  @override
  Future<void> setBackgroundChecks({required bool enabled}) =>
      _platform.setBackgroundChecks(enabled: enabled);
}
