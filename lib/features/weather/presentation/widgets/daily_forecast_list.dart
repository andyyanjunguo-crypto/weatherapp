import 'package:material_ui/material_ui.dart';

import '../../domain/entities/weather_forecast.dart';
import '../weather_formatters.dart';

class DailyForecastList extends StatelessWidget {
  const DailyForecastList({
    super.key,
    required this.days,
    required this.today,
  });

  final List<DailyForecast> days;

  /// "Now" in the forecast timezone, used to label the first row "Today".
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        children: [
          for (final (i, day) in days.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            _DayRow(day: day, label: dayLabel(day.date, today: today)),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.label});

  final DailyForecast day;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final probability = day.precipitationProbability;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(label, style: theme.textTheme.titleMedium),
          ),
          Icon(iconFor(day.condition)),
          const SizedBox(width: 8),
          SizedBox(
            width: 48,
            child: Text(
              probability == null ? '' : '$probability%',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.primary),
            ),
          ),
          Expanded(
            child: Text(
              day.condition.description,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Text(
            formatTemperature(day.maxTemperature),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 36,
            child: Text(
              formatTemperature(day.minTemperature),
              textAlign: TextAlign.end,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
