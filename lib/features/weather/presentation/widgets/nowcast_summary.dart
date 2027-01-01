import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../settings/domain/entities/unit_preferences.dart';
import '../../domain/entities/weather_forecast.dart';
import '../nowcast_text.dart';
import '../weather_formatters.dart';

/// What the next couple of hours hold, with a small bar for each 15 minutes.
class NowcastSummary extends StatelessWidget {
  const NowcastSummary({
    super.key,
    required this.forecast,
    required this.units,
  });

  final WeatherForecast forecast;
  final UnitPreferences units;

  @override
  Widget build(BuildContext context) {
    final text = describeUpcomingPrecipitation(forecast, units);
    if (text == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final steps = forecast.isStale ? const [] : forecast.nowcast.steps;
    final wettest = steps.fold<double>(
      0,
      (most, s) => math.max(most, s.precipitation),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(text, style: theme.textTheme.bodyLarge),
        if (wettest > 0) ...[
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: SizedBox(
              height: 36,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final step in steps)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: FractionallySizedBox(
                          heightFactor: math.max(
                            0.06,
                            step.precipitation / math.max(wettest, 1),
                          ),
                          alignment: Alignment.bottomCenter,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFF4FC3F7),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Now', style: theme.textTheme.bodySmall),
              Text(
                formatTime(steps.last.time, units),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
