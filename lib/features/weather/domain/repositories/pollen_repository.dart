import '../entities/pollen.dart';

abstract interface class PollenRepository {
  /// Throws an `AppException` on failure. Outside the area pollen is modelled
  /// for, returns a [Pollen] that is not available.
  Future<Pollen> getCurrent({
    required double latitude,
    required double longitude,
  });
}
