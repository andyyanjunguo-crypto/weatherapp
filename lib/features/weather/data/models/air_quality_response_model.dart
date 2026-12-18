import '../../../../core/error/app_exception.dart';
import '../../domain/entities/air_quality.dart';

/// The Open-Meteo `/v1/air-quality` response.
class AirQualityResponseModel {
  const AirQualityResponseModel({
    required this.europeanAqi,
    required this.pm25,
    required this.pm10,
    required this.ozone,
    required this.nitrogenDioxide,
  });

  factory AirQualityResponseModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    double read(String key) => (current[key] as num).toDouble();

    final model = AirQualityResponseModel(
      europeanAqi: (current['european_aqi'] as num).round(),
      pm25: read('pm2_5'),
      pm10: read('pm10'),
      ozone: read('ozone'),
      nitrogenDioxide: read('nitrogen_dioxide'),
    );
    // Real air never measures zero for everything. The API has returned this
    // during upstream outages, and showing it as "Good" would be misleading.
    if (model.pm25 == 0 &&
        model.pm10 == 0 &&
        model.ozone == 0 &&
        model.nitrogenDioxide == 0) {
      throw const ParseException('Air quality readings are all zero');
    }
    return model;
  }

  final int europeanAqi;
  final double pm25;
  final double pm10;
  final double ozone;
  final double nitrogenDioxide;

  AirQuality toEntity() => AirQuality(
        europeanAqi: europeanAqi,
        pm25: pm25,
        pm10: pm10,
        ozone: ozone,
        nitrogenDioxide: nitrogenDioxide,
      );
}
