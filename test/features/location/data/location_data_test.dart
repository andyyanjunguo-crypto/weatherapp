import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/network/api_client.dart';
import 'package:weather_app/features/location/data/datasources/geocoding_remote_data_source.dart';
import 'package:weather_app/features/location/data/repositories/location_repository_impl.dart';
import 'package:weather_app/features/location/domain/entities/location.dart';

import '../../../helpers/fixtures.dart';

void main() {
  late List<Uri> requested;

  GeocodingRemoteDataSource dataSourceReturning(Object body, {int status = 200}) {
    requested = [];
    return GeocodingRemoteDataSource(
      ApiClient(MockClient((request) async {
        requested.add(request.url);
        return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
      })),
    );
  }

  test('requests the geocoding endpoint with name and count=5', () async {
    await dataSourceReturning(geocodingJson()).search('São Paulo');

    final uri = requested.single;
    expect(uri.host, 'geocoding-api.open-meteo.com');
    expect(uri.path, '/v1/search');
    expect(uri.queryParameters, {'name': 'São Paulo', 'count': '5'});
  });

  test('maps results to Location entities', () async {
    final repo = LocationRepositoryImpl(dataSourceReturning(geocodingJson()));
    final results = await repo.search('London');

    expect(results, const [
      Location(
        name: 'London',
        latitude: 51.50853,
        longitude: -0.12574,
        region: 'England',
        country: 'United Kingdom',
      ),
      Location(
        name: 'London',
        latitude: 42.98339,
        longitude: -81.23304,
        region: 'Ontario',
        country: 'Canada',
      ),
    ]);
    expect(results.last.subtitle, 'Ontario, Canada');
  });

  test('returns an empty list when the API omits results', () async {
    final results = await dataSourceReturning({'generationtime_ms': 0.1})
        .search('Xyzzyville');
    expect(results, isEmpty);
  });

  test('tolerates missing optional fields', () async {
    final results = await dataSourceReturning({
      'results': [
        {'name': 'Nowhere', 'latitude': 1, 'longitude': 2},
      ],
    }).search('Nowhere');

    expect(results.single.admin1, isNull);
    expect(results.single.toEntity().subtitle, '');
  });

  test('throws ParseException for malformed results', () async {
    await expectLater(
      dataSourceReturning({
        'results': [
          {'name': 'Broken', 'latitude': 'north'},
        ],
      }).search('Broken'),
      throwsA(isA<ParseException>()),
    );
  });
}
