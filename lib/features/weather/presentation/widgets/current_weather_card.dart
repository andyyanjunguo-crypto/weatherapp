import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../settings/domain/entities/unit_preferences.dart';
import '../../domain/entities/weather_forecast.dart';
import '../weather_formatters.dart';
import 'animated_weather_icon.dart';
import 'weather_background.dart';

class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.current,
    required this.timezoneLabel,
    this.today,
    this.yesterday,
    this.units = const UnitPreferences(),
  });

  final CurrentWeather current;
  final String timezoneLabel;
  final DailyForecast? today;
  final DailyForecast? yesterday;
  final UnitPreferences units;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = this.today;
    final yesterday = this.yesterday;

    // Straight on the sky, with no card: the headline of the screen.
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedWeatherIcon(
                condition: current.condition,
                isDay: current.isDay,
              ),
              const SizedBox(width: 16),
              Text(
                formatTemperature(current.temperature, units),
                key: const Key('current-temperature'),
                style: theme.textTheme.displayLarge?.copyWith(
                  color: colors.onSurface,
                  shadows: skyTextShadows,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            current.condition.description,
            style: theme.textTheme.titleLarge?.copyWith(
              color: colors.onSurface,
              shadows: skyTextShadows,
            ),
          ),
          Text(
            'Feels like '
            '${formatTemperature(current.apparentTemperature, units)}',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurface,
              shadows: skyTextShadows,
            ),
          ),
          if (today != null) ...[
            const SizedBox(height: 8),
            Text(
              'High ${formatTemperature(today.maxTemperature, units)}  ·  '
              'Low ${formatTemperature(today.minTemperature, units)}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: colors.onSurface,
                shadows: skyTextShadows,
              ),
            ),
            if (yesterday != null)
              Text(
                compareWithYesterday(
                  today: today.maxTemperature,
                  yesterday: yesterday.maxTemperature,
                  units: units,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface,
                  shadows: skyTextShadows,
                ),
              ),
          ],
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
                value:
                    '${formatWindSpeed(current.windSpeed, units)} '
                    '${compassDirection(current.windDirection)}',
                // The arrow points the way the wind is blowing *to*.
                iconRotation: (current.windDirection + 180) * math.pi / 180,
                rotatedIcon: Icons.navigation,
              ),
              _Stat(
                icon: Icons.umbrella_outlined,
                label: 'Precip.',
                value: formatPrecipitation(current.precipitation, units),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Updated ${formatTime(current.time, units)} $timezoneLabel',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurface,
              shadows: skyTextShadows,
            ),
          ),
        ],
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
    final color = theme.colorScheme.onSurface;
    return Column(
      children: [
        if (rotatedIcon != null)
          Transform.rotate(
            angle: iconRotation,
            child: Icon(rotatedIcon, color: color, shadows: skyTextShadows),
          )
        else
          Icon(icon, color: color, shadows: skyTextShadows),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: color,
            shadows: skyTextShadows,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            shadows: skyTextShadows,
          ),
        ),
      ],
    );
  }
}
