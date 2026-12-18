import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../../location/presentation/screens/location_search_screen.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../domain/entities/weather_condition.dart';
import '../../domain/entities/weather_forecast.dart';
import '../providers/weather_providers.dart';
import '../weather_details.dart';
import '../weather_formatters.dart';
import '../widgets/air_quality_card.dart';
import '../widgets/clothing_advice_card.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/daily_forecast_list.dart';
import '../widgets/detail_grid.dart';
import '../widgets/falling_particles.dart';
import '../widgets/hourly_forecast_card.dart';
import '../widgets/stale_forecast_banner.dart';
import '../widgets/weather_background.dart';
import 'day_detail_screen.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(selectedLocationProvider);
    final forecast = ref.watch(weatherForecastProvider);

    // While the first forecast loads, or if it fails, a neutral sky.
    final current = forecast.value?.current;
    return WeatherBackground(
      condition: current?.condition ?? WeatherCondition.unknown,
      isDay: current?.isDay ?? true,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(location.name, overflow: TextOverflow.ellipsis),
                  ),
                  if (location.isDevicePosition) ...[
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.my_location,
                      size: 16,
                      semanticLabel: 'Your location',
                    ),
                  ],
                ],
              ),
              if (location.subtitle.isNotEmpty)
                // A Builder, to read the sky's theme rather than the app's.
                Builder(
                  builder: (context) => Text(
                    location.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Cities',
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const LocationSearchScreen(),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Settings',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        body: forecast.when(
          data: (data) => RefreshIndicator(
            onRefresh: () => _refresh(ref),
            // One shared backdrop read for all of the glass panels.
            child: BackdropGroup(child: _ForecastView(forecast: data)),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              ErrorView(error: error, onRetry: () => _refresh(ref)),
        ),
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    await ref.read(selectedLocationProvider.notifier).updateDevicePosition();
    ref.invalidate(airQualityProvider);
    await ref.read(weatherForecastProvider.notifier).refresh();
  }
}

class _ForecastView extends ConsumerWidget {
  const _ForecastView({required this.forecast});

  static const _hoursShown = 24;

  /// Clothing advice looks this far ahead for rain: roughly a day out.
  static const _adviceHours = 12;

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final units = ref.watch(unitsProvider);
    final current = forecast.current;
    final today = forecast.daily.first;
    final nextHours = forecast.nextHours(_hoursShown);
    final abbreviation = forecast.timezoneAbbreviation;
    final timezoneLabel = abbreviation.isEmpty
        ? forecast.timezone
        : '$abbreviation (${forecast.timezone})';

    // Not a lazy list: there are only a few cards, and keeping them all built
    // means the hourly strip doesn't lose its scroll position.
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      // Room at the end to scroll clear of any rain or snow on the ground.
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + FallingParticles.groundClearance,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (forecast.isStale)
            StaleForecastBanner(
              updatedAt:
                  '${DateFormat.E().format(current.time)} '
                  '${formatTime(current.time, units)}',
            ),
          CurrentWeatherCard(
            current: current,
            timezoneLabel: timezoneLabel,
            today: today,
            yesterday: forecast.yesterday,
            units: units,
          ),
          if (nextHours.isNotEmpty)
            HourlyForecastCard(hours: nextHours, units: units, startsNow: true),
          ClothingAdviceCard(
            current: current,
            nextHours: nextHours.take(_adviceHours).toList(),
            units: units,
          ),
          DailyForecastList(
            days: forecast.daily,
            today: current.time,
            units: units,
            onSelected: (day) => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    DayDetailScreen(day: day, hours: forecast.hoursOf(day)),
              ),
            ),
          ),
          DetailGrid(details: currentDetails(current, today, units)),
          AirQualityCard(airQuality: ref.watch(airQualityProvider)),
        ],
      ),
    );
  }
}
