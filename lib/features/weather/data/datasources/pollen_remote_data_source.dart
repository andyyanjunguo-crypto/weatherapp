import '../../../../core/network/api_client.dart';
import '../models/pollen_response_model.dart';

class PollenRemoteDataSource {
  const PollenRemoteDataSource(this._api);

  static const host = 'air-quality-api.open-meteo.com';
  static const path = '/v1/air-quality';

  final ApiClient _api;

  Future<PollenResponseModel> getCurrent({
    required double latitude,
    required double longitude,
  }) async {
    final json = await _api.getJson(
      Uri.https(host, path, {
        'latitude': '$latitude',
        'longitude': '$longitude',
        'current': PollenResponseModel.fields.values.join(','),
        // Only the European model has pollen. Elsewhere it returns nulls.
        'domains': 'cams_europe',
      }),
    );
    return parseOrThrow(
      what: 'pollen response',
      () => PollenResponseModel.fromJson(json),
    );
  }
}
