import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../settings/domain/entities/unit_preferences.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/weather_forecast.dart';
import '../weather_details.dart';
import '../weather_formatters.dart';
import '../widgets/animated_weather_icon.dart';
import '../widgets/detail_grid.dart';
import '../widgets/falling_particles.dart';
import '../widgets/hourly_chart_card.dart';
import '../widgets/hourly_forecast_card.dart';
import '../widgets/weather_background.dart';

/// Everything known about one day of the forecast.
class DayDetailScreen extends ConsumerWidget {
  const DayDetailScreen({super.key, required this.day, required this.hours});

  final DailyForecast day;
  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final units = ref.watch(unitsProvider);

    return WeatherBackground(
      condition: day.condition,
      isDay: true,
      child: Scaffold(
        appBar: AppBar(title: Text(DateFormat('EEEE d MMMM').format(day.date))),
        body: BackdropGroup(
          child: ListView(
            // Room at the end to scroll clear of any rain or snow on the ground.
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + FallingParticles.groundClearance,
            ),
            children: [
              _DayHeader(day: day, units: units),
              const SizedBox(height: 16),
              if (hours.isNotEmpty) ...[
                HourlyForecastCard(hours: hours, units: units),
                const SizedBox(height: 16),
                HourlyChartCard(hours: hours, units: units),
                const SizedBox(height: 16),
              ],
              DetailGrid(details: dayDetails(day, units)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Drawn straight on the sky. A widget of its own, so that it reads the sky's
/// theme rather than the app's.
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.units});

  final DailyForecast day;
  final UnitPreferences units;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        AnimatedWeatherIcon(condition: day.condition, isDay: true, size: 64),
        const SizedBox(height: 8),
        Text(
          day.condition.description,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            shadows: skyTextShadows,
          ),
        ),
        Text(
          'High ${formatTemperature(day.maxTemperature, units)}  ·  '
          'Low ${formatTemperature(day.minTemperature, units)}',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(shadows: skyTextShadows),
        ),
      ],
    );
  }
}
