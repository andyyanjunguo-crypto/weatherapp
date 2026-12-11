import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../../location/presentation/screens/location_search_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../domain/entities/weather_forecast.dart';
import '../providers/weather_providers.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/daily_forecast_list.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(selectedLocationProvider);
    final forecast = ref.watch(weatherForecastProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(location.name),
            if (location.subtitle.isNotEmpty)
              Text(
                location.subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search city',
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
          onRefresh: () => ref.read(weatherForecastProvider.notifier).refresh(),
          child: _ForecastView(forecast: data),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.read(weatherForecastProvider.notifier).refresh(),
        ),
      ),
    );
  }
}

class _ForecastView extends StatelessWidget {
  const _ForecastView({required this.forecast});

  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    final abbreviation = forecast.timezoneAbbreviation;
    final timezoneLabel = abbreviation.isEmpty
        ? forecast.timezone
        : '$abbreviation (${forecast.timezone})';

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        CurrentWeatherCard(
          current: forecast.current,
          timezoneLabel: timezoneLabel,
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            '${forecast.daily.length}-day forecast',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        DailyForecastList(
          days: forecast.daily,
          today: forecast.current.time,
        ),
      ],
    );
  }
}
