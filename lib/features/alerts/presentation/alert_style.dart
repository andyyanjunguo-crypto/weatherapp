import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/wall_clock.dart';
import '../../settings/domain/entities/unit_preferences.dart';
import '../../weather/presentation/weather_formatters.dart';
import '../domain/entities/weather_alert.dart';

/// Warning colours, as weather services use them: yellow, orange and red.
Color alertColor(AlertSeverity severity) => switch (severity) {
      AlertSeverity.unknown || AlertSeverity.minor => const Color(0xFFFDD835),
      AlertSeverity.moderate => const Color(0xFFFFB300),
      AlertSeverity.severe => const Color(0xFFFB8C00),
      AlertSeverity.extreme => const Color(0xFFE53935),
    };

/// "Wed 15:00 – Thu 09:00", in the place's time.
String? alertPeriod(
  WeatherAlert alert,
  Duration? utcOffset,
  UnitPreferences units,
) {
  String at(DateTime time) {
    final local = wallClock(time, utcOffset);
    return '${DateFormat.E().format(local)} ${formatTime(local, units)}';
  }

  return switch ((alert.onset, alert.expires)) {
    (final onset?, final expires?) => '${at(onset)} – ${at(expires)}',
    (final onset?, null) => 'From ${at(onset)}',
    (null, final expires?) => 'Until ${at(expires)}',
    (null, null) => null,
  };
}
