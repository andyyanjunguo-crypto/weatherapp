/// An official weather warning from a national weather service.
class WeatherAlert {
  const WeatherAlert({
    required this.id,
    required this.event,
    required this.severity,
    required this.source,
    this.headline,
    this.description,
    this.instruction,
    this.onset,
    this.expires,
  });

  final String id;

  /// What the warning is for, such as "Yellow wind warning" or "Flood Watch".
  final String event;
  final AlertSeverity severity;

  /// The weather service that issued it.
  final String source;
  final String? headline;
  final String? description;

  /// What people should do.
  final String? instruction;

  /// When the weather is expected to start and the warning ends. Absolute
  /// times (UTC).
  final DateTime? onset;
  final DateTime? expires;

  bool isExpiredAt(DateTime now) =>
      expires != null && !expires!.isAfter(now.toUtc());
}

/// The Common Alerting Protocol's severity levels, which every source uses.
enum AlertSeverity {
  unknown('Warning'),
  minor('Minor'),
  moderate('Moderate'),
  severe('Severe'),
  extreme('Extreme');

  const AlertSeverity(this.label);

  final String label;

  static AlertSeverity parse(String? value) => switch (value?.toLowerCase()) {
        'minor' => minor,
        'moderate' => moderate,
        'severe' => severe,
        'extreme' => extreme,
        _ => unknown,
      };
}
