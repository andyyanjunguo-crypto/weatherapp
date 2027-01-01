import '../../domain/entities/weather_alert.dart';

DateTime? _time(Object? value) =>
    value is String && value.isNotEmpty ? DateTime.parse(value).toUtc() : null;

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

/// `api.weather.gov/alerts/active` (GeoJSON).
List<WeatherAlert> parseNwsAlerts(Map<String, dynamic> json) => [
      for (final feature
          in (json['features'] as List<dynamic>).cast<Map<String, dynamic>>())
        if (feature['properties'] case final Map<String, dynamic> p)
          WeatherAlert(
            id: p['id'] as String,
            event: p['event'] as String,
            severity: AlertSeverity.parse(p['severity'] as String?),
            source: _text(p['senderName']) ?? 'National Weather Service',
            headline: _text(p['headline']),
            description: _text(p['description']),
            instruction: _text(p['instruction']),
            onset: _time(p['onset']) ?? _time(p['effective']),
            expires: _time(p['ends']) ?? _time(p['expires']),
          ),
    ];

/// `api.brightsky.dev/alerts`: Deutscher Wetterdienst warnings, in English
/// and German. Returns null when the place is outside Germany.
List<WeatherAlert>? parseBrightSkyAlerts(Map<String, dynamic> json) {
  if (json['location'] == null) return null;
  return [
    for (final a
        in (json['alerts'] as List<dynamic>).cast<Map<String, dynamic>>())
      WeatherAlert(
        id: 'dwd-${a['alert_id'] ?? a['id']}',
        event: _text(a['event_en']) ?? a['event_de'] as String,
        severity: AlertSeverity.parse(a['severity'] as String?),
        source: 'Deutscher Wetterdienst',
        headline: _text(a['headline_en']) ?? _text(a['headline_de']),
        description: _text(a['description_en']) ?? _text(a['description_de']),
        instruction: _text(a['instruction_en']) ?? _text(a['instruction_de']),
        onset: _time(a['onset']) ?? _time(a['effective']),
        expires: _time(a['expires']),
      ),
  ];
}

/// A MeteoAlarm country feed. Keeps only warnings whose drawn area contains
/// the place.
List<WeatherAlert> parseMeteoAlarmAlerts(
  Map<String, dynamic> json, {
  required double latitude,
  required double longitude,
}) {
  final alerts = <WeatherAlert>[];
  for (final warning
      in (json['warnings'] as List<dynamic>).cast<Map<String, dynamic>>()) {
    final alert = warning['alert'] as Map<String, dynamic>;
    if (alert['status'] != 'Actual' || alert['msgType'] == 'Cancel') continue;
    final infos =
        (alert['info'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
    if (infos.isEmpty) continue;
    // Feeds repeat each warning in several languages.
    final info = infos.firstWhere(
      (i) => (i['language'] as String? ?? '').startsWith('en'),
      orElse: () => infos.first,
    );
    final areas =
        (info['area'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();
    final applies = areas.any(
      (area) => (area['polygon'] as List<dynamic>? ?? const [])
          .cast<String>()
          .any((p) => polygonContains(p, latitude, longitude)),
    );
    if (!applies) continue;
    alerts.add(
      WeatherAlert(
        id: alert['identifier'] as String,
        event: info['event'] as String,
        severity: AlertSeverity.parse(info['severity'] as String?),
        source: _text(info['senderName']) ?? 'MeteoAlarm',
        headline: _text(info['headline']),
        description: _text(info['description']),
        instruction: _text(info['instruction']),
        onset: _time(info['onset']) ?? _time(info['effective']),
        expires: _time(info['expires']),
      ),
    );
  }
  return alerts;
}

/// Whether a CAP polygon ("lat,lon lat,lon …") contains the point, by ray
/// casting. Polygons are small enough to treat as flat.
bool polygonContains(String polygon, double latitude, double longitude) {
  final points = [
    for (final pair in polygon.trim().split(RegExp(r'\s+')))
      if (pair.split(',') case [final lat, final lon])
        (double.parse(lat), double.parse(lon)),
  ];
  if (points.length < 3) return false;
  var inside = false;
  for (var i = 0, j = points.length - 1; i < points.length; j = i++) {
    final (yi, xi) = points[i];
    final (yj, xj) = points[j];
    if ((yi > latitude) != (yj > latitude) &&
        longitude < (xj - xi) * (latitude - yi) / (yj - yi) + xi) {
      inside = !inside;
    }
  }
  return inside;
}
