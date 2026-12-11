import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/location/domain/usecases/search_locations.dart';

import '../../../helpers/fakes.dart';

void main() {
  late FakeLocationRepository repo;
  late SearchLocations searchLocations;

  setUp(() {
    repo = FakeLocationRepository(results: [paris]);
    searchLocations = SearchLocations(repo);
  });

  test('returns nothing and skips the repository below 3 characters', () async {
    expect(await searchLocations(''), isEmpty);
    expect(await searchLocations('Pa'), isEmpty);
    expect(await searchLocations('  Pa  '), isEmpty);
    expect(repo.queries, isEmpty);
  });

  test('searches with the trimmed query from 3 characters', () async {
    expect(await searchLocations('  Par '), [paris]);
    expect(repo.queries, ['Par']);
  });

  test('isSearchable applies the minimum length to the trimmed query', () {
    expect(SearchLocations.isSearchable('ab'), isFalse);
    expect(SearchLocations.isSearchable(' ab '), isFalse);
    expect(SearchLocations.isSearchable('abc'), isTrue);
  });
}
