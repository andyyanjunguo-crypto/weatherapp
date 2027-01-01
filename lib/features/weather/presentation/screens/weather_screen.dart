import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/error_view.dart';
import '../../../alerts/presentation/providers/alerts_providers.dart';
import '../../../home_widget/presentation/home_widget_content_builder.dart';
import '../../../home_widget/presentation/providers/home_widget_providers.dart';
import '../../../alerts/presentation/widgets/alerts_banner.dart';
import '../../../location/domain/entities/location.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../../location/presentation/screens/location_search_screen.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../radar/presentation/widgets/radar_card.dart';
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
import '../widgets/glass_panel.dart';
import '../widgets/hourly_chart_card.dart';
import '../widgets/hourly_forecast_card.dart';
import '../widgets/nowcast_summary.dart';
import '../widgets/pollen_card.dart';
import '../widgets/stale_forecast_banner.dart';
import '../widgets/weather_background.dart';
import 'day_detail_screen.dart';
import 'extended_forecast_screen.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = ref.watch(selectedLocationProvider);
    final forecast = ref.watch(weatherForecastProvider);
    // Keep the home-screen widget in step with each fresh forecast.
    ref.listen(weatherForecastProvider, (_, next) {
      if (next.value case final data? when !data.isStale && !next.isLoading) {
        ref.read(updateHomeWidgetProvider)(
          buildHomeWidgetContent(
            data,
            ref.read(selectedLocationProvider),
            ref.read(unitsProvider),
          ),
        );
      }
    });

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
        body: _CityPager(
          selected: location,
          builder: (context) => forecast.when(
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
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    await ref.read(selectedLocationProvider.notifier).updateDevicePosition();
    ref.invalidate(airQualityProvider);
    ref.invalidate(pollenProvider);
    ref.invalidate(weatherAlertsProvider);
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
          AlertsBanner(utcOffset: forecast.utcOffset),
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
          const _ExtendedForecastLink(),
          if (nextHours.isNotEmpty)
            HourlyChartCard(hours: nextHours, units: units, startsNow: true),
          RadarCard(
            key: ValueKey(ref.watch(selectedLocationProvider)),
            location: ref.watch(selectedLocationProvider),
            utcOffset: forecast.utcOffset,
            footer: NowcastSummary(forecast: forecast, units: units),
          ),
          DetailGrid(details: currentDetails(current, today, units)),
          AirQualityCard(airQuality: ref.watch(airQualityProvider)),
          if (ref.watch(pollenProvider).value case final pollen?
              when pollen.isAvailable)
            PollenCard(pollen: pollen),
        ],
      ),
    );
  }
}

class _ExtendedForecastLink extends StatelessWidget {
  const _ExtendedForecastLink();

  @override
  Widget build(BuildContext context) => GlassPanel(
        child: ListTile(
          leading: const Icon(Icons.date_range),
          title: const Text('16-day forecast'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ExtendedForecastScreen(),
            ),
          ),
        ),
      );
}

/// Swipe sideways between saved cities. The page for [selected] shows
/// [builder]; when a swipe settles on another city, that city is selected.
/// With fewer than two places, just shows [builder].
class _CityPager extends ConsumerStatefulWidget {
  const _CityPager({required this.selected, required this.builder});

  final Location selected;
  final WidgetBuilder builder;

  @override
  ConsumerState<_CityPager> createState() => _CityPagerState();
}

class _CityPagerState extends ConsumerState<_CityPager> {
  PageController? _controller;

  /// The saved cities, led by the selected place if it isn't one of them
  /// (such as the device's position).
  List<Location> _pages(List<Location> saved) => [
        if (!saved.contains(widget.selected)) widget.selected,
        ...saved,
      ];

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  bool _onScrollEnd(ScrollEndNotification notification, List<Location> pages) {
    // Only the pager's own scrolling, not the lists inside a page.
    if (notification.depth != 0) return false;
    final controller = _controller;
    if (controller == null || !controller.hasClients) return false;
    final page = controller.page?.round() ?? 0;
    if (page < pages.length && pages[page] != widget.selected) {
      _select(pages[page]);
    }
    return false;
  }

  Future<void> _select(Location location) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(selectedLocationProvider.notifier).select(location);
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(userMessageFor(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages(ref.watch(savedLocationsProvider));
    if (pages.length < 2) return widget.builder(context);

    final selectedIndex = pages.indexOf(widget.selected);
    final controller =
        _controller ??= PageController(initialPage: selectedIndex);
    // Picked elsewhere (the Cities screen), or the list changed around it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !controller.hasClients) return;
      final position = controller.position;
      if (position.isScrollingNotifier.value) return;
      if (controller.page?.round() != selectedIndex) {
        controller.jumpToPage(selectedIndex);
      }
    });

    return Column(
      children: [
        _PageDots(count: pages.length, current: selectedIndex),
        Expanded(
          child: NotificationListener<ScrollEndNotification>(
            onNotification: (n) => _onScrollEnd(n, pages),
            child: PageView.builder(
              controller: controller,
              itemCount: pages.length,
              itemBuilder: (context, i) => pages[i] == widget.selected
                  ? widget.builder(context)
                  : _CityPlaceholder(location: pages[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shown for a neighbouring city while it is swiped into view.
class _CityPlaceholder extends StatelessWidget {
  const _CityPlaceholder({required this.location});

  final Location location;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              location.name,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    shadows: skyTextShadows,
                  ),
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
        ),
      );
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Semantics(
      label: 'City ${current + 1} of $count. Swipe to change city.',
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              Container(
                width: 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: i == current ? 0.95 : 0.35),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
