import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/data/models/pollen_response_model.dart';
import 'package:weather_app/features/weather/domain/entities/pollen.dart';

void main() {
  test('each group has its own bands', () {
    expect(PollenType.grass.levelFor(0.5), PollenLevel.none);
    expect(PollenType.grass.levelFor(3), PollenLevel.low);
    expect(PollenType.grass.levelFor(25), PollenLevel.high);
    expect(PollenType.birch.levelFor(25), PollenLevel.moderate);
    expect(PollenType.ragweed.levelFor(600), PollenLevel.veryHigh);
  });

  test('the overall level is the highest of any type', () {
    const pollen = Pollen({PollenType.birch: 20, PollenType.grass: 30});
    expect(pollen.overallLevel, PollenLevel.high);
    expect(const Pollen({}).overallLevel, PollenLevel.none);
  });

  test('types without a value are left out, so outside Europe it is empty', () {
    final model = PollenResponseModel.fromJson({
      'current': {
        'alder_pollen': null,
        'birch_pollen': 12.0,
        'grass_pollen': null,
        'mugwort_pollen': null,
        'olive_pollen': null,
        'ragweed_pollen': null,
      },
    });
    expect(model.counts, {PollenType.birch: 12.0});
    expect(
      PollenResponseModel.fromJson({'current': <String, dynamic>{}})
          .toEntity()
          .isAvailable,
      isFalse,
    );
  });
}
