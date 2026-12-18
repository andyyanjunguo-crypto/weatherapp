import 'package:material_ui/material_ui.dart';

import '../../../settings/domain/entities/unit_preferences.dart';
import '../../domain/entities/weather_forecast.dart';
import '../weather_formatters.dart';

/// A sideways-scrolling strip with one column per hour.
class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({
    super.key,
    required this.hours,
    required this.units,
    this.startsNow = false,
  });

  final List<HourlyForecast> hours;
  final UnitPreferences units;

  /// Labels the first hour "Now".
  final bool startsNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Hourly forecast', style: theme.textTheme.titleMedium),
          ),
          SingleChildScrollView(
            key: const Key('hourly-strip'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Row(
              children: [
                for (final (i, hour) in hours.indexed)
                  _HourColumn(
                    hour: hour,
                    units: units,
                    label: startsNow && i == 0
                        ? 'Now'
                        : formatHour(hour.time, units),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HourColumn extends StatelessWidget {
  const _HourColumn({
    required this.hour,
    required this.units,
    required this.label,
  });

  final HourlyForecast hour;
  final UnitPreferences units;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final probability = hour.precipitationProbability;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 60),
        child: Column(
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Icon(
              iconFor(hour.condition, isDay: hour.isDay),
              semanticLabel: hour.condition.description,
            ),
            const SizedBox(height: 8),
            Text(
              formatTemperature(hour.temperature, units),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              probability == null ? '' : '$probability%',
              semanticsLabel: probability == null
                  ? null
                  : '$probability% chance of rain or snow',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
          ],
        ),
      ),
    );
  }
}
