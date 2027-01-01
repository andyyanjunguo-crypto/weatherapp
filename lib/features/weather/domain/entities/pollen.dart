/// Current pollen counts, in grains per cubic metre of air.
///
/// Open-Meteo only models pollen for Europe, so elsewhere [counts] is empty.
class Pollen {
  const Pollen(this.counts);

  final Map<PollenType, double> counts;

  bool get isAvailable => counts.isNotEmpty;

  /// The highest level of any type, or [PollenLevel.none].
  PollenLevel get overallLevel => counts.entries
      .map((e) => e.key.levelFor(e.value))
      .fold(PollenLevel.none, (a, b) => a.index >= b.index ? a : b);
}

enum PollenType {
  alder('Alder', PollenGroup.tree),
  birch('Birch', PollenGroup.tree),
  olive('Olive', PollenGroup.tree),
  grass('Grass', PollenGroup.grass),
  mugwort('Mugwort', PollenGroup.weed),
  ragweed('Ragweed', PollenGroup.weed);

  const PollenType(this.label, this.group);

  final String label;
  final PollenGroup group;

  PollenLevel levelFor(double grainsPerCubicMetre) {
    final (low, moderate, high, veryHigh) = group.thresholds;
    final count = grainsPerCubicMetre;
    if (count < low) return PollenLevel.none;
    if (count < moderate) return PollenLevel.low;
    if (count < high) return PollenLevel.moderate;
    if (count < veryHigh) return PollenLevel.high;
    return PollenLevel.veryHigh;
  }
}

/// Each group irritates at different counts. The bands follow the US
/// National Allergy Bureau's scale.
enum PollenGroup {
  tree((1, 15, 90, 1500)),
  grass((1, 5, 20, 200)),
  weed((1, 10, 50, 500));

  const PollenGroup(this.thresholds);

  /// Lowest count for low, moderate, high and very high.
  final (double, double, double, double) thresholds;
}

enum PollenLevel {
  none('None'),
  low('Low'),
  moderate('Moderate'),
  high('High'),
  veryHigh('Very high');

  const PollenLevel(this.description);

  final String description;
}
