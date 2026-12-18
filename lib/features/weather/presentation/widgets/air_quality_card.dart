import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/air_quality.dart';

class AirQualityCard extends StatelessWidget {
  const AirQualityCard({super.key, required this.airQuality});

  final AsyncValue<AirQuality> airQuality;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Air quality', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            airQuality.when(
              data: _AirQualityDetails.new,
              loading: () => Text('Loading…', style: theme.textTheme.bodyMedium),
              error: (_, _) => Text(
                'Not available right now.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AirQualityDetails extends StatelessWidget {
  const _AirQualityDetails(this.airQuality);

  final AirQuality airQuality;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aqi = airQuality.europeanAqi;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${airQuality.level.description} · $aqi',
          style: theme.textTheme.titleLarge,
        ),
        Text(
          'European index. Lower is better.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: (aqi / 100).clamp(0, 1).toDouble(),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: _colorFor(airQuality.level),
            backgroundColor: theme.colorScheme.surfaceContainerLow,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            for (final (label, value) in [
              ('PM2.5', airQuality.pm25),
              ('PM10', airQuality.pm10),
              ('Ozone', airQuality.ozone),
              ('NO₂', airQuality.nitrogenDioxide),
            ])
              Text(
                '$label ${value.round()} μg/m³',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ],
    );
  }

  static Color _colorFor(AirQualityLevel level) => switch (level) {
        AirQualityLevel.good => const Color(0xFF26A69A),
        AirQualityLevel.fair => const Color(0xFF66BB6A),
        AirQualityLevel.moderate => const Color(0xFFFFB300),
        AirQualityLevel.poor => const Color(0xFFEF5350),
        AirQualityLevel.veryPoor => const Color(0xFFAD1457),
        AirQualityLevel.extremelyPoor => const Color(0xFF7B1FA2),
      };
}
