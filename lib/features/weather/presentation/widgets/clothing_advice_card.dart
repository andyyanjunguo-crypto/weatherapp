import 'package:material_ui/material_ui.dart';

import '../../../settings/domain/entities/unit_preferences.dart';
import '../../domain/entities/weather_forecast.dart';
import '../weather_formatters.dart';

/// Practical "what to wear" advice derived from the current conditions
/// and any rain or snow on the way.
class ClothingAdviceCard extends StatelessWidget {
  const ClothingAdviceCard({
    super.key,
    required this.current,
    this.nextHours = const [],
    this.units = const UnitPreferences(),
  });

  final CurrentWeather current;

  /// The hours the advice should cover, starting with the current one.
  final List<HourlyForecast> nextHours;
  final UnitPreferences units;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final advice = clothingAdvice(current, nextHours, units);

    return Card(
      elevation: 0,
      color: colors.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(advice.icon, color: colors.onPrimaryContainer),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What to wear', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(advice.summary, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What to wear, plus the icon that illustrates it.
typedef ClothingAdvice = ({IconData icon, String summary});

/// How likely rain has to be before it is worth mentioning.
const _likelyPercent = 50;

ClothingAdvice clothingAdvice(
  CurrentWeather current, [
  List<HourlyForecast> nextHours = const [],
  UnitPreferences units = const UnitPreferences(),
]) {
  final wet = current.precipitation > 0 || current.condition.isWet;
  final laterWet = wet
      ? null
      : nextHours
          .where(
            (h) =>
                h.time.isAfter(current.time) &&
                (h.precipitationProbability ?? 0) >= _likelyPercent,
          )
          .firstOrNull;

  final base = switch (current.apparentTemperature) {
    >= 28 => 'It\'s hot — light, breathable clothing like a t-shirt and shorts',
    >= 20 => 'Mild — a light shirt or t-shirt with long trousers',
    >= 12 => 'Cool — a long-sleeve top plus a light jacket',
    >= 5 => 'Cold — a warm sweater, jeans and a coat',
    _ => 'Freezing — bundle up in a heavy winter coat, scarf and gloves',
  };

  final extra = [
    if (current.condition.isSnowy)
      'Wear waterproof boots for the snow'
    else if (wet)
      'Bring an umbrella or a waterproof layer'
    else if (laterWet != null)
      laterWet.condition.isSnowy
          ? 'Snow is likely around ${formatHour(laterWet.time, units)}, so '
              'wear waterproof boots'
          : 'Rain is likely around ${formatHour(laterWet.time, units)}, so '
              'take an umbrella',
    if (!wet && current.windSpeed >= 30)
      'It\'s windy, so a windproof layer helps',
  ];

  return (
    icon: wet || laterWet != null
        ? Icons.umbrella_outlined
        : Icons.checkroom_outlined,
    summary: '${[base, ...extra].join('. ')}.',
  );
}
