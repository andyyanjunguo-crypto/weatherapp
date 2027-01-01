/// What the home-screen widget shows, already worded and in the user's
/// units.
class HomeWidgetContent {
  const HomeWidgetContent({
    required this.location,
    required this.temperature,
    required this.condition,
    required this.highLow,
    required this.updated,
    required this.symbol,
  });

  final String location;

  /// "8°".
  final String temperature;

  /// "Light rain".
  final String condition;

  /// "H 9° · L 3°".
  final String highLow;

  /// "Updated 14:45".
  final String updated;

  /// An emoji for the condition, which every widget system can draw.
  final String symbol;
}
