import 'dart:async';
import 'dart:convert';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:weather_app/features/alerts/domain/entities/weather_alerts.dart';
import 'package:weather_app/features/alerts/domain/repositories/alerts_repository.dart';
import 'package:weather_app/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:weather_app/features/radar/domain/entities/grid_area.dart';
import 'package:weather_app/features/radar/domain/entities/map_layer.dart';
import 'package:weather_app/features/radar/domain/entities/radar_frame.dart';
import 'package:weather_app/features/radar/domain/entities/weather_grid.dart';
import 'package:weather_app/features/radar/domain/repositories/radar_repository.dart';
import 'package:weather_app/features/radar/presentation/providers/radar_providers.dart';
import 'package:weather_app/features/weather/domain/entities/pollen.dart';
import 'package:weather_app/features/weather/domain/repositories/pollen_repository.dart';
import 'package:weather_app/features/weather/presentation/providers/weather_providers.dart';

import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/location/domain/repositories/location_repository.dart';
import 'package:weather_app/features/location/domain/repositories/device_location_repository.dart';
import 'package:weather_app/features/weather/domain/entities/air_quality.dart';
import 'package:weather_app/features/weather/domain/entities/daylight.dart';
import 'package:weather_app/features/weather/domain/entities/weather_condition.dart';
import 'package:weather_app/features/weather/domain/entities/weather_forecast.dart';
import 'package:weather_app/features/weather/domain/repositories/air_quality_repository.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';

WeatherForecast sampleForecast({
  String timezone = 'Europe/London',
  double temperature = 8.4,
  WeatherCondition condition = WeatherCondition.rain,
  bool isDay = true,
  bool isStale = false,
}) =>
    WeatherForecast(
      timezone: timezone,
      timezoneAbbreviation: 'GMT',
      current: CurrentWeather(
        time: DateTime(2026, 12, 11, 14, 45),
        temperature: temperature,
        apparentTemperature: 5.9,
        relativeHumidity: 81,
        precipitation: 0.2,
        windSpeed: 14.8,
        windDirection: 225,
        isDay: isDay,
        condition: condition,
        pressure: 1020.7,
        visibility: 10620,
        dewPoint: 5.3,
        uvIndex: 0.4,
      ),
      daily: [
        for (var i = 0; i < 7; i++)
          DailyForecast(
            date: DateTime(2026, 12, 11 + i),
            maxTemperature: 9.0 + i,
            minTemperature: 3.0 + i,
            precipitationProbability: i * 10,
            condition: WeatherCondition.overcast,
            daylight: SunTimes(
              sunrise: DateTime(2026, 12, 11 + i, 7, 58),
              sunset: DateTime(2026, 12, 11 + i, 15, 51),
            ),
            uvIndexMax: 1,
            precipitationSum: 1.5,
            windSpeedMax: 22,
          ),
      ],
      hourly: [
        for (var i = 0; i < 7 * 24; i++)
          HourlyForecast(
            time: DateTime(2026, 12, 11, i),
            temperature: 5 + i % 24 / 10,
            precipitationProbability: 40,
            isDay: i % 24 >= 8 && i % 24 < 16,
            condition: condition,
          ),
      ],
      yesterday: DailyForecast(
        date: DateTime(2026, 12, 10),
        maxTemperature: 7,
        minTemperature: 2,
        precipitationProbability: 0,
        condition: WeatherCondition.clear,
      ),
      isStale: isStale,
    );

typedef ForecastRequest = ({double latitude, double longitude, String timezone});

class FakeWeatherRepository implements WeatherRepository {
  FakeWeatherRepository({this.result, this.error});

  WeatherForecast? result;
  Object? error;
  final requests = <ForecastRequest>[];

  @override
  Future<WeatherForecast> getForecast({
    required double latitude,
    required double longitude,
    required String timezone,
  }) async {
    requests.add((latitude: latitude, longitude: longitude, timezone: timezone));
    if (error != null) throw error!;
    // Like the real API, resolves `auto` to the location's own timezone.
    return result ??
        sampleForecast(
          timezone: timezone == 'auto' ? 'Europe/London' : timezone,
        );
  }
}

class FakeAirQualityRepository implements AirQualityRepository {
  Object? error;

  @override
  Future<AirQuality> getCurrent({
    required double latitude,
    required double longitude,
  }) async {
    if (error != null) throw error!;
    return const AirQuality(
      europeanAqi: 24,
      pm25: 6.5,
      pm10: 9.1,
      ozone: 51,
      nitrogenDioxide: 18.2,
    );
  }
}

class FakeDeviceLocationRepository implements DeviceLocationRepository {
  FakeDeviceLocationRepository({this.location = leeds, this.error});

  Location location;
  Object? error;

  /// The `askPermission` value of each call.
  final calls = <bool>[];

  @override
  Future<Location> getCurrent({bool askPermission = true}) async {
    calls.add(askPermission);
    if (error != null) throw error!;
    return location;
  }
}

class FakeLocationRepository implements LocationRepository {
  FakeLocationRepository({this.results = const [], this.error});

  List<Location> results;
  Object? error;
  final queries = <String>[];

  /// When set, `search` waits for these completers (in call order), letting
  /// tests control which response arrives first.
  final List<Completer<List<Location>>> pending = [];

  @override
  Future<List<Location>> search(String query) async {
    queries.add(query);
    if (pending.isNotEmpty) return pending.removeAt(0).future;
    if (error != null) throw error!;
    return results;
  }
}

const paris = Location(
  name: 'Paris',
  latitude: 48.85341,
  longitude: 2.3488,
  region: 'Île-de-France',
  country: 'France',
);

/// A device position, as opposed to a city the user chose.
const leeds = Location(
  name: 'Leeds',
  latitude: 53.8,
  longitude: -1.55,
  region: 'England',
  country: 'United Kingdom',
  isDevicePosition: true,
);

class FakePollenRepository implements PollenRepository {
  Pollen result = const Pollen({});
  Object? error;

  @override
  Future<Pollen> getCurrent({
    required double latitude,
    required double longitude,
  }) async {
    if (error != null) throw error!;
    return result;
  }
}

class FakeAlertsRepository implements AlertsRepository {
  WeatherAlerts result = const WeatherAlerts(isCovered: true);
  Object? error;

  @override
  Future<WeatherAlerts> getAlerts({
    required double latitude,
    required double longitude,
  }) async {
    if (error != null) throw error!;
    return result;
  }
}

class FakeRadarRepository implements RadarRepository {
  List<RadarFrame> frames = const [];
  Object? error;
  final areas = <GridArea>[];

  @override
  Future<List<RadarFrame>> getRadarFrames() async {
    if (error != null) throw error!;
    return frames;
  }

  @override
  Future<WeatherGrid> getWeatherGrid(GridArea area, {required int hours}) async {
    areas.add(area);
    if (error != null) throw error!;
    final points = area.rows * area.columns;
    return WeatherGrid(
      area: area,
      times: [
        for (var h = 0; h <= hours; h++) DateTime.utc(2026, 12, 11, 14 + h),
      ],
      values: {
        for (final layer in MapLayer.values)
          layer: [
            for (var h = 0; h <= hours; h++) List<double?>.filled(points, 1.0),
          ],
      },
    );
  }
}

/// Map tiles that are blank and never touch the network or plugins.
class FakeTileProvider extends TileProvider {
  static final _transparentPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_transparentPng);
}

/// Overrides for the features that load in the background on the weather
/// screen, so widget tests stay offline.
List<Override> backgroundFeatureOverrides({
  FakePollenRepository? pollen,
  FakeAlertsRepository? alerts,
  FakeRadarRepository? radar,
}) =>
    [
      pollenRepositoryProvider.overrideWithValue(
        pollen ?? FakePollenRepository(),
      ),
      alertsRepositoryProvider.overrideWithValue(
        alerts ?? FakeAlertsRepository(),
      ),
      radarRepositoryProvider.overrideWithValue(radar ?? FakeRadarRepository()),
      mapTileProviderFactory.overrideWithValue(FakeTileProvider.new),
    ];
