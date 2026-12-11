/// An IANA timezone the user can choose for displaying forecast times.
class TimezoneOption {
  const TimezoneOption(this.id, this.label);

  /// Value sent to Open-Meteo's `timezone` parameter (e.g. `Europe/London`).
  final String id;

  /// Human-readable name.
  final String label;

  static const defaultId = 'Europe/London';

  /// Open-Meteo resolves `auto` to the forecast location's own timezone.
  static const autoId = 'auto';

  static const supported = <TimezoneOption>[
    TimezoneOption(defaultId, 'UK time (London)'),
    TimezoneOption(autoId, "Location's local time"),
    TimezoneOption('UTC', 'UTC'),
    TimezoneOption('Europe/Dublin', 'Dublin'),
    TimezoneOption('Europe/Paris', 'Paris'),
    TimezoneOption('Europe/Berlin', 'Berlin'),
    TimezoneOption('Europe/Madrid', 'Madrid'),
    TimezoneOption('Europe/Athens', 'Athens'),
    TimezoneOption('Asia/Dubai', 'Dubai'),
    TimezoneOption('Asia/Kolkata', 'India'),
    TimezoneOption('Asia/Singapore', 'Singapore'),
    TimezoneOption('Asia/Shanghai', 'China'),
    TimezoneOption('Asia/Tokyo', 'Tokyo'),
    TimezoneOption('Australia/Sydney', 'Sydney'),
    TimezoneOption('Pacific/Auckland', 'Auckland'),
    TimezoneOption('America/Sao_Paulo', 'São Paulo'),
    TimezoneOption('America/New_York', 'New York'),
    TimezoneOption('America/Chicago', 'Chicago'),
    TimezoneOption('America/Denver', 'Denver'),
    TimezoneOption('America/Los_Angeles', 'Los Angeles'),
  ];

  static bool isSupported(String id) => supported.any((o) => o.id == id);
}
