import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../weather/presentation/widgets/glass_panel.dart';
import '../../domain/entities/weather_alert.dart';
import '../alert_style.dart';
import '../providers/alerts_providers.dart';
import '../screens/alerts_screen.dart';

/// The most severe warning in force, if any. Shows nothing otherwise, or if
/// warnings could not be loaded.
class AlertsBanner extends ConsumerWidget {
  const AlertsBanner({super.key, this.utcOffset});

  final Duration? utcOffset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(weatherAlertsProvider).value?.alerts ?? const [];
    if (alerts.isEmpty) return const SizedBox.shrink();
    final units = ref.watch(unitsProvider);
    final theme = Theme.of(context);
    final first = alerts.first;
    final period = alertPeriod(first, utcOffset, units);

    return GlassPanel(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AlertsScreen(alerts: alerts, utcOffset: utcOffset),
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: alertColor(first.severity)),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: alertColor(first.severity),
                        semanticLabel: '${first.severity.label} warning',
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(first.event, style: theme.textTheme.titleMedium),
                            if (period != null)
                              Text(period, style: theme.textTheme.bodySmall),
                            if (alerts.length > 1)
                              Text(
                                _more(alerts),
                                style: theme.textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _more(List<WeatherAlert> alerts) {
    final others = alerts.length - 1;
    return others == 1 ? 'and 1 more warning' : 'and $others more warnings';
  }
}
