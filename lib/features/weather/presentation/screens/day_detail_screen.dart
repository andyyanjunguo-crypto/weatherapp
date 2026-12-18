import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/weather_forecast.dart';
import '../weather_details.dart';
import '../weather_formatters.dart';
import '../widgets/detail_grid.dart';
import '../widgets/hourly_forecast_card.dart';

/// Everything known about one day of the forecast.
class DayDetailScreen extends ConsumerWidget {
  const DayDetailScreen({super.key, required this.day, required this.hours});

  final DailyForecast day;
  final List<HourlyForecast> hours;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final units = ref.watch(unitsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(DateFormat('EEEE d MMMM').format(day.date))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Icon(iconFor(day.condition), size: 56),
          const SizedBox(height: 8),
          Text(
            day.condition.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          Text(
            'High ${formatTemperature(day.maxTemperature, units)}  ·  '
            'Low ${formatTemperature(day.minTemperature, units)}',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          if (hours.isNotEmpty) ...[
            HourlyForecastCard(hours: hours, units: units),
            const SizedBox(height: 16),
          ],
          DetailGrid(details: dayDetails(day, units)),
        ],
      ),
    );
  }
}
