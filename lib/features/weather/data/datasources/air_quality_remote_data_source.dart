import '../../../../core/network/api_client.dart';
import '../models/air_quality_response_model.dart';

class AirQualityRemoteDataSource {
  const AirQualityRemoteDataSource(this._api);

  static const host = 'air-quality-api.open-meteo.com';
  static const path = '/v1/air-quality';

  static const currentFields = [
    'european_aqi',
    'pm2_5',
    'pm10',
    'ozone',
    'nitrogen_dioxide',
  ];

  final ApiClient _api;

  Future<AirQualityResponseModel> getCurrent({
    required double latitude,
    required double longitude,
  }) async {
    final json = await _api.getJson(
      Uri.https(host, path, {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'current': currentFields.join(','),
        // The default mixes in a European model that has been seen returning
        // all zeros. The global model covers everywhere.
        'domains': 'cams_global',
      }),
    );
    return parseOrThrow(
      what: 'air quality response',
      () => AirQualityResponseModel.fromJson(json),
    );
  }
}
