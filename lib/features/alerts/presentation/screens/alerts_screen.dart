import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/weather_alert.dart';
import '../alert_style.dart';

/// Every warning in force, in full.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key, required this.alerts, this.utcOffset});

  final List<WeatherAlert> alerts;
  final Duration? utcOffset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final units = ref.watch(unitsProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Weather warnings')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: alerts.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, i) {
          final alert = alerts[i];
          final period = alertPeriod(alert, utcOffset, units);
          return Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(height: 6, color: alertColor(alert.severity)),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Text(alert.event, style: theme.textTheme.titleLarge),
                      Text(
                        [alert.severity.label, ?period].join(' · '),
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (alert.headline case final headline?)
                        Text(headline, style: theme.textTheme.titleSmall),
                      if (alert.description case final description?)
                        Text(description, style: theme.textTheme.bodyMedium),
                      if (alert.instruction case final instruction?) ...[
                        Text('What to do', style: theme.textTheme.titleSmall),
                        Text(instruction, style: theme.textTheme.bodyMedium),
                      ],
                      Text(
                        'Issued by ${alert.source}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
