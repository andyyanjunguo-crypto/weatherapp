import '../entities/location.dart';
import '../repositories/device_location_repository.dart';

class GetDeviceLocation {
  const GetDeviceLocation(this._repository);

  final DeviceLocationRepository _repository;

  Future<Location> call({bool askPermission = true}) =>
      _repository.getCurrent(askPermission: askPermission);
}
