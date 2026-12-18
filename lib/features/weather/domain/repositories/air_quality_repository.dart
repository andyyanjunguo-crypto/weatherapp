import '../entities/air_quality.dart';

abstract interface class AirQualityRepository {
  /// Throws an `AppException` on failure.
  Future<AirQuality> getCurrent({
    required double latitude,
    required double longitude,
  });
}
