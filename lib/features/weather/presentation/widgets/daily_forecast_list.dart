import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../settings/domain/entities/unit_preferences.dart';
import '../../domain/entities/weather_forecast.dart';
import '../weather_formatters.dart';

class DailyForecastList extends StatelessWidget {
  const DailyForecastList({
    super.key,
    required this.days,
    required this.today,
    required this.onSelected,
    this.units = const UnitPreferences(),
  });

  final List<DailyForecast> days;

  /// "Now" in the forecast timezone, used to label the first row "Today".
  final DateTime today;
  final ValueChanged<DailyForecast> onSelected;
  final UnitPreferences units;

  @override
  Widget build(BuildContext context) {
    final lowest = days.map((d) => d.minTemperature).reduce(math.min);
    final highest = days.map((d) => d.maxTemperature).reduce(math.max);

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Inside the card, because the weather gradient behind it is too
          // colourful to keep text readable in both themes.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '${days.length}-day forecast',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final (i, day) in days.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            _DayRow(
              day: day,
              label: dayLabel(day.date, today: today),
              units: units,
              lowest: lowest,
              highest: highest,
              onTap: () => onSelected(day),
            ),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.label,
    required this.units,
    required this.lowest,
    required this.highest,
    required this.onTap,
  });

  final DailyForecast day;
  final String label;
  final UnitPreferences units;

  /// The week's extremes, which are the two ends of the temperature bar.
  final double lowest;
  final double highest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final probability = day.precipitationProbability;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Text(label, style: theme.textTheme.titleMedium),
            ),
            Icon(
              iconFor(day.condition),
              semanticLabel: day.condition.description,
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 40,
              child: Text(
                probability == null ? '' : '$probability%',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.primary),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                formatTemperature(day.minTemperature, units),
                textAlign: TextAlign.end,
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _TemperatureBar(
                start: _position(day.minTemperature),
                end: _position(day.maxTemperature),
              ),
            ),
            SizedBox(
              width: 44,
              child: Text(
                formatTemperature(day.maxTemperature, units),
                textAlign: TextAlign.end,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _position(double temperature) => highest == lowest
      ? 0
      : (temperature - lowest) / (highest - lowest);
}

/// Shows where a day's range falls within the whole week's range.
class _TemperatureBar extends StatelessWidget {
  const _TemperatureBar({required this.start, required this.end});

  /// Fractions of the bar's width, 0–1.
  final double start;
  final double end;

  static const _height = 6.0;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_height / 2);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // Never narrower than a dot.
        final barWidth =
            math.min(width, math.max(_height, (end - start) * width));
        return Container(
          height: _height,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outlineVariant,
            borderRadius: radius,
          ),
          alignment: Alignment.centerLeft,
          child: Container(
            width: barWidth,
            height: _height,
            margin: EdgeInsets.only(
              left: math.min(start * width, width - barWidth),
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4FC3F7), Color(0xFFFFA726)],
              ),
              borderRadius: radius,
            ),
          ),
        );
      },
    );
  }
}
