import '../../domain/entities/pollen.dart';

/// Pollen fields of the Open-Meteo `/v1/air-quality` response.
class PollenResponseModel {
  const PollenResponseModel(this.counts);

  /// API field name for each type.
  static const fields = {
    PollenType.alder: 'alder_pollen',
    PollenType.birch: 'birch_pollen',
    PollenType.olive: 'olive_pollen',
    PollenType.grass: 'grass_pollen',
    PollenType.mugwort: 'mugwort_pollen',
    PollenType.ragweed: 'ragweed_pollen',
  };

  /// Types the API had no value for are left out: outside Europe, all of them.
  factory PollenResponseModel.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return PollenResponseModel({
      for (final MapEntry(key: type, value: field) in fields.entries)
        if (current[field] case final num count) type: count.toDouble(),
    });
  }

  final Map<PollenType, double> counts;

  Pollen toEntity() => Pollen(counts);
}
