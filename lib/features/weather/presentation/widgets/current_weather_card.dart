import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/weather_forecast.dart';
import '../weather_formatters.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.current,
    required this.timezoneLabel,
  });

  final CurrentWeather current;
  final String timezoneLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  iconFor(current.condition, isDay: current.isDay),
                  size: 64,
                  color: colors.onPrimaryContainer,
                ),
                const SizedBox(width: 16),
                Text(
                  formatTemperature(current.temperature),
                  key: const Key('current-temperature'),
                  style: theme.textTheme.displayLarge
                      ?.copyWith(color: colors.onPrimaryContainer),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              current.condition.description,
              style: theme.textTheme.titleLarge
                  ?.copyWith(color: colors.onPrimaryContainer),
            ),
            Text(
              'Feels like ${formatTemperature(current.apparentTemperature)}',
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: colors.onPrimaryContainer),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Stat(
                  icon: Icons.water_drop_outlined,
                  label: 'Humidity',
                  value: '${current.relativeHumidity}%',
                ),
                _Stat(
                  icon: Icons.air,
                  label: 'Wind',
                  value: '${current.windSpeed.round()} km/h '
                      '${compassDirection(current.windDirection)}',
                  // The arrow points the way the wind is blowing *to*.
                  iconRotation: (current.windDirection + 180) * math.pi / 180,
                  rotatedIcon: Icons.navigation,
                ),
                _Stat(
                  icon: Icons.umbrella_outlined,
                  label: 'Precip.',
                  value: '${current.precipitation.toStringAsFixed(1)} mm',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Updated ${formatTime(current.time)} $timezoneLabel',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: colors.onPrimaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    this.rotatedIcon,
    this.iconRotation = 0,
  });

  final IconData icon;
  final IconData? rotatedIcon;
  final double iconRotation;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Column(
      children: [
        if (rotatedIcon != null)
          Transform.rotate(
            angle: iconRotation,
            child: Icon(rotatedIcon, color: color),
          )
        else
          Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(value,
            style: theme.textTheme.titleSmall?.copyWith(color: color)),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
  }
}
