import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/weather_condition.dart';
import '../providers/weather_providers.dart';
import '../widgets/daily_forecast_list.dart';
import '../widgets/falling_particles.dart';
import '../widgets/weather_background.dart';
import 'day_detail_screen.dart';

/// The longest forecast available: 16 days.
class ExtendedForecastScreen extends ConsumerWidget {
  const ExtendedForecastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final days = ref.watch(extendedForecastProvider);
    final forecast = ref.watch(weatherForecastProvider).value;
    final units = ref.watch(unitsProvider);
    final location = ref.watch(selectedLocationProvider);
    final current = forecast?.current;

    return WeatherBackground(
      condition: current?.condition ?? WeatherCondition.unknown,
      isDay: current?.isDay ?? true,
      child: Scaffold(
        appBar: AppBar(title: Text(location.name)),
        body: days.when(
          data: (days) => BackdropGroup(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                16 + FallingParticles.groundClearance,
              ),
              children: [
                DailyForecastList(
                  days: days,
                  today: current?.time ?? days.first.date,
                  units: units,
                  onSelected: (day) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => DayDetailScreen(
                        day: day,
                        // Hourly detail only exists for the first week.
                        hours: forecast?.hoursOf(day) ?? const [],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (context) => Text(
                    'Forecasts more than a week ahead are less certain.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          shadows: skyTextShadows,
                        ),
                  ),
                ),
              ],
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ErrorView(
            error: error,
            onRetry: () => ref.invalidate(extendedForecastProvider),
          ),
        ),
      ),
    );
  }
}
