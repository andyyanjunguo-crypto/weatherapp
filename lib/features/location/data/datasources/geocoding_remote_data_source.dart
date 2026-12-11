import '../../../../core/network/api_client.dart';
import '../models/location_model.dart';

class GeocodingRemoteDataSource {
  const GeocodingRemoteDataSource(this._api);

  static const host = 'geocoding-api.open-meteo.com';
  static const path = '/v1/search';
  static const resultCount = 5;

  final ApiClient _api;

  Future<List<LocationModel>> search(String name) async {
    final uri = Uri.https(host, path, {
      'name': name,
      'count': '$resultCount',
    });
    final json = await _api.getJson(uri);

    return parseOrThrow(what: 'geocoding response', () {
      // The API omits `results` entirely when nothing matches.
      final results = json['results'] as List<dynamic>? ?? const [];
      return results
          .map((e) => LocationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }
}
